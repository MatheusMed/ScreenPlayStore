import 'dart:math' as math;

import 'package:flutter/services.dart' show rootBundle;

import '../../../core/geometry.dart';
import '../../imaging/domain/image_core.dart';
import '../domain/ctc_decoder.dart';
import '../domain/ocr_engine.dart';
import '../domain/screen_analysis.dart';
import 'inference.dart';

/// PP-OCRv5 (detector móvel e reconhecedor latino) executado localmente.
class PpOcrEngine implements OcrEngine {
  PpOcrEngine(this._core);

  static const detector = 'assets/models/ppocrv5_det.onnx';
  static const recognizer = 'assets/models/ppocrv5_latin_rec.onnx';
  static const dictionary = 'assets/models/latin_dict.txt';

  static const _detSide = 960;
  static const _maxLines = 80;
  static const _minConfidence = 0.6;

  final ImageCore _core;
  Future<(InferenceModel, InferenceModel, CtcDecoder)>? _loading;

  // O modelo roda uma imagem por vez, mesmo com várias na fila.
  Future<void> _queue = Future.value();

  Future<(InferenceModel, InferenceModel, CtcDecoder)> _load() async {
    final det = await InferenceModel.open(detector);
    final rec = await InferenceModel.open(recognizer);
    final dict = await rootBundle.loadString(dictionary);
    return (det, rec, CtcDecoder(dict));
  }

  @override
  Future<List<OcrText>> read(RgbaImage image) {
    final result = _queue.then((_) => _read(image));
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<List<OcrText>> _read(RgbaImage image) async {
    final (InferenceModel, InferenceModel, CtcDecoder) loaded;
    try {
      loaded = await (_loading ??= _load());
    } on Object catch (e) {
      _loading = null;
      throw OcrUnavailable(e);
    }
    final (det, rec, decoder) = loaded;

    final k = math.min(1.0, _detSide / math.max(image.width, image.height));
    int side(int v) => math.max(32, (v * k / 32).round() * 32);
    final dw = side(image.width), dh = side(image.height);
    final input = await _core.tensor(
      image,
      TensorSpec(
        x: 0,
        y: 0,
        w: image.width,
        h: image.height,
        outWidth: dw,
        outHeight: dh,
        mean: const [0.485, 0.456, 0.406],
        std: const [0.229, 0.224, 0.225],
      ),
    );
    final (map, _) = await det.run(input, [1, 3, dh, dw]);
    final boxes = await _core.textBoxes(map, dw, dh);
    boxes.sort((a, b) => a.y != b.y ? a.y - b.y : a.x - b.x);

    final out = <OcrText>[];
    for (final b in boxes.take(_maxLines)) {
      final x = b.x * image.width ~/ dw, y = b.y * image.height ~/ dh;
      final w = math.min(image.width - x, (b.w * image.width / dw).ceil());
      final h = math.min(image.height - y, (b.h * image.height / dh).ceil());
      if (w < 4 || h < 4) continue;
      // Largura múltipla de 32, sem esticar mais que o arredondamento.
      final tw = ((48 * w / h / 32).ceil() * 32).clamp(32, 1600);
      final tensor = await _core.tensor(
        image,
        TensorSpec(
          x: x,
          y: y,
          w: w,
          h: h,
          outWidth: tw,
          outHeight: 48,
          mean: const [0.5, 0.5, 0.5],
          std: const [0.5, 0.5, 0.5],
        ),
      );
      final (probs, shape) = await rec.run(tensor, [1, 3, 48, tw]);
      final (text, confidence) = decoder.decode(probs, shape[1], shape[2]);
      if (text.isEmpty || confidence < _minConfidence) continue;
      out.add(
        OcrText(
          rect: NRect(
            x / image.width,
            y / image.height,
            w / image.width,
            h / image.height,
          ),
          text: text,
          confidence: confidence,
        ),
      );
    }
    return out;
  }

  @override
  Future<void> dispose() async {
    final loading = _loading;
    _loading = null;
    if (loading == null) return;
    try {
      final (det, rec, _) = await loading;
      await det.close();
      await rec.close();
    } on Object {
      // Sessão que nem chegou a abrir não precisa ser fechada.
    }
  }
}
