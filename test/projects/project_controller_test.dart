import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_play_store/app/providers.dart';
import 'package:screen_play_store/core/geometry.dart';
import 'package:screen_play_store/features/analysis/domain/screen_analysis.dart';
import 'package:screen_play_store/features/composer/domain/copywriter_provider.dart';
import 'package:screen_play_store/features/document/domain/shot_document.dart';
import 'package:screen_play_store/features/imaging/application/image_import.dart';
import 'package:screen_play_store/features/projects/application/project_controller.dart';
import 'package:screen_play_store/features/projects/domain/item_review.dart';
import 'package:screen_play_store/features/projects/domain/project.dart';
import 'package:screen_play_store/features/render/text_layout.dart';
import 'package:screen_play_store/features/specs/domain/play_store_specs.dart';
import 'package:screen_play_store/features/specs/domain/store_validator.dart';

import '../helpers/fakes.dart';
import '../helpers/fixtures.dart';

class _Cloud implements CopywriterProvider {
  _Cloud(this.result);
  final List<String>? result;
  int calls = 0;

  @override
  Future<List<String>> suggest({
    required Uint8List png,
    required AppInfo app,
    required ScreenType type,
    required Set<String> used,
  }) async {
    calls++;
    return result ?? (throw StateError('sem rede'));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);

  late TestApp app;
  late ProviderContainer box;
  late ProjectController c;
  ProjectState state() => box.read(projectProvider('p'));
  Project project() => state().project!;

  Future<void> open([ProviderContainer? container]) async {
    box = container ?? app.container();
    box.listen(projectProvider('p'), (_, _) {});
    c = box.read(projectProvider('p').notifier);
    await c.ready;
  }

  setUp(() async {
    app = TestApp()..seedProject();
    await open();
  });
  tearDown(() => box.dispose());

  test('projeto inexistente não trava o carregamento', () async {
    box.listen(projectProvider('nada'), (_, _) {});
    await box.read(projectProvider('nada').notifier).ready;
    expect(box.read(projectProvider('nada')).project, isNull);
    expect(box.read(projectProvider('nada')).loading, isFalse);
  });

  test('arquivos ruins são recusados sem interromper os outros', () async {
    final ok = await samplePrints(2);
    final good = await ok.first.read();
    final small = await pngBytes(solidImage(100, 100, 0xff000000));
    final rejected = await c.importFiles([
      ok[0],
      IncomingFile('corte.png', () async => good.sublist(0, good.length ~/ 2)),
      IncomingFile('nota.txt', () async => Uint8List.fromList([1, 2, 3])),
      IncomingFile('mini.png', () async => small),
      IncomingFile('sumiu.png', () async => throw StateError('lido')),
      ok[1],
    ]);
    expect(rejected.map((r) => r.error), [
      ImportError.corrupted,
      ImportError.unsupported,
      ImportError.tooSmall,
      ImportError.corrupted,
    ]);
    expect(project().items.map((i) => i.fileName), [
      'print_1.png',
      'print_2.png',
    ]);
    await c.saved;
    expect(app.repo.projects['p']!.items, hasLength(2));
  });

  test('reordenar e remover, sem apagar imagem importada depois', () async {
    await c.importFiles(await samplePrints(3));
    c.reorder(0, 2);
    expect(project().items.map((i) => i.fileName), [
      'print_2.png',
      'print_3.png',
      'print_1.png',
    ]);
    c.remove(project().items.first.id);
    final late = c.importFiles(await samplePrints(1));
    await late;
    await c.saved;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(project().items, hasLength(3));
    expect(app.repo.assets.keys.toSet(), project().assetIds);
  });

