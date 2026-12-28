import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../core/geometry.dart';
import '../document/domain/shot_document.dart';
import '../document/domain/text_measurer.dart';

TextSpan _span(TextLayer l, TextStyle style) {
  final word = l.emphasis?.trim() ?? '';
  final at = word.isEmpty
      ? -1
      : l.text.toLowerCase().indexOf(word.toLowerCase());
  if (at < 0) return TextSpan(text: l.text, style: style);
  final end = math.min(l.text.length, at + word.length);
  return TextSpan(
    style: style,
    children: [
      TextSpan(text: l.text.substring(0, at)),
      TextSpan(
        text: l.text.substring(at, end),
        style: TextStyle(color: Color(l.emphasisColor)),
      ),
      TextSpan(text: l.text.substring(end)),
    ],
  );
}

/// Monta o texto. Todos os tamanhos são proporcionais à largura da imagem.
TextPainter layoutText(TextLayer l, double canvasWidth) {
  final shadow = l.shadow;
  final style = TextStyle(
    fontFamily: l.fontFamily,
    fontSize: l.fontSize * canvasWidth,
    fontWeight: FontWeight.values.firstWhere(
      (w) => w.value == l.weight,
      orElse: () => FontWeight.w700,
    ),
    color: Color(l.color),
    letterSpacing: l.letterSpacing * canvasWidth,
    height: l.lineHeight,
    shadows: [
      if (shadow != null)
        Shadow(
          color: Color(shadow.color),
          blurRadius: shadow.blur * canvasWidth,
          offset: Offset(shadow.dx * canvasWidth, shadow.dy * canvasWidth),
        ),
    ],
  );
  return TextPainter(
    text: _span(l, style),
    textDirection: TextDirection.ltr,
    textScaler: TextScaler.noScaling,
    textAlign: switch (l.align) {
      TextAlignment.left => TextAlign.left,
      TextAlignment.center => TextAlign.center,
      TextAlignment.right => TextAlign.right,
    },
  )..layout(
    minWidth: math.max(1, l.rect.w * canvasWidth),
    maxWidth: math.max(1, l.rect.w * canvasWidth),
  );
}

class FlutterTextMeasurer implements TextMeasurer {
  const FlutterTextMeasurer();

  @override
  TextMetrics measure(TextLayer l, double cw, double ch) {
    final x = l.rect.x * cw, y = l.rect.y * ch;
    final p = layoutText(l, cw);
    try {
      if (l.text.trim().isEmpty) {
        return TextMetrics(
          bounds: NRect(x, y, 0, 0),
          lineRects: const [],
          wordsIntact: true,
        );
      }
      final lines = [
        for (final m in p.computeLineMetrics())
          NRect(x + m.left, y + m.baseline - m.ascent, m.width, m.height),
      ];
      var intact = true;
      var at = 0;
      while (at < l.text.length) {
        final line = p.getLineBoundary(TextPosition(offset: at));
        if (line.end <= at) break;
        at = line.end;
        if (at < l.text.length) {
          final around = l.text.substring(at - 1, at + 1);
          if (!RegExp(r'[\s\-–—]').hasMatch(around)) intact = false;
          if (l.text[at] == '\n') at++;
        }
      }
      // Palavra mais larga que a área também conta como cortada.
      if (p.minIntrinsicWidth > l.rect.w * cw + 0.5) intact = false;
      return TextMetrics(
        bounds: lines.reduce((a, b) => a.union(b)),
        lineRects: lines,
        wordsIntact: intact,
      );
    } finally {
      p.dispose();
    }
  }
}
