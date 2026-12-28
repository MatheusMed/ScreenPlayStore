import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../analysis/domain/screen_analysis.dart';
import '../../projects/domain/project.dart';
import '../domain/copywriter_provider.dart';
import 'claude_messages.dart';

class CloudCopywriterException implements Exception {
  const CloudCopywriterException(this.status);
  final int status;

  @override
  String toString() => 'O serviço de frases respondeu $status.';
}

/// Frases por um modelo de visão e linguagem.
///
/// Com [apiKey] fala direto com a API (celular e desktop). Com [backend] usa o
/// servidor do próprio usuário, que guarda a chave (web).
class CloudCopywriter implements CopywriterProvider {
  CloudCopywriter.direct(String this.apiKey, {http.Client? client})
    : backend = null,
      _client = client ?? http.Client();

  CloudCopywriter.viaBackend(Uri this.backend, {http.Client? client})
    : apiKey = null,
      _client = client ?? http.Client();

  final String? apiKey;
  final Uri? backend;
  final http.Client _client;

  static const _timeout = Duration(seconds: 60);

  void close() => _client.close();

  @override
  Future<List<String>> suggest({
    required Uint8List png,
    required AppInfo app,
    required ScreenType type,
    required Set<String> used,
  }) async {
    final payload = phrasePayload(
      imageBase64: base64Encode(png),
      appName: app.name,
      description: app.description,
      category: app.category?.name ?? '',
      language: (app.language ?? PhraseLanguage.pt).name,
      screenType: type.name,
      used: used.toList(),
    );
    final key = apiKey;
    final response = key != null
        ? await _client
              .post(
                Uri.parse(claudeEndpoint),
                headers: claudeHeaders(key),
                body: jsonEncode(claudeRequest(payload)),
              )
              .timeout(_timeout)
        : await _client
              .post(
                backend!,
                headers: const {'content-type': 'application/json'},
                body: jsonEncode(payload),
              )
              .timeout(_timeout);
    if (response.statusCode != 200) {
      throw CloudCopywriterException(response.statusCode);
    }
    final body = utf8.decode(response.bodyBytes);
    return key != null ? parseClaudeResponse(body) : parsePhrases(body);
  }
}
