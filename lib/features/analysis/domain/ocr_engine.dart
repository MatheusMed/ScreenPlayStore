import '../../imaging/domain/image_core.dart';
import 'screen_analysis.dart';

/// Leitor de texto local. Lança exceção quando não está disponível.
abstract interface class OcrEngine {
  Future<List<OcrText>> read(RgbaImage image);
  Future<void> dispose();
}

class OcrUnavailable implements Exception {
  const OcrUnavailable(this.cause);
  final Object cause;

  @override
  String toString() => 'OCR indisponível: $cause';
}
