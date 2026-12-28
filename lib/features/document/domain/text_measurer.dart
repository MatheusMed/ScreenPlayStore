import '../../../core/geometry.dart';
import 'shot_document.dart';

class TextMetrics {
  const TextMetrics({
    required this.bounds,
    required this.lineRects,
    required this.wordsIntact,
  });

  /// Caixa real do texto, em pixels, sem rotação.
  final NRect bounds;

  /// Caixa de cada linha.
  final List<NRect> lineRects;

  /// Falso quando alguma palavra precisou ser quebrada entre linhas.
  final bool wordsIntact;

  double get area => bounds.area;
}

/// Mede o texto exatamente como o renderizador o desenha.
abstract interface class TextMeasurer {
  TextMetrics measure(TextLayer layer, double canvasWidth, double canvasHeight);
}
