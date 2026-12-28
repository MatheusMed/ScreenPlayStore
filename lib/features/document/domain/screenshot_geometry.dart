import 'dart:math' as math;

import '../../../core/geometry.dart';
import 'shot_document.dart';

/// Espessura da moldura em relação à largura total do conjunto.
class FrameInsets {
  const FrameInsets(this.side, this.top, this.bottom);
  final double side, top, bottom;

  static FrameInsets of(FrameKind kind) => switch (kind) {
    FrameKind.none => const FrameInsets(0, 0, 0),
    FrameKind.phone => const FrameInsets(0.032, 0.032, 0.032),
    FrameKind.tablet => const FrameInsets(0.035, 0.035, 0.035),
    FrameKind.laptop => const FrameInsets(0.02, 0.025, 0.06),
  };
}

/// Posição do print na imagem final, em pixels. Usada pela pintura, pelo
/// modo automático, pelo editor e pelo validador.
class ScreenshotGeometry {
  ScreenshotGeometry._(this.layer, this.outer, this.screen);

  factory ScreenshotGeometry(ScreenshotLayer s, double cw, double ch) {
    final w = s.width * cw;
    final f = FrameInsets.of(s.frame);
    final sw = w * (1 - f.side * 2);
    final sh = sw / cropAspect(s);
    final h = sh + w * (f.top + f.bottom);
    final outer = NRect.centered(s.cx * cw, s.cy * ch, w, h);
    return ScreenshotGeometry._(
      s,
      outer,
      NRect(outer.x + w * f.side, outer.y + w * f.top, sw, sh),
    );
  }

  final ScreenshotLayer layer;

  /// Contorno externo sem rotação.
  final NRect outer;

  /// Área da tela sem rotação.
  final NRect screen;

  double get radians => layer.rotation * math.pi / 180;

  NRect get outerBounds =>
      rotatedBounds(outer, radians, outer.cx, outer.cy);

  static double cropAspect(ScreenshotLayer s) =>
      (s.crop.w * s.sourceWidth) / (s.crop.h * s.sourceHeight);

  /// Altura do conjunto dividida pela largura.
  static double heightFactor(ScreenshotLayer s) {
    final f = FrameInsets.of(s.frame);
    return (1 - f.side * 2) / cropAspect(s) + f.top + f.bottom;
  }

  /// Converte uma região do print original (0 a 1) em pixels, sem rotação.
  NRect sourceToScreen(NRect r) {
    final c = layer.crop;
    return NRect(
      screen.x + (r.x - c.x) / c.w * screen.w,
      screen.y + (r.y - c.y) / c.h * screen.h,
      r.w / c.w * screen.w,
      r.h / c.h * screen.h,
    );
  }

  /// Converte pixels sem rotação em uma região do print original.
  NRect screenToSource(NRect r) {
    final c = layer.crop;
    return NRect(
      c.x + (r.x - screen.x) / screen.w * c.w,
      c.y + (r.y - screen.y) / screen.h * c.h,
      r.w / screen.w * c.w,
      r.h / screen.h * c.h,
    );
  }

  /// Caixa final da região, já com a rotação.
  NRect regionBounds(NRect source) =>
      rotatedBounds(sourceToScreen(source), radians, outer.cx, outer.cy);

  /// Desfaz a rotação de um ponto da imagem.
  (double, double) unrotate(double x, double y) {
    final c = math.cos(-radians), s = math.sin(-radians);
    final dx = x - outer.cx, dy = y - outer.cy;
    return (outer.cx + dx * c - dy * s, outer.cy + dx * s + dy * c);
  }

  /// Quantas vezes o print é ampliado na saída.
  double get upscale => screen.w / (layer.crop.w * layer.sourceWidth);
}

/// Ampliação aplicada pelo destaque do tipo zoom.
double zoomFactor(double intensity) => 1.08 + intensity * 0.35;

/// Retângulo do recorte ampliado, em pixels, mantido dentro da imagem.
NRect zoomCalloutRect(
  ScreenshotGeometry g,
  NRect region,
  double intensity,
  double cw,
  double ch,
) {
  final b = g.sourceToScreen(region);
  final (cx, cy) = _rotate(b.cx, b.cy, g);
  final margin = cw * 0.03;
  final k = math.min(
    zoomFactor(intensity),
    math.min((cw - margin * 2) / b.w, (ch - margin * 2) / b.h),
  );
  final w = b.w * k, h = b.h * k;
  return NRect(
    (cx - w / 2).clamp(margin, math.max(margin, cw - margin - w)),
    (cy - h / 2).clamp(margin, math.max(margin, ch - margin - h)),
    w,
    h,
  );
}

(double, double) _rotate(double x, double y, ScreenshotGeometry g) {
  final c = math.cos(g.radians), s = math.sin(g.radians);
  final dx = x - g.outer.cx, dy = y - g.outer.cy;
  return (g.outer.cx + dx * c - dy * s, g.outer.cy + dx * s + dy * c);
}