  test('processa 8 imagens, com frases diferentes e sem erro', () async {
    await c.importFiles(await samplePrints(8));
    await c.process();
    final p = project();
    expect(p.processed, isTrue);
    expect(state().running, isFalse);
    final phrases = p.items.map((i) => i.document!.texts.first.text).toList();
    expect(phrases.toSet(), hasLength(8));
    for (final i in p.items) {
      expect(i.phrases, hasLength(3));
      final issues = reviewDocument(i.document!, i, const FlutterTextMeasurer());
      expect(issues.where((x) => x.isError), isEmpty);
      expect(statusOf(i, issues), isNot(ItemStatus.error));
    }
  });

  test('é determinístico e a paralelização não muda o resultado', () async {
    final files = await samplePrints(4);
    Future<List<String>> run() async {
      app = TestApp()..seedProject();
      box.dispose();
      await open();
      await c.importFiles(files);
      await c.process();
      return [
        for (final i in project().items)
          '${i.document!.layers.length}|${i.document!.texts.map((t) => (t.text, t.rect))}'
              '|${i.document!.background}',
      ];
    }

    expect(await run(), await run());
  });

  test('sem OCR o fluxo segue e o cartão é sinalizado', () async {
    app.ocr.fail = true;
    await c.importFiles(await samplePrints(2));
    await c.process();
    for (final i in project().items) {
      expect(i.document, isNotNull);
      expect(i.analysis!.ocrAvailable, isFalse);
      expect(
        reviewDocument(
          i.document!,
          i,
          const FlutterTextMeasurer(),
        ).map((x) => x.code),
        contains(IssueCode.analysisDegraded),
      );
    }
  });

  test('uma imagem ilegível falha sozinha e pode ser repetida', () async {
    await c.importFiles(await samplePrints(3));
    final broken = project().items[1];
    final bytes = app.repo.assets.remove(broken.assetId)!;
    await c.process();
    expect(project().items.map((i) => i.failed), [false, true, false]);
    expect(statusOf(project().items[1], const []), ItemStatus.error);
    expect(state().stages[broken.id], ItemStage.failed);
    app.repo.assets[broken.assetId] = bytes;
    await c.process(retryFailed: true);
    expect(project().processed, isTrue);
    expect(project().items.any((i) => i.failed), isFalse);
  });

  test('cancelar no meio para o trabalho e depois continua', () async {
    await c.importFiles(await samplePrints(4));
    app.ocr.gate = Completer();
    final run = c.process();
    while (app.ocr.reads == 0) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(state().running, isTrue);
    c.cancel();
    app.ocr.gate!.complete();
    await run;
    expect(state().running, isFalse);
    expect(project().items.every((i) => i.document == null), isTrue);
    expect(project().items.any((i) => i.failed), isFalse);
    expect(app.ocr.reads, lessThanOrEqualTo(ProjectController.parallelism));
    await c.process();
    expect(project().processed, isTrue);
  });

  test('gerar outra versão muda só a pedida; editadas são preservadas', () async {
    await c.importFiles(await samplePrints(3));
    await c.process();
    final before = project().items;
    await c.regenerate(before[1].id);
    expect(project().items[0], before[0]);
    expect(project().items[1].document, isNot(before[1].document));
    expect(project().items[2], before[2]);

    final edited = project().items.first;
    final doc = edited.document!.copyWith(
      background: const ShotBackground.solid(color: 0xff123456),
    );
    c.saveDocument(edited.id, doc);
    expect(project().items.first.edited, isTrue);
    await c.regenerateAll(keepEdited: true);
    expect(project().items.first.document, doc);
    await c.regenerateAll();
    expect(project().items.first.edited, isFalse);
  });

  test('modo manual usa o modelo neutro com o nome do app', () async {
    c.configure(StoreFormat.phonePortrait, ComposeMode.manual);
    await c.importFiles(await samplePrints(1));
    await c.process();
    expect(project().items.single.document!.screenshots, hasLength(1));
  });

  test('trocar o formato descarta só as gerações', () async {
    await c.importFiles(await samplePrints(1));
    await c.process();
    c.configure(StoreFormat.phonePortrait, ComposeMode.automatic);
    expect(project().processed, isTrue);
    c.configure(StoreFormat.chromebook, ComposeMode.automatic);
    expect(project().items.single.document, isNull);
    expect(project().items.single.analysis, isNotNull);
    await c.process();
    expect(project().items.single.document!.texts, isEmpty);
  });

