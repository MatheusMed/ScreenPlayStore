import 'dart:ui' as ui;

import '../document/domain/shot_document.dart';
import '../imaging/domain/image_core.dart';
import 'paint_shot.dart';
import 'shot_assets.dart';

ui.Picture _record(ShotDocument doc, ShotAssets assets, int w, int h) {
  final recorder = ui.PictureRecorder();
  paintShot(
    ui.Canvas(recorder),
    ui.Size(w.toDouble(), h.toDouble()),
    doc,
    assets,
  );
  return recorder.endRecording();
}

/// Redesenha o documento no tamanho pedido. Quem chama libera a imagem.
ui.Image renderImageSync(ShotDocument doc, ShotAssets assets, int w, int h) {
  final picture = _record(doc, assets, w, h);
  try {
    return picture.toImageSync(w, h);
  } finally {
    picture.dispose();
  }
}

/// Pixels do arquivo final, no tamanho exato do formato.
Future<RgbaImage> renderPixels(ShotDocument doc, ShotAssets assets) async {
  final w = doc.format.width, h = doc.format.height;
  final picture = _record(doc, assets, w, h);
  ui.Image? image;
  try {
    image = await picture.toImage(w, h);
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    if (data == null) throw StateError('Falha ao ler os pixels da imagem.');
    return RgbaImage(w, h, data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
  } finally {
    image?.dispose();
    picture.dispose();
  }
}
