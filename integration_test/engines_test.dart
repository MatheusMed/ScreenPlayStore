import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:screen_play_store/features/analysis/application/screen_analyzer.dart';
import 'package:screen_play_store/features/analysis/domain/screen_analysis.dart';
import 'package:screen_play_store/features/analysis/infrastructure/pp_ocr_engine.dart';
import 'package:screen_play_store/features/imaging/infrastructure/rust_image_core.dart';
import 'package:screen_play_store/features/projects/domain/project.dart';
import 'package:screen_play_store/features/projects/infrastructure/app_database.dart';
import 'package:screen_play_store/features/settings/infrastructure/secure_secret_store.dart';
import 'package:screen_play_store/features/specs/domain/text_policy.dart';

import '../test/helpers/rendered.dart';

/// Motores reais dentro do app: modelos ONNX, Rust e banco. Sem captura.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('o núcleo Rust está no app', (_) async {
    expect(await RustImageCore().available, isTrue);
  });

  testWidgets('OCR lê português com acentos e acha dados pessoais', (_) async {
    final core = RustImageCore();
    final ocr = PpOcrEngine(core);
    final errors = <Object>[];
    final analyzer = ScreenAnalyzer(
      core: core,
      ocr: ocr,
      onOcrError: errors.add,
    );
    const lines = [
      'Minha conta',
      'Saldo disponível',
      'Últimas transações',
      'Configurações',
      'ana.souza@exemplo.com',
      'Cartão de crédito',
    ];
    final png = await renderedScreen(lines);
    final watch = Stopwatch()..start();
    final a = await analyzer.analyze(png, width: 1080, height: 1920);
    debugPrint('OCR: ${watch.elapsedMilliseconds} ms');
    for (final t in a.texts) {
      debugPrint('  ${t.text} (${t.confidence.toStringAsFixed(2)})');
    }
    expect(errors, isEmpty);
    expect(a.ocrAvailable, isTrue);
    final read = a.texts.map((t) => t.text.trim()).toList();
    // Com acento, letra por letra.
    expect(read, containsAll(lines));
    expect(a.sensitive.map((s) => s.kind), contains(SensitiveKind.email));
    expect(foldText('Configurações'), 'configuracoes');
    await ocr.dispose();
  });

  testWidgets('armazenamento seguro grava, lê e apaga', (_) async {
    // Chave só deste teste; a do usuário não é tocada.
    const store = SecureSecretStore(key: 'integration_test');
    await store.write('segredo-ç');
    expect(await store.read(), 'segredo-ç');
    await store.write(null);
    expect(await store.read(), isNull);
  });

  testWidgets('banco grava e reabre', (_) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = DriftProjectRepository(db);
    final p = Project(
      id: 'x',
      app: const AppInfo(name: 'Teste'),
      updatedAt: DateTime(2026),
    );
    await repo.save(p);
    expect(await repo.load('x'), p);
    await db.close();
  });
}
