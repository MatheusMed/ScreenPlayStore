import 'dart:typed_data';

import '../../../core/color_math.dart';
import '../domain/image_core.dart';
import '../domain/pixel_ops.dart';
import 'dart_image_core.dart';
import 'rust_bridge.dart';

/// Operações do núcleo, na numeração usada por `rust/src/lib.rs`.
enum RustOp { resize, palette, edges, components, textBoxes, tensor, png, jpeg }

class RustFailure implements Exception {
  const RustFailure(this.op);
  final RustOp op;

  @override
  String toString() => 'O núcleo em Rust falhou em ${op.name}.';
}

/// Núcleo em Rust com reserva em Dart: se o módulo não carregar ou uma
/// operação falhar, a chamada é refeita em Dart sem erro para o usuário.
class RustImageCore implements ImageCore {
  RustImageCore({
    this.open = openRust,
    this.operations = kept,
    this.fallback = const DartImageCore(),
  });

  /// Operações em que o benchmark mostrou ganho (veja docs/DECISOES.md).
  static const kept = {...RustOp.values};

  final Set<RustOp> operations;

  /// Nulo nos testes, para uma falha do Rust aparecer.
  final ImageCore? fallback;

  /// Só é chamada na primeira operação, para não atrasar a abertura do app.
  final Future<RustRunner?> Function() open;
  late final Future<RustRunner?> _runner = open();

  Future<bool> get available async => await _runner != null;

  @override
  String get name => 'rust';

  Future<T> _call<T>(
    RustOp op,
    List<double> params,
    Uint8List data,
    T Function(Uint8List out) read,
    Future<T> Function(ImageCore core) orElse,
  ) async {
    if (operations.contains(op)) {
      try {
        final run = await _runner;
        final out = await run?.call(op.index, params, data);
        if (out != null) return read(out);
      } on Object {
        // Cai na reserva abaixo.
      }
    }
    final other = fallback;
    if (other == null) throw RustFailure(op);
    return orElse(other);
  }

  static List<double> _size(int w, int h, [List<num> more = const []]) => [
    w.toDouble(),
    h.toDouble(),
    for (final v in more) v.toDouble(),
  ];

  static Uint8List _bytes(TypedData d) =>
      d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes);

  /// Cópia alinhada, porque o resultado pode começar em qualquer endereço.
  static ByteBuffer _aligned(Uint8List d) => Uint8List.fromList(d).buffer;

  static List<PixelBox> _boxes(Uint8List out) {
    final v = _aligned(out).asFloat64List();
    return [
      for (var i = 0; i < v.length; i += 6)
        PixelBox(
          v[i].toInt(),
          v[i + 1].toInt(),
          v[i + 2].toInt(),
          v[i + 3].toInt(),
          v[i + 4].toInt(),
          v[i + 5],
        ),
    ];
  }

  @override
  Future<RgbaImage> resize(RgbaImage image, int width, int height) {
    if (width == image.width && height == image.height) {
      return Future.value(image);
    }
    return _call(
      RustOp.resize,
      _size(image.width, image.height, [width, height]),
      image.data,
      (out) => RgbaImage(width, height, out),
      (c) => c.resize(image, width, height),
    );
  }

  @override
  Future<List<PaletteEntry>> palette(RgbaImage image, {int colors = 6}) =>
      _call(
        RustOp.palette,
        _size(image.width, image.height, [colors]),
        image.data,
        (out) {
          final v = _aligned(out).asFloat64List();
          return [
            for (var i = 0; i < v.length; i += 2)
              PaletteEntry(v[i].toInt(), v[i + 1]),
          ];
        },
        (c) => c.palette(image, colors: colors),
      );

  @override
  Future<Uint8List> edgeMask(RgbaImage image, {int threshold = 24}) => _call(
    RustOp.edges,
    _size(image.width, image.height, [threshold]),
    image.data,
    (out) => out,
    (c) => c.edgeMask(image, threshold: threshold),
  );

  @override
  Future<List<PixelBox>> components(
    Uint8List mask,
    int width,
    int height, {
    int minCount = 1,
  }) => _call(
    RustOp.components,
    _size(width, height, [minCount]),
    mask,
    _boxes,
    (c) => c.components(mask, width, height, minCount: minCount),
  );

  @override
  Future<List<PixelBox>> textBoxes(
    Float32List probability,
    int width,
    int height, {
    double threshold = 0.3,
    double boxThreshold = 0.6,
  }) => _call(
    RustOp.textBoxes,
    _size(width, height, [threshold, boxThreshold]),
    _bytes(probability),
    _boxes,
    (c) => c.textBoxes(
      probability,
      width,
      height,
      threshold: threshold,
      boxThreshold: boxThreshold,
    ),
  );

  @override
  Future<Float32List> tensor(RgbaImage image, TensorSpec t) {
    // Envia só o recorte: o OCR chama isto para cada linha de texto.
    final crop = cropRgba(image, t.x, t.y, t.w, t.h);
    return _call(
      RustOp.tensor,
      _size(t.w, t.h, [
        0,
        0,
        t.w,
        t.h,
        t.outWidth,
        t.outHeight,
        ...t.mean,
        ...t.std,
      ]),
      crop.data,
      (out) => _aligned(out).asFloat32List(),
      (c) => c.tensor(image, t),
    );
  }

  @override
  Future<Uint8List> encodePng(
    RgbaImage image, {
    Argb background = 0xffffffff,
    int level = 6,
  }) => _call(
    RustOp.png,
    _size(image.width, image.height, [background, level]),
    image.data,
    (out) => out,
    (c) => c.encodePng(image, background: background, level: level),
  );

  @override
  Future<Uint8List> encodeJpeg(
    RgbaImage image, {
    int quality = 95,
    Argb background = 0xffffffff,
  }) => _call(
    RustOp.jpeg,
    _size(image.width, image.height, [background, quality]),
    image.data,
    (out) => out,
    (c) => c.encodeJpeg(image, quality: quality, background: background),
  );
}
