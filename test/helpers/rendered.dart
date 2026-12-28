import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// Tela de aplicativo desenhada por código, com texto de verdade.
Future<Uint8List> renderedScreen(
  List<String> lines, {
  int width = 1080,
  int height = 1920,
  Color color = const Color(0xff2457c5),
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas
    ..drawColor(const Color(0xffffffff), BlendMode.src)
    ..drawRect(Rect.fromLTWH(0, 0, width * 1.0, 220), Paint()..color = color);
  for (final (i, line) in lines.indexed) {
    final y = 90.0 + i * 200;
    if (i > 0) {
      canvas.drawRRect(
        RRect.fromLTRBR(
          50,
          y - 30,
          width - 50.0,
          y + 120,
          const Radius.circular(24),
        ),
        Paint()..color = const Color(0xffeef2fb),
      );
    }
    TextPainter(
        text: TextSpan(
          text: line,
          style: TextStyle(
            fontFamily: 'Barlow',
            fontSize: 52,
            fontWeight: FontWeight.w600,
            color: i == 0 ? const Color(0xffffffff) : const Color(0xff1b1f2a),
          ),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout(maxWidth: width - 160)
      ..paint(canvas, Offset(80, y))
      ..dispose();
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();
  return data!.buffer.asUint8List();
}
