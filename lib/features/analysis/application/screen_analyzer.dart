import 'dart:math' as math;
import 'dart:typed_data';

import '../../imaging/application/image_decoder.dart';
import '../../imaging/domain/image_core.dart';
import '../../imaging/infrastructure/deflate.dart';
import '../domain/layout_analysis.dart';
import '../domain/ocr_engine.dart';
import '../domain/screen_analysis.dart';

enum AnalysisStage { decoding, reading, analyzing }

/// Analisa um print. A falha do OCR não interrompe: segue a análise clássica.
class ScreenAnalyzer {
  ScreenAnalyzer({required this.core, required this.ocr, this.onOcrError});

  final ImageCore core;
  final OcrEngine? ocr;
  final void Function(Object error)? onOcrError;

  static const readingSide = 1280;
  static const layoutSide = 480;

  Future<ScreenAnalysis> analyze(
    Uint8List bytes, {
    required int width,
    required int height,
    void Function(AnalysisStage stage)? onStage,
    void Function()? checkCancelled,
  }) async {
    onStage?.call(AnalysisStage.decoding);
    final image = await decodePixels(bytes, maxSide: readingSide);
    checkCancelled?.call();

    onStage?.call(AnalysisStage.reading);
    var texts = const <OcrText>[];
    var ocrOk = false;
    final engine = ocr;
    if (engine != null) {
      try {
        texts = await engine.read(image);
        ocrOk = true;
      } on Object catch (e) {
        onOcrError?.call(e);
      }
    }
    checkCancelled?.call();

    onStage?.call(AnalysisStage.analyzing);
    final k = math.min(
      1.0,
      layoutSide / math.max(image.width, image.height),
    );
    final small = await core.resize(
      image,
      math.max(1, (image.width * k).round()),
      math.max(1, (image.height * k).round()),
    );
    final palette = await core.palette(small, colors: 8);
    checkCancelled?.call();
    return runHeavy(
      () => buildAnalysis(
        image: small,
        sourceWidth: width,
        sourceHeight: height,
        palette: palette,
        texts: texts,
        ocrAvailable: ocrOk,
      ),
    );
  }
}