  test('aplicar o estilo a todas mantém os textos', () async {
    await c.importFiles(await samplePrints(3));
    await c.process();
    final texts = [
      for (final i in project().items) i.document!.texts.first.text,
    ];
    final first = project().items.first;
    final doc = first.document!.copyWith(
      background: const ShotBackground.solid(color: 0xff0a0a0a),
      layers: [
        for (final l in first.document!.layers)
          l is TextLayer ? l.copyWith(fontFamily: 'Kanit') : l,
      ],
    );
    c.applyStyleToAll(first.id, doc);
    for (final (n, i) in project().items.indexed) {
      expect(i.document!.background, doc.background);
      expect(i.document!.texts.first.fontFamily, 'Kanit');
      expect(i.document!.texts.first.text, texts[n]);
    }
  });

  test('falha ao gravar é avisada e some quando volta a gravar', () async {
    app.repo.failSaves = true;
    c.updateApp(const AppInfo(name: 'Outro'));
    await c.saved;
    expect(state().saveFailed, isTrue);
    expect(project().app.name, 'Outro');
    app.repo.failSaves = false;
    c.updateApp(const AppInfo(name: 'Mais um'));
    await c.saved;
    expect(state().saveFailed, isFalse);
    expect(app.repo.projects['p']!.app.name, 'Mais um');
  });

  test('imagem avulsa inválida não é guardada', () async {
    final (id, check) = await c.storeImage(Uint8List.fromList([1, 2]));
    expect(id, isEmpty);
    expect(check.error, ImportError.unsupported);
    expect(app.repo.assets, isEmpty);
  });

  test('frases da nuvem são filtradas; sem rede valem as locais', () async {
    for (final cloud in [
      _Cloud(['Baixe agora o melhor app', 'Veja seu saldo num instante']),
      _Cloud(null),
    ]) {
      app = TestApp()..seedProject();
      box.dispose();
      await open(
        app.container([copywriterProvider.overrideWithValue(cloud)]),
      );
      await c.importFiles(await samplePrints(1));
      await c.process();
      final phrases = project().items.single.phrases;
      expect(cloud.calls, 1);
      expect(phrases, hasLength(3));
      expect(phrases, isNot(contains('Baixe agora o melhor app')));
      if (cloud.result != null) {
        expect(phrases.first, 'Veja seu saldo num instante');
      }
    }
  });

  test('dados pessoais visíveis geram aviso até serem desfocados', () async {
    await c.importFiles(await samplePrints(1));
    await c.process();
    final item = project().items.single;
    const spot = NRect(0.2, 0.4, 0.4, 0.04);
    final withData = item.copyWith(
      analysis: item.analysis!.copyWith(
        statusBarBusy: true,
        statusBar: 0.04,
        sensitive: const [SensitiveSpot(rect: spot, kind: SensitiveKind.email)],
      ),
    );
    final shot = shotLayer(assetId: item.assetId, w: 540, h: 960);
    final doc = sampleDoc(layers: [shot]);
    Set<IssueCode> codes(ShotDocument d) => {
      for (final i in reviewDocument(d, withData, const FlutterTextMeasurer()))
        i.code,
    };
    expect(
      codes(doc),
      containsAll([IssueCode.personalData, IssueCode.busyStatusBar]),
    );
    final fixed = doc
        .replaceLayer(
          shot.copyWith(
            statusBar: const CleanStatusBar(
              height: 0.04,
              background: 0xffffffff,
              foreground: 0xff000000,
            ),
          ),
        )
        .addLayer(BlurLayer(id: 'b', targetId: shot.id, region: spot));
    expect(codes(fixed), isNot(contains(IssueCode.personalData)));
    expect(codes(fixed), isNot(contains(IssueCode.busyStatusBar)));
  });
}
