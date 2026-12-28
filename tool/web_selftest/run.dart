import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../web_server.dart';

/// Abre o autoteste em um Chrome sem janela, com e sem isolamento de origem.
///
/// Uso: dart run tool/web_selftest/run.dart PASTA_COMPILADA...
/// O caminho do navegador vem de CHROME_EXECUTABLE, se definido.
Future<void> main(List<String> roots) async {
  final chrome = _chrome();
  final jobs = [
    for (final root in roots)
      for (final isolated in [true, false]) _run(chrome, root, isolated),
  ];
  final results = await Future.wait(jobs);
  stdout.writeln(const JsonEncoder.withIndent('  ').convert(results));
  exit(results.every((r) => r['ok'] == true) ? 0 : 1);
}

String _chrome() {
  final configured = Platform.environment['CHROME_EXECUTABLE'];
  if (configured != null) return configured;
  return [
    r'C:\Program Files\Google\Chrome\Application\chrome.exe',
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    '/usr/bin/google-chrome',
    '/usr/bin/chromium',
  ].firstWhere(
    (c) => File(c).existsSync(),
    orElse: () => throw StateError('Defina CHROME_EXECUTABLE.'),
  );
}

Future<Map<String, dynamic>> _run(
  String chrome,
  String root,
  bool isolated,
) async {
  final done = Completer<Map<String, dynamic>>();
  final server = await serveWeb(
    root,
    port: 0,
    isolated: isolated,
    onResult: (b) async => done.complete(jsonDecode(b) as Map<String, dynamic>),
  );
  final profile = await Directory.systemTemp.createTemp('vitrine_chrome');
  final log = StringBuffer();
  final browser = await Process.start(chrome, [
    '--headless=new',
    '--no-first-run',
    '--disable-extensions',
    '--enable-logging=stderr',
    '--user-data-dir=${profile.path}',
    'http://localhost:${server.port}/',
  ]);
  browser.stderr
      .transform(const SystemEncoding().decoder)
      .listen((s) => log.write(s));
  browser.stdout.drain<void>().ignore();
  try {
    final result = await done.future.timeout(const Duration(seconds: 120));
    return {'root': root, 'headers': isolated, ...result};
  } on TimeoutException {
    final lines = '$log'.split('\n').where((l) => l.contains('CONSOLE'));
    return {
      'root': root,
      'headers': isolated,
      'ok': false,
      'error': 'sem resposta em 120 s',
      'console': lines.take(12).toList(),
    };
  } finally {
    browser.kill();
    await browser.exitCode;
    await server.close(force: true);
    try {
      await profile.delete(recursive: true);
    } on FileSystemException {
      // O sistema ainda pode segurar o perfil temporário por instantes.
    }
  }
}
