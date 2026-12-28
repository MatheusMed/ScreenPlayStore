import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:screen_play_store/app/providers.dart';
import 'package:screen_play_store/features/analysis/domain/screen_analysis.dart';
import 'package:screen_play_store/features/composer/infrastructure/claude_messages.dart';
import 'package:screen_play_store/features/composer/infrastructure/cloud_copywriter.dart';
import 'package:screen_play_store/features/projects/domain/project.dart';

import '../helpers/fakes.dart';

void main() {
  test('nuvem desligada por padrão; só liga com chave e consentimento', () async {
    final app = TestApp();
    final box = app.container();
    addTearDown(box.dispose);
    box.read(settingsProvider);
    await Future<void>.delayed(Duration.zero);
    expect(box.read(copywriterProvider), isNull);
    final s = box.read(settingsProvider.notifier);
    await s.setApiKey('  chave  ');
    expect(app.secret.value, 'chave');
    expect(app.settings.values.values, isNot(contains('chave')));
    expect(box.read(copywriterProvider), isNull);
    await s.setCloud(enabled: true);
    expect(box.read(copywriterProvider), isA<CloudCopywriter>());
    await s.setApiKey('');
    expect(app.secret.value, isNull);
    expect(box.read(copywriterProvider), isNull);
  });

  test('configurações são relidas ao abrir', () async {
    final app = TestApp();
    app.settings.values.addAll({'language': 'en', 'cloud': '1', 'backend': '/x'});
    app.secret.value = 'k';
    final box = app.container();
    addTearDown(box.dispose);
    box.listen(settingsProvider, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final s = box.read(settingsProvider);
    expect((s.language, s.cloudEnabled, s.backendUrl, s.apiKey), (
      'en',
      true,
      '/x',
      'k',
    ));
    await box.read(settingsProvider.notifier).setLanguage(null);
    await box.read(settingsProvider.notifier).setBackend(' /y ');
    expect(app.settings.values['language'], '');
    expect(app.settings.values['backend'], '/y');
  });

  group('serviço de frases', () {
    Future<List<String>> ask(CloudCopywriter w) => w.suggest(
      png: Uint8List.fromList([1, 2, 3]),
      app: const AppInfo(name: 'Bolso'),
      type: ScreenType.home,
      used: {'Já usada'},
    );
    String reply(Object content, [String stop = 'end_turn']) =>
        jsonEncode({'stop_reason': stop, 'content': content});

    test('direto: cabeçalhos, imagem e leitura da resposta', () async {
      late http.Request sent;
      final w = CloudCopywriter.direct(
        'segredo',
        client: MockClient((r) async {
          sent = r;
          return http.Response.bytes(
            utf8.encode(
              reply([
                {'type': 'thinking', 'thinking': ''},
                {
                  'type': 'text',
                  'text': jsonEncode({
                    'phrases': ['Sua organização em dia', ' ', 3],
                  }),
                },
              ]),
            ),
            200,
          );
        }),
      );
      expect(await ask(w), ['Sua organização em dia']);
      expect(sent.url.toString(), claudeEndpoint);
      expect(sent.headers['x-api-key'], 'segredo');
      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      expect(body['model'], claudeModel);
      expect(sent.body, contains(base64Encode([1, 2, 3])));
      expect(sent.body, contains('Já usada'));
      expect(sent.body, isNot(contains('segredo')));
    });

    test('backend: envia só os dados, sem chave', () async {
      late http.Request sent;
      final w = CloudCopywriter.viaBackend(
        Uri.parse('https://exemplo.test/api'),
        client: MockClient((r) async {
          sent = r;
          return http.Response('{"phrases":["Uma frase boa aqui"]}', 200);
        }),
      );
      expect(await ask(w), ['Uma frase boa aqui']);
      expect(sent.headers.containsKey('x-api-key'), isFalse);
      expect((jsonDecode(sent.body) as Map)['appName'], 'Bolso');
    });

    test('erro HTTP, recusa e formato inválido viram exceção', () async {
      for (final r in [
        http.Response('', 529),
        http.Response(reply(const <Object>[], 'refusal'), 200),
        http.Response(reply(const <Object>[]), 200),
        http.Response(
          reply([
            {'type': 'text', 'text': '{"x":1}'},
          ]),
          200,
        ),
      ]) {
        final w = CloudCopywriter.direct('k', client: MockClient((_) async => r));
        await expectLater(ask(w), throwsException);
      }
    });
  });
}
