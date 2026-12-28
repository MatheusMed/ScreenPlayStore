import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screen_play_store/app/app.dart';
import 'package:screen_play_store/app/providers.dart';
import 'package:screen_play_store/features/analysis/infrastructure/pp_ocr_engine.dart';
import 'package:screen_play_store/features/editor/presentation/editor_canvas.dart';
import 'package:screen_play_store/features/imaging/application/image_import.dart';
import 'package:screen_play_store/features/imaging/domain/image_core.dart';
import 'package:screen_play_store/features/imaging/infrastructure/dart_image_core.dart';
import 'package:screen_play_store/features/imaging/infrastructure/rust_image_core.dart';

import '../test/helpers/fakes.dart';
import '../test/helpers/rendered.dart';

/// Tempos de quadro (build + raster) e comparação Dart × Rust, em JSON.
/// Rode em modo profile; veja o README. Nenhuma tela é capturada.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  final report = binding.reportData = <String, dynamic>{
    'device': '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
    'processors': Platform.numberOfProcessors,
    'mode': const bool.fromEnvironment('dart.vm.profile') ? 'profile' : 'other',
  };

  double round(double v) => (v * 100).roundToDouble() / 100;

  Future<void> frames(String name, Future<void> Function() action) async {
    final all = <FrameTiming>[];
    void collect(List<FrameTiming> t) => all.addAll(t);
    // Quadros anteriores ainda podem ser entregues.
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    SchedulerBinding.instance.addTimingsCallback(collect);
    await action();
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    SchedulerBinding.instance.removeTimingsCallback(collect);
    final ms = [
      for (final f in all)
        (f.buildDuration + f.rasterDuration).inMicroseconds / 1000,
    ]..sort();
    if (ms.isEmpty) return;
    double p(double q) => ms[math.min(ms.length - 1, (ms.length * q).floor())];
    report[name] = {
      'frames': ms.length,
      'mean_ms': round(ms.reduce((a, b) => a + b) / ms.length),
      'p90_ms': round(p(0.9)),
      'p99_ms': round(p(0.99)),
      'worst_ms': round(ms.last),
      'over_16_6': ms.where((v) => v > 16.6).length,
    };
  }

  testWidgets('interface', (tester) async {
    final app = TestApp();
    app.seedProject();
    const colors = [0xff2457c5, 0xff0f8a5f, 0xffc2410c, 0xff7c3aed];
    final files = <IncomingFile>[];
    for (var i = 0; i < 8; i++) {
      final bytes = await renderedScreen(
        ['Minha conta', 'Saldo disponível', 'Tela ${i + 1}', 'Transações'],
        color: Color(colors[i % 4]),
      );
      files.add(IncomingFile('p$i.png', () async => bytes));
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...app.overrides,
          ocrEngineProvider.overrideWith((ref) {
            final e = PpOcrEngine(ref.watch(imageCoreProvider));
            ref.onDispose(e.dispose);
            return e;
          }),
        ],
        child: const ScreenPlayStoreApp(),
      ),
    );
    await tester.pumpAndSettle();
    final box = ProviderScope.containerOf(
      tester.element(find.byType(Navigator).first),
    );
    final hold = box.listen(projectProvider('p'), (_, _) {});
    final c = box.read(projectProvider('p').notifier);
    await c.ready;
    await c.importFiles(files);

    await tester.tap(find.text('Meu Bolso'));
    await tester.pumpAndSettle();
    Finder button(IconData i) => find.byIcon(i);
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    final watch = Stopwatch()..start();
    await frames('lote_de_8', () async {
      await tester.tap(button(Icons.auto_awesome_outlined));
      while (!box.read(projectProvider('p')).project!.processed) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      report['lote_de_8_total_ms'] = watch.elapsedMilliseconds;
    });
    await tester.pumpAndSettle();
    expect(find.byType(CustomScrollView), findsOneWidget);

    final grid = find.byType(CustomScrollView);
    // A primeira volta gera as miniaturas; a medição é do uso contínuo.
    for (var i = 0; i < 2; i++) {
      await tester.fling(grid, Offset(0, i.isEven ? -900 : 900), 3000);
      await tester.pumpAndSettle();
    }
    await frames('rolar_grade', () async {
      for (var i = 0; i < 6; i++) {
        await tester.timedDrag(
          grid,
          Offset(0, i.isEven ? -500 : 500),
          const Duration(milliseconds: 500),
        );
      }
    });

    final first = box.read(projectProvider('p')).project!.items.first;
    await frames('abrir_editor', () async {
      await tester.tap(find.byKey(ValueKey('open-${first.id}')));
      await tester.pumpAndSettle();
    });
    final canvas = find.byType(EditorCanvas);
    final center = tester.getCenter(canvas);
    await tester.tapAt(center);
    await tester.pumpAndSettle();
    await frames('arrastar', () async {
      for (var i = 0; i < 4; i++) {
        await tester.timedDragFrom(
          center,
          Offset(i.isEven ? 60 : -60, i.isEven ? 40 : -40),
          const Duration(milliseconds: 600),
        );
      }
    });
    final editor = tester.widget<EditorCanvas>(canvas).controller;
    await frames('inclinar', () async {
      final shot = editor.document.screenshots.first;
      for (var i = 0; i < 120; i++) {
        editor.previewLayer(
          shot.copyWith(rotation: 12 * math.sin(i / 12)),
        );
        await Future<void>.delayed(const Duration(milliseconds: 16));
      }
      editor.commit();
    });
    final view = tester.widget<EditorCanvas>(canvas).view;
    await frames('zoom', () async {
      for (var i = 0; i < 120; i++) {
        view.value = ViewTransform(1 + 1.5 * math.sin(i / 38).abs());
        await Future<void>.delayed(const Duration(milliseconds: 16));
      }
    });
    hold.close();
  });

  testWidgets('dart x rust', (_) async {
    final r = math.Random(7);
    const w = 1080, h = 1920;
    // Parte chapada e parte com ruído suave, como um print real com fotos.
    final data = Uint8List(w * h * 4);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final i = (y * w + x) * 4, photo = y > 600 && y < 1100;
        final base = photo ? (x * 255 ~/ w) : (y ~/ 120).isEven ? 245 : 90;
        for (var k = 0; k < 3; k++) {
          data[i + k] = (base + (photo ? r.nextInt(12) : 0)).clamp(0, 255);
        }
        data[i + 3] = 255;
      }
    }
    final image = RgbaImage(w, h, data);
    final prob = Float32List(544 * 960);
    for (var i = 0; i < prob.length; i++) {
      prob[i] = (i ~/ 544) % 40 < 14 && i % 544 > 40 && i % 544 < 480 ? .9 : 0;
    }
    final small = await const DartImageCore().resize(image, 270, 480);
    final mask = await const DartImageCore().edgeMask(small);
    const spec = TensorSpec(
      x: 0, y: 0, w: w, h: h, outWidth: 544, outHeight: 960, //
      mean: [0.485, 0.456, 0.406], std: [0.229, 0.224, 0.225],
    );
    final operations = <String, Future<Object?> Function(ImageCore)>{
      'resize': (c) => c.resize(image, 270, 480),
      'palette': (c) => c.palette(small, colors: 8),
      'edges': (c) => c.edgeMask(small),
      'components': (c) => c.components(mask, 270, 480),
      'textBoxes': (c) => c.textBoxes(prob, 544, 960),
      'tensor': (c) => c.tensor(image, spec),
      'png': (c) => c.encodePng(image),
      'jpeg': (c) => c.encodeJpeg(image),
    };
    final cores = <String, ImageCore>{
      'dart': const DartImageCore(),
      'rust': RustImageCore(operations: {...RustOp.values}, fallback: null),
    };
    final out = report['image_core_ms'] = <String, dynamic>{};
    for (final MapEntry(key: name, value: run) in operations.entries) {
      final row = out[name] = <String, dynamic>{};
      for (final MapEntry(key: core, value: c) in cores.entries) {
        final times = <double>[];
        for (var i = 0; i < 9; i++) {
          final s = Stopwatch()..start();
          final result = await run(c);
          times.add(s.elapsedMicroseconds / 1000);
          if (result is Uint8List && (name == 'png' || name == 'jpeg')) {
            row['${core}_bytes'] = result.length;
          }
        }
        times.sort();
        row[core] = round(times[times.length ~/ 2]);
      }
    }
  });
}
