import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:screen_play_store/app/providers.dart';
import 'package:screen_play_store/features/document/domain/shot_document.dart';
import 'package:screen_play_store/features/export/application/export_controller.dart';
import 'package:screen_play_store/features/export/application/export_service.dart';
import 'package:screen_play_store/features/export/domain/export_naming.dart';
import 'package:screen_play_store/features/export/domain/file_gateway.dart';
import 'package:screen_play_store/features/export/infrastructure/write_files.dart';
import 'package:screen_play_store/features/imaging/domain/image_core.dart';
import 'package:screen_play_store/features/imaging/domain/image_probe.dart';
import 'package:screen_play_store/features/imaging/infrastructure/dart_image_core.dart';
import 'package:screen_play_store/features/projects/domain/project.dart';
import 'package:screen_play_store/features/specs/domain/play_store_specs.dart';
import 'package:screen_play_store/features/specs/domain/store_validator.dart';

import '../helpers/fakes.dart';
import '../helpers/fixtures.dart';

/// Ruído não comprime: um PNG grande passa dos 8 MB.
Uint8List noisePng(int w, int h) {
  final r = math.Random(1), im = img.Image(width: w, height: h);
  for (final p in im) {
    p.setRgb(r.nextInt(256), r.nextInt(256), r.nextInt(256));
  }
  return img.encodePng(im, level: 1);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);

  group('serviço', () {
    late Uint8List print;
    setUpAll(() async {
      print = await (await samplePrints(1)).first.read();
    });
    ExportService service([Uint8List? asset]) => ExportService(
      core: const DartImageCore(),
      readAsset: (id) async => id == 'a' ? asset ?? print : null,
    );

    for (final f in StoreFormat.values) {
      test('${f.name}: PNG RGB no tamanho exato', () async {
        final bytes = await service().encode(sampleDoc(format: f));
        final info = probeImage(bytes)!;
        expect((info.width, info.height), (f.width, f.height));
        // Cabeçalho IHDR: 8 bits por canal, color type 2 (RGB sem alfa).
        expect(bytes[24], 8);
        expect(bytes[25], 2);
        expect(validateFile(info, f), isEmpty);
      });
    }

    test('imagem de fundo translúcida sai composta sobre base opaca', () async {
      final glass = await const _WithAlpha().encode(0x80ff0000);
      final bytes = await service(glass).encode(
        sampleDoc(
          background: const ShotBackground.image(assetId: 'a'),
          layers: [shotLayer(w: 200, h: 200).copyWith(width: 0.2)],
        ),
      );
      expect(bytes[25], 2);
      final p = img.decodePng(bytes)!.getPixel(3, 3);
      // Metade vermelho, metade a base escura 0x202024 do renderizador.
      expect(p.r, closeTo(144, 1));
      expect(p.g, closeTo(16, 1));
      expect(p.b, closeTo(18, 1));
    });

    test('acima de 8 MB recusa o PNG e aceita JPEG', () async {
      final noise = noisePng(1440, 2560);
      final doc = sampleDoc(
        format: StoreFormat.tablet10Portrait,
        layers: [
          ScreenshotLayer(
            id: 's',
            assetId: 'a',
            sourceWidth: 1440,
            sourceHeight: 2560,
            width: 1,
            frame: FrameKind.none,
          ),
        ],
      );
      await expectLater(
        service(noise).encode(doc),
        throwsA(
          isA<ExportRejected>().having((e) => e.jpegWouldHelp, 'jpeg', isTrue),
        ),
      );
      final jpg = await service(noise).encode(doc, jpeg: true);
      expect(jpg.take(3), [0xff, 0xd8, 0xff]);
      expect(jpg.length, lessThanOrEqualTo(maxFileBytes));
      expect(validateFile(probeImage(jpg)!, doc.format), isEmpty);
    });

    test('imagem original ausente ou corrompida', () async {
      await expectLater(
        service().encode(sampleDoc(layers: [shotLayer(assetId: 'z')])),
        throwsA(isA<MissingImage>()),
      );
      await expectLater(
        service(Uint8List.fromList([1, 2, 3])).encode(sampleDoc()),
        throwsA(anything),
      );
    });

    test('codificador defeituoso não passa por sucesso', () async {
      final s = ExportService(core: _Broken(), readAsset: (_) async => print);
      await expectLater(s.encode(sampleDoc()), throwsA(anything));
    });
  });

  test('ZIP contém os arquivos intactos', () {
    final zip = buildZip([
      ExportedFile('a.png', Uint8List.fromList([1, 2, 3])),
      ExportedFile('b.png', Uint8List.fromList([4])),
    ]);
    final files = ZipDecoder().decodeBytes(zip).files;
    expect(files.map((f) => f.name), ['a.png', 'b.png']);
    expect(files.first.content, [1, 2, 3]);
  });

  test('nomes ordenados e sem acentos', () {
    expect(
      exportFileName('Meu Bolsão!', StoreFormat.phonePortrait, 0, 'png'),
      'meu-bolsao_celular_01.png',
    );
  });

  group('controlador', () {
    late TestApp app;
    late ProviderContainer box;
    ExportState state() => box.read(exportProvider('p'));
    late ExportController c;

    Future<void> prepare(int n) async {
      app = TestApp()..seedProject();
      box = app.container();
      addTearDown(box.dispose);
      box
        ..listen(projectProvider('p'), (_, _) {})
        ..listen(exportProvider('p'), (_, _) {});
      final p = box.read(projectProvider('p').notifier);
      await p.ready;
      await p.importFiles(await samplePrints(n));
      await p.process();
      c = box.read(exportProvider('p').notifier);
    }

    test('exporta todas e entrega na ordem', () async {
      await prepare(2);
      await c.start();
      expect(state().complete, isTrue);
      expect(state().files.map((f) => f.name), [
        'meu-bolso_celular_01.png',
        'meu-bolso_celular_02.png',
      ]);
      expect(await c.deliver(DeliveryKind.zip), isTrue);
      expect(app.gateway.delivered, hasLength(2));
      expect(app.gateway.zipName, endsWith('.zip'));
    });

    test('falha em uma mantém as outras e repete só ela', () async {
      await prepare(2);
      final item = box.read(projectProvider('p')).project!.items.first;
      final bytes = app.repo.assets.remove(item.assetId)!;
      await c.start();
      // A outra imagem pode usar o mesmo print como companheiro.
      expect(state().entries.first.status, EntryStatus.failed);
      final second = state().entries[1];
      app.repo.assets[item.assetId] = bytes;
      await c.retry(item.id);
      expect(state().entries.first.status, EntryStatus.done);
      expect(state().entries[1].status, second.status);
      expect(identical(state().entries[1].file, second.file), isTrue);
    });

    test('mais de 8 imagens bloqueia o conjunto', () async {
      await prepare(1);
      final p = app.repo.projects['p']!;
      final item = box.read(projectProvider('p')).project!.items.single;
      app.repo.projects['q'] = p.copyWith(
        id: 'q',
        items: [for (var i = 0; i < 9; i++) item.copyWith(id: 'i$i')],
      );
      box
        ..listen(projectProvider('q'), (_, _) {})
        ..listen(exportProvider('q'), (_, _) {});
      await box.read(projectProvider('q').notifier).ready;
      await box.read(exportProvider('q').notifier).start();
      final s = box.read(exportProvider('q'));
      expect(s.blocking.single.code, IssueCode.tooManyImages);
      expect(s.files, isEmpty);
    });

    test('item sem documento falha com o motivo', () async {
      await prepare(1);
      box
          .read(projectProvider('p').notifier)
          .configure(StoreFormat.chromebook, ComposeMode.automatic);
      await c.start();
      expect(
        state().entries.single.issues.single.code,
        IssueCode.noScreenshot,
      );
    });

    test('sistema sem permissão vira falha de entrega', () async {
      await prepare(1);
      await c.start();
      app.gateway.failWith = const FileSystemException('negado');
      await expectLater(
        c.deliver(DeliveryKind.folder),
        throwsA(isA<DeliveryFailed>()),
      );
    });
  });

  test('gravação em pasta: grava, e avisa quando o disco recusa', () async {
    final dir = await Directory.systemTemp.createTemp('sps');
    addTearDown(() => dir.delete(recursive: true));
    final file = ExportedFile('a.png', Uint8List.fromList([9, 9]));
    await writeFilesTo(dir.path, [file]);
    expect(await File('${dir.path}/a.png').readAsBytes(), [9, 9]);
    // Um arquivo no lugar da pasta faz o sistema recusar a escrita.
    await expectLater(
      writeFilesTo('${dir.path}/a.png', [file]),
      throwsA(isA<DeliveryFailed>()),
    );
  });
}

class _WithAlpha {
  const _WithAlpha();
  Future<Uint8List> encode(int argb) async {
    final im = img.Image(width: 200, height: 200, numChannels: 4);
    img.fill(
      im,
      color: img.ColorRgba8(
        argb >> 16 & 255,
        argb >> 8 & 255,
        argb & 255,
        argb >> 24 & 255,
      ),
    );
    return img.encodePng(im);
  }
}

class _Broken extends DartImageCore {
  @override
  Future<Uint8List> encodePng(
    RgbaImage image, {
    int background = 0xffffffff,
    int level = 6,
  }) async {
    final ok = await super.encodePng(image, level: level);
    return ok.sublist(0, ok.length ~/ 3);
  }
}
