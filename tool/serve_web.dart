import 'dart:io';

import 'web_server.dart';

/// Uso: dart run tool/serve_web.dart [--port=8080] [--no-isolation]
///
/// Serve `build/web` com os cabeçalhos COOP/COEP. Se a variável de ambiente
/// ANTHROPIC_API_KEY existir, ativa o backend de frases em /api/phrases.
Future<void> main(List<String> args) async {
  final port = args
      .where((a) => a.startsWith('--port='))
      .map((a) => int.parse(a.substring(7)))
      .firstOrNull;
  if (!File('build/web/index.html').existsSync()) {
    stderr.writeln('Compile antes: flutter build web --wasm');
    exitCode = 1;
    return;
  }
  final key = Platform.environment['ANTHROPIC_API_KEY'];
  final server = await serveWeb(
    'build/web',
    port: port ?? 8080,
    isolated: !args.contains('--no-isolation'),
    apiKey: key == null || key.isEmpty ? null : key,
  );
  stdout.writeln('http://localhost:${server.port}');
  if (key != null && key.isNotEmpty) {
    stdout.writeln('Frases por IA: use o endereço /api/phrases no app.');
  }
}
