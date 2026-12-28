import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:screen_play_store/app/app.dart';
import 'package:screen_play_store/app/providers.dart';
import 'package:screen_play_store/features/analysis/domain/layout_analysis.dart';
import 'package:screen_play_store/features/composer/domain/auto_composer.dart';
import 'package:screen_play_store/features/imaging/application/image_decoder.dart';
import 'package:screen_play_store/features/imaging/application/image_import.dart';
import 'package:screen_play_store/features/imaging/domain/image_probe.dart';
import 'package:screen_play_store/features/imaging/infrastructure/dart_image_core.dart';
import 'package:screen_play_store/features/imaging/infrastructure/rust_image_core.dart';
import 'package:screen_play_store/features/projects/domain/project.dart';
import 'package:screen_play_store/features/render/text_layout.dart';
import 'package:screen_play_store/features/specs/domain/store_validator.dart';
import 'package:web/web.dart' as web;

import '../../test/helpers/rendered.dart';

/// Autoteste no navegador, sem janela e sem captura: abre o app real, processa
/// prints com OCR e Rust, exporta e envia um JSON ao `run.dart`.
Future<void> main() async {
  final out = <String, dynamic>{
    'wasm': const bool.fromEnvironment('dart.tool.dart2wasm'),
    'isolated': web.window.crossOriginIsolated,
  };
  final errors = <String>[];
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (d) => errors.add(d.exceptionAsString());
  final box = ProviderContainer();
  runApp(
    UncontrolledProviderScope(container: box, child: const ScreenPlayStoreApp()),
  );
  try {
    await _run(box, out).timeout(const Duration(seconds: 100));
    out['ok'] = errors.isEmpty;
  } on Object catch (e, s) {
    out
      ..['ok'] = false
      ..['error'] = '$e'
      ..['stack'] = '$s'.split('\n').take(8).toList();
  }
  out['flutter_errors'] = errors;
  await http.post(Uri.base.resolve('/__result'), body: jsonEncode(out));
}

Future<void> _run(ProviderContainer box, Map<String, dynamic> out) async {
  final rust = RustImageCore(operations: {...RustOp.values}, fallback: null);
  out['rust'] = await rust.available;

  final repo = box.read(projectRepositoryProvider);
  final id = 'selftest-${DateTime.now().millisecondsSinceEpoch}';
  await repo.save(
    Project(
      id: id,
      app: const AppInfo(name: 'Meu Bolso', category: AppCategory.finance),
      updatedAt: DateTime.now(),
    ),
  );
  box.listen(projectProvider(id), (_, _) {});
  final c = box.read(projectProvider(id).notifier);
  await c.ready;
  final pngs = [
    for (var i = 0; i < 2; i++)
      await renderedScreen(['Saldo disponível', 'Tela ${i + 1}', 'Transações']),
  ];
  final rejected = await c.importFiles([
    for (final (i, b) in pngs.indexed) IncomingFile('p$i.png', () async => b),
  ]);
  if (rejected.isNotEmpty) throw StateError('importação recusada');

  // Maior pausa da interface: um temporizador curto mede o atraso.
  var worst = 0, last = DateTime.now();
  final blocks = out['blocks'] = <String>[];
  final beat = Timer.periodic(const Duration(milliseconds: 4), (_) {
    final now = DateTime.now();
    final gap = now.difference(last).inMilliseconds;
    if (gap > worst) worst = gap;
    if (gap > 50) {
      final stages = box.read(projectProvider(id)).stages.values;
      blocks.add('$gap ms: ${stages.map((s) => s.name).join(', ')}');
    }
    last = now;
  });
  final watch = Stopwatch()..start();
  await c.process();
  out['process_ms'] = watch.elapsedMilliseconds;
  beat.cancel();
  out['longest_block_ms'] = worst;
  final p = box.read(projectProvider(id)).project!;
  out['ocr'] = p.items.every((i) => i.analysis?.ocrAvailable ?? false);
  out['texts'] = [for (final t in p.items.first.analysis?.texts ?? []) t.text];
  out['processed'] = p.processed;

  box.listen(exportProvider(id), (_, _) {});
  watch.reset();
  await box.read(exportProvider(id).notifier).start();
  out['export_ms'] = watch.elapsedMilliseconds;
  final e = box.read(exportProvider(id));
  out['files'] = [
    for (final f in e.files)
      {
        'name': f.name,
        'bytes': f.bytes.length,
        'color_type': f.bytes[25],
        'valid': validateFile(probeImage(f.bytes)!, p.format).isEmpty,
      },
  ];
  final thumb = await box
      .read(previewImagesProvider)
      .thumbnail(p.items.first.document!, 360);
  out['thumbnail'] = thumb == null ? null : '${thumb.width}x${thumb.height}';
  await c.saved;
  out['reloaded'] = (await repo.load(id))?.items.length;
  if (!p.processed || !e.complete) throw StateError('fluxo incompleto');
  if (thumb == null) throw StateError('miniatura não gerada');
  if (out['rust'] != true) throw StateError('Rust indisponível');
  if (!(out['texts'] as List).contains('Saldo disponível')) {
    // Repete sem a reserva, para mostrar o motivo.
    final image = await decodePixels(pngs.first);
    await box.read(ocrEngineProvider)!.read(image);
    throw StateError('OCR não leu o texto esperado');
  }

  final image = await decodePixels(pngs.first);
  final parts = out['main_thread_ms'] = <String, int>{};
  int spent(void Function() f) {
    final s = Stopwatch()..start();
    f();
    return s.elapsedMilliseconds;
  }

  final small = await rust.resize(image, 270, 480);
  final palette = await rust.palette(small, colors: 8);
  parts['buildAnalysis'] = spent(
    () => buildAnalysis(
      image: small,
      sourceWidth: 1080,
      sourceHeight: 1920,
      palette: palette,
      texts: const [],
      ocrAvailable: true,
    ),
  );
  final floats = Float32List(3 * 544 * 960).toJS;
  parts['copiar_f32_para_dart'] = spent(
    () => Float32List.fromList(floats.toDart),
  );
  final bytes = Uint8List(1080 * 1920 * 4);
  parts['copiar_rgba_para_js'] = spent(() => bytes.toJS);
  final doc = p.items.first.document!;
  parts['compor'] = spent(
    () => compositionProblems(doc, const FlutterTextMeasurer()),
  );
  final times = out['image_core_ms'] = <String, dynamic>{};
  for (final core in [const DartImageCore(), rust]) {
    final row = times[core.name] = <String, dynamic>{};
    for (final (name, run) in <(String, Future<Object> Function())>[
      ('resize', () => core.resize(image, 270, 480)),
      ('palette', () => core.palette(image)),
      ('png', () => core.encodePng(image)),
      ('jpeg', () => core.encodeJpeg(image)),
    ]) {
      final all = <int>[];
      for (var i = 0; i < 5; i++) {
        final s = Stopwatch()..start();
        await run();
        all.add(s.elapsedMilliseconds);
      }
      row[name] = (all..sort())[2];
    }
  }
  await repo.delete(id);
}
