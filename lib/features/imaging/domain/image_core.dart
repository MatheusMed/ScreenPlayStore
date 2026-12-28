import 'dart:typed_data';

import '../../../core/color_math.dart';

/// Imagem RGBA de 8 bits por canal, com alfa não pré-multiplicado.
class RgbaImage {
  RgbaImage(this.width, this.height, this.data)
    : assert(data.length == width * height * 4);

  final int width, height;
  final Uint8List data;

  Argb pixel(int x, int y) {
    final i = (y * width + x) * 4;
    return argb(data[i + 3], data[i], data[i + 1], data[i + 2]);
  }
}

class PaletteEntry {
  const PaletteEntry(this.color, this.weight);
  final Argb color;

  /// Fração da imagem coberta pela cor.
  final double weight;
}

/// Retângulo em pixels, com a quantidade de pontos e a pontuação média.
class PixelBox {
  const PixelBox(this.x, this.y, this.w, this.h, this.count, [this.score = 1]);
  final int x, y, w, h, count;
  final double score;

  @override
  String toString() => 'PixelBox($x,$y,$w,$h n=$count s=$score)';
}

/// Recorte, redimensionamento e normalização para a entrada de um modelo.
class TensorSpec {
  const TensorSpec({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.outWidth,
    required this.outHeight,
    required this.mean,
    required this.std,
  });

  final int x, y, w, h, outWidth, outHeight;

  /// Média e desvio na ordem de saída dos canais (BGR).
  final List<double> mean, std;
}

/// Operações pesadas por pixel. Existe uma versão em Dart e outra em Rust, e
/// as duas passam pelos mesmos testes de contrato.
abstract interface class ImageCore {
  String get name;

  /// Redução por média de área; ampliação bilinear.
  Future<RgbaImage> resize(RgbaImage image, int width, int height);

  /// Cores dominantes agrupadas em OKLab, da mais para a menos frequente.
  Future<List<PaletteEntry>> palette(RgbaImage image, {int colors = 6});

  /// Máscara 0/1 dos pontos com variação de cor acima de [threshold].
  Future<Uint8List> edgeMask(RgbaImage image, {int threshold = 24});

  /// Componentes conectados (8 vizinhos), em ordem de varredura.
  Future<List<PixelBox>> components(
    Uint8List mask,
    int width,
    int height, {
    int minCount = 1,
  });

  /// Pós-processamento do detector de texto.
  Future<List<PixelBox>> textBoxes(
    Float32List probability,
    int width,
    int height, {
    double threshold = 0.3,
    double boxThreshold = 0.6,
  });

  /// Tensor CHW em BGR.
  Future<Float32List> tensor(RgbaImage image, TensorSpec spec);

  /// PNG de 24 bits (color type 2), com a transparência composta em [background].
  /// [level] vai de 1 (rápido) a 9 (menor arquivo).
  Future<Uint8List> encodePng(
    RgbaImage image, {
    Argb background = 0xffffffff,
    int level = 6,
  });

  Future<Uint8List> encodeJpeg(
    RgbaImage image, {
    int quality = 95,
    Argb background = 0xffffffff,
  });
}
