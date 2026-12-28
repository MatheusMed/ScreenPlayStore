import 'dart:ui' as ui;

/// Imagens decodificadas usadas pelo renderizador. A prévia fornece versões
/// reduzidas e a exportação, as originais; o desenho é o mesmo.
abstract interface class ShotAssets {
  ui.Image? image(String assetId);
}

class MapShotAssets implements ShotAssets {
  const MapShotAssets(this.images);
  final Map<String, ui.Image> images;

  @override
  ui.Image? image(String assetId) => images[assetId];

  void dispose() {
    for (final i in images.values) {
      i.dispose();
    }
  }
}
