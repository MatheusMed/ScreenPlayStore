import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../../core/color_math.dart';
import '../domain/image_core.dart';
import '../domain/pixel_ops.dart';
import 'deflate.dart';

/// Implementação em Dart puro. Sempre disponível, inclusive como reserva.
class DartImageCore implements ImageCore {
  const DartImageCore();

  @override
  String get name => 'dart';

  @override
  Future<RgbaImage> resize(RgbaImage image, int width, int height) =>
      runHeavy(() => resizeRgba(image, width, height));

  @override
  Future<List<PaletteEntry>> palette(RgbaImage image, {int colors = 6}) =>
      runHeavy(() => extractPalette(image, colors));

  @override
  Future<Uint8List> edgeMask(RgbaImage image, {int threshold = 24}) =>
      runHeavy(() => computeEdgeMask(image, threshold));

  @override
  Future<List<PixelBox>> components(
    Uint8List mask,
    int width,
    int height, {
    int minCount = 1,
  }) => runHeavy(
    () => connectedComponents(mask, width, height, minCount: minCount),
  );

  @override
  Future<List<PixelBox>> textBoxes(
    Float32List probability,
    int width,
    int height, {
    double threshold = 0.3,
    double boxThreshold = 0.6,
  }) => runHeavy(
    () => detectTextBoxes(probability, width, height, threshold, boxThreshold),
  );

  @override
  Future<Float32List> tensor(RgbaImage image, TensorSpec spec) =>
      runHeavy(() => buildTensor(image, spec));

  @override
  Future<Uint8List> encodePng(
    RgbaImage image, {
    Argb background = 0xffffffff,
    int level = 6,
  }) => encodePngRgb(
    () => flattenToRgb(image, background),
    image.width,
    image.height,
    level,
  );

  @override
  Future<Uint8List> encodeJpeg(
    RgbaImage image, {
    int quality = 95,
    Argb background = 0xffffffff,
  }) => runHeavy(() {
    final rgb = flattenToRgb(image, background);
    return img.encodeJpg(
      img.Image.fromBytes(
        width: image.width,
        height: image.height,
        bytes: rgb.buffer,
        numChannels: 3,
      ),
      quality: quality,
    );
  });
}
