import 'dart:typed_data';

import '../../analysis/domain/screen_analysis.dart';
import '../../projects/domain/project.dart';

/// Fonte externa e opcional de frases. Só é chamada depois do consentimento.
abstract interface class CopywriterProvider {
  /// [png] é uma versão reduzida do print.
  Future<List<String>> suggest({
    required Uint8List png,
    required AppInfo app,
    required ScreenType type,
    required Set<String> used,
  });
}
