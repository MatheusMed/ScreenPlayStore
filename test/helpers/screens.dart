import 'package:screen_play_store/core/geometry.dart';
import 'package:screen_play_store/features/analysis/domain/layout_analysis.dart';
import 'package:screen_play_store/features/analysis/domain/screen_analysis.dart';
import 'package:screen_play_store/features/imaging/domain/image_core.dart';
import 'package:screen_play_store/features/imaging/domain/pixel_ops.dart';

import 'fixtures.dart';

const cardRect = NRect(0.08, 0.28, 0.84, 0.24);

/// Tela sintética de celular com barra de status, título e um cartão.
RgbaImage phoneScreen({
  int bg = 0xffffffff,
  int ink = 0xff111111,
  int card = 0xffd8e6ff,
  bool notifications = false,
  bool pill = true,
}) => solidImage(222, 480, bg, [
  (const NRect(0.07, 0.014, 0.09, 0.012), ink),
  if (notifications) ...[
    (const NRect(0.22, 0.014, 0.03, 0.012), ink),
    (const NRect(0.30, 0.014, 0.03, 0.012), ink),
  ],
  (const NRect(0.80, 0.014, 0.04, 0.012), ink),
  (const NRect(0.88, 0.014, 0.06, 0.012), ink),
  (cardRect, card),
  if (pill) (const NRect(0.33, 0.982, 0.34, 0.006), ink),
]);

ScreenAnalysis analyzeSync(
  RgbaImage im, {
  List<OcrText> texts = const [],
  int scale = 4,
}) => buildAnalysis(
  image: im,
  sourceWidth: im.width * scale,
  sourceHeight: im.height * scale,
  palette: extractPalette(im, 8),
  texts: texts,
  ocrAvailable: true,
);

OcrText ocr(String text, [NRect rect = const NRect(0.1, 0.12, 0.6, 0.03)]) =>
    OcrText(rect: rect, text: text, confidence: 0.95);
