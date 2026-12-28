import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:screen_play_store/features/composer/infrastructure/claude_messages.dart';

const _types = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.wasm': 'application/wasm',
  '.png': 'image/png',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.txt': 'text/plain; charset=utf-8',
};

/// Servidor local para a versão web, só na própria máquina.
///
/// Com [apiKey], também responde em `/api/phrases`, o backend das frases por
/// IA: a chave fica aqui e nunca chega ao navegador.
Future<HttpServer> serveWeb(
  String root, {
  int port = 8080,
  bool isolated = true,
  String? apiKey,
  Future<void> Function(String body)? onResult,
}) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  final base = p.canonicalize(root);
  server.listen((r) async {
    final res = r.response;
    try {
      if (isolated) {
        res.headers
          ..set('Cross-Origin-Opener-Policy', 'same-origin')
          ..set('Cross-Origin-Embedder-Policy', 'credentialless');
      }
      res.headers.set('Cache-Control', 'no-cache');
      if (r.method == 'POST') {
        await _post(r, server.port, apiKey, onResult);
        return;
      }
      var file = p.canonicalize(
        p.join(base, Uri.decodeComponent(r.uri.path).replaceFirst('/', '')),
      );
      if (file != base && !p.isWithin(base, file)) {
        res.statusCode = HttpStatus.forbidden;
        return;
      }
      if (file == base) file = p.join(base, 'index.html');
      if (!File(file).existsSync()) {
        res.statusCode = HttpStatus.notFound;
        return;
      }
      res.headers.set(
        'Content-Type',
        _types[p.extension(file)] ?? 'application/octet-stream',
      );
      await res.addStream(File(file).openRead());
    } on Object catch (e) {
      stderr.writeln('${r.method} ${r.uri.path}: $e');
      try {
        res.statusCode = HttpStatus.internalServerError;
      } on StateError {
        // Os cabeçalhos já tinham sido enviados.
      }
    } finally {
      await res.close();
    }
  });
  return server;
}

Future<void> _post(
  HttpRequest r,
  int port,
  String? apiKey,
  Future<void> Function(String body)? onResult,
) async {
  final res = r.response;
  // Outra página aberta no navegador não pode gastar os créditos do usuário.
  final origin = r.headers.value('origin');
  final allowed = {'http://localhost:$port', 'http://127.0.0.1:$port'};
  if (!allowed.contains(origin)) {
    res.statusCode = HttpStatus.forbidden;
    return;
  }
  final body = StringBuffer();
  await for (final part in utf8.decoder.bind(r)) {
    body.write(part);
    if (body.length > 8 * 1024 * 1024) {
      res.statusCode = HttpStatus.requestEntityTooLarge;
      return;
    }
  }
  if (r.uri.path == '/__result' && onResult != null) {
    await onResult('$body');
    return;
  }
  if (r.uri.path != '/api/phrases' || apiKey == null) {
    res.statusCode = HttpStatus.notFound;
    return;
  }
  final reply = await http
      .post(
        Uri.parse(claudeEndpoint),
        headers: claudeHeaders(apiKey),
        body: jsonEncode(
          claudeRequest(jsonDecode('$body') as Map<String, dynamic>),
        ),
      )
      .timeout(const Duration(seconds: 60));
  if (reply.statusCode != 200) {
    stderr.writeln('IA: ${reply.statusCode} ${reply.body}');
    res.statusCode = HttpStatus.badGateway;
    return;
  }
  res.headers.contentType = ContentType.json;
  res.write(
    jsonEncode({
      'phrases': parseClaudeResponse(utf8.decode(reply.bodyBytes)),
    }),
  );
}
