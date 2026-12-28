import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../domain/image_core.dart';

/// Decodifica fora da thread da interface, já reduzindo quando [maxSide] é dado.
/// A orientação EXIF é aplicada pelo próprio decodificador.
Future<ui.Image> decodeUiImage(Uint8List bytes, {int? maxSide}) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  final codec = await ui.instantiateImageCodecWithSize(
    buffer,
    getTargetSize: (w, h) {
      final big = math.max(w, h);
      if (maxSide == null || big <= maxSide) return const ui.TargetImageSize();
      final k = maxSide / big;
      return ui.TargetImageSize(
        width: math.max(1, (w * k).round()),
        height: math.max(1, (h * k).round()),
      );
    },
  );
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

Future<RgbaImage> decodePixels(Uint8List bytes, {int? maxSide}) async {
  final image = await decodeUiImage(bytes, maxSide: maxSide);
  try {
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    if (data == null) throw StateError('Imagem sem pixels.');
    return RgbaImage(
      image.width,
      image.height,
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
  } finally {
    image.dispose();
  }
}
