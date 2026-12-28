import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import '../domain/pixel_ops.dart';

/// Na web não há isolates: cede um quadro antes de cada trabalho.
Future<R> runHeavy<R>(R Function() work) =>
    Future.delayed(const Duration(milliseconds: 1), work);

/// O navegador escolhe o nível de compressão; [level] é ignorado aqui.
/// Filtra em blocos, cedendo a thread, e comprime no navegador, fora dela.
Future<Uint8List> encodePngRgb(Uint8List Function() rgb, int w, int h, int level) async {
  final pixels = await runHeavy(rgb);
  final raw = Uint8List(h * (w * 3 + 1));
  const block = 96;
  for (var y = 0; y < h; y += block) {
    await runHeavy(
      () => filterPngRows(pixels, w, y, math.min(h, y + block), raw),
    );
  }
  final stream = web.Blob([raw.toJS].toJS).stream().pipeThrough(
    web.CompressionStream('deflate') as web.ReadableWritablePair,
  );
  final buffer = await web.Response(stream).arrayBuffer().toDart;
  return assemblePng(w, h, buffer.toDart.asUint8List());
}
