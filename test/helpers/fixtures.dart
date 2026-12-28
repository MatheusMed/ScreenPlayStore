import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:screen_play_store/core/geometry.dart';
import 'package:screen_play_store/features/document/domain/shot_document.dart';
import 'package:screen_play_store/features/imaging/domain/image_core.dart';
import 'package:screen_play_store/features/imaging/infrastructure/dart_image_core.dart';
import 'package:screen_play_store/features/specs/domain/play_store_specs.dart';

/// Carrega as fontes reais, para medir o texto como no app.
Future<void> loadAppFonts() async {
  for (final family in ['Poppins', 'Barlow', 'Kanit', 'Lato', 'DMSerifDisplay']) {
    final loader = FontLoader(family);
    for (final f in Directory('assets/fonts').listSync().whereType<File>()) {
      if (f.uri.pathSegments.last.startsWith(family)) {
        final bytes = f.readAsBytesSync();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
    }
    await loader.load();
  }
}

/// Imagem sintética feita de retângulos.
RgbaImage solidImage(int w, int h, int color, [List<(NRect, int)> rects = const []]) {
  final d = Uint8List(w * h * 4);
  void fill(int l, int t, int r, int b, int c) {
    for (var y = t; y < b; y++) {
      for (var x = l; x < r; x++) {
        final i = (y * w + x) * 4;
        d[i] = c >> 16 & 255;
        d[i + 1] = c >> 8 & 255;
        d[i + 2] = c & 255;
        d[i + 3] = c >> 24 & 255;
      }
    }
  }

  fill(0, 0, w, h, color);
  for (final (r, c) in rects) {
    fill(
      (r.x * w).round(),
      (r.y * h).round(),
      (r.right * w).round(),
      (r.bottom * h).round(),
      c,
    );
  }
  return RgbaImage(w, h, d);
}

Future<Uint8List> pngBytes(RgbaImage i) => const DartImageCore().encodePng(i);

Future<ui.Image> toUiImage(RgbaImage i) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(i.data);
  final d = ui.ImageDescriptor.raw(
    buffer,
    width: i.width,
    height: i.height,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final codec = await d.instantiateCodec();
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  return image;
}

ScreenshotLayer shotLayer({
  String id = 'shot',
  String assetId = 'a',
  int w = 1080,
  int h = 1920,
}) => ScreenshotLayer(id: id, assetId: assetId, sourceWidth: w, sourceHeight: h);

ShotDocument sampleDoc({
  StoreFormat format = StoreFormat.phonePortrait,
  ShotBackground background = const ShotBackground.solid(color: 0xff203040),
  List<ShotLayer>? layers,
}) => ShotDocument(
  id: 'doc',
  format: format,
  background: background,
  layers:
      layers ??
      [
        shotLayer(),
        const TextLayer(
          id: 'text',
          text: 'Organize seus gastos',
          rect: NRect(0.08, 0.04, 0.84, 0.15),
        ),
      ],
);
