/// Regras de manipulação das camadas, em pixels do formato final.
library;

import 'dart:math' as math;

import '../../../core/geometry.dart';
import '../../document/domain/screenshot_geometry.dart';
import '../../document/domain/shot_document.dart';
import '../../document/domain/text_measurer.dart';

class LayerFrame {
  const LayerFrame(this.rect, this.degrees, this.cx, this.cy);

  /// Área sem rotação; gira [degrees] em torno de (cx, cy).
  final NRect rect;
  final double degrees, cx, cy;

  double get radians => degrees * math.pi / 180;
  NRect get bounds => rotatedBounds(rect, radians, cx, cy);

  (double, double) toLocal(double x, double y) => _turn(x, y, -radians);
  (double, double) toCanvas(double x, double y) => _turn(x, y, radians);

  (double, double) _turn(double x, double y, double a) {
    final c = math.cos(a), s = math.sin(a), dx = x - cx, dy = y - cy;
    return (cx + dx * c - dy * s, cy + dx * s + dy * c);
  }
}

class LayerEditor {
  LayerEditor(this.doc, this.measurer);

  final ShotDocument doc;
  final TextMeasurer measurer;

  double get w => doc.format.width.toDouble();
  double get h => doc.format.height.toDouble();

  ScreenshotGeometry? _target(String id) {
    final s = doc.screenshot(id);
    return s == null ? null : ScreenshotGeometry(s, w, h);
  }

  LayerFrame? frameOf(ShotLayer layer) {
    LayerFrame around(NRect r, double degrees) =>
        LayerFrame(r, degrees, r.cx, r.cy);
    LayerFrame? inShot(String id, NRect region) {
      final g = _target(id);
      return g == null
          ? null
          : LayerFrame(
              g.sourceToScreen(region),
              g.layer.rotation,
              g.outer.cx,
              g.outer.cy,
            );
    }

    return switch (layer) {
      final ScreenshotLayer s => around(
        ScreenshotGeometry(s, w, h).outer,
        s.rotation,
      ),
      final TextLayer t => around(() {
        final b = measurer.measure(t, w, h).bounds;
        return b.w > 0 ? b : t.rect.scale(w, h);
      }(), t.rotation),
      final ShapeLayer s => around(s.rect.scale(w, h), s.rotation),
      HighlightLayer(:final targetId, :final region) => inShot(targetId, region),
      BlurLayer(:final targetId, :final region) => inShot(targetId, region),
    };
  }

  /// Camada visível e desbloqueada mais acima no ponto.
  String? hitTest(double x, double y, {double slop = 0}) {
    String? shot;
    // Regiões ficam sobre o print, então vencem quando estão na mesma posição.
    for (final l in doc.layers.reversed) {
      if (!l.visible || l.locked) continue;
      final f = frameOf(l);
      if (f == null) continue;
      final (lx, ly) = f.toLocal(x, y);
      if (!f.rect.inflate(slop, slop).containsPoint(lx, ly)) continue;
      if (l is ScreenshotLayer) {
        shot ??= l.id;
      } else if (shot == null || l is BlurLayer) {
        return l.id;
      }
    }
    return shot;
  }

  ShotLayer moved(ShotLayer layer, double dx, double dy) {
    NRect region(String id, NRect r) {
      final g = _target(id);
      if (g == null) return r;
      final a = -g.radians;
      final lx = dx * math.cos(a) - dy * math.sin(a);
      final ly = dx * math.sin(a) + dy * math.cos(a);
      final c = g.layer.crop;
      return r
          .shift(lx / g.screen.w * c.w, ly / g.screen.h * c.h)
          .clampUnit();
    }

    return switch (layer) {
      final ScreenshotLayer s => s.copyWith(cx: s.cx + dx / w, cy: s.cy + dy / h),
      final TextLayer t => t.copyWith(rect: t.rect.shift(dx / w, dy / h)),
      final ShapeLayer s => s.copyWith(rect: s.rect.shift(dx / w, dy / h)),
      final HighlightLayer l => l.copyWith(region: region(l.targetId, l.region)),
      final BlurLayer b => b.copyWith(region: region(b.targetId, b.region)),
    };
  }

  /// Redimensiona levando um canto até (x, y). O centro fica parado, exceto
  /// nas regiões, em que o canto oposto é que fica.
  ShotLayer resized(ShotLayer original, double x, double y, {int corner = 2}) {
    final f = frameOf(original);
    if (f == null) return original;
    final (lx, ly) = f.toLocal(x, y);
    final r = f.rect;
    double factor() {
      final before = math.sqrt(r.w * r.w + r.h * r.h) / 2;
      final now = math.sqrt(math.pow(lx - r.cx, 2) + math.pow(ly - r.cy, 2));
      return before == 0 ? 1 : now / before;
    }

    NRect region(String id) {
      final g = _target(id)!;
      final ox = corner == 0 || corner == 3 ? r.right : r.x;
      final oy = corner == 0 || corner == 1 ? r.bottom : r.y;
      final s = g.screenToSource(
        NRect.ltrb(math.min(ox, lx), math.min(oy, ly), math.max(ox, lx), math.max(oy, ly)),
      );
      return (s.intersect(NRect.full) ?? const NRect(0, 0, 0.02, 0.02))
          .clampUnit(0.02);
    }

    switch (original) {
      case final ScreenshotLayer s:
        return s.copyWith(width: (s.width * factor()).clamp(0.08, 3.0));
      case final TextLayer t:
        final size = (t.fontSize * factor()).clamp(0.012, 0.4);
        final k = size / t.fontSize;
        final width = t.rect.w * k;
        final next = t.copyWith(
          fontSize: size,
          rect: NRect(t.rect.cx - width / 2, t.rect.y, width, t.rect.h * k),
        );
        // Mantém o centro vertical do texto medido.
        final after = measurer.measure(next, w, h).bounds;
        return next.copyWith(
          rect: next.rect.shift(0, (r.cy - after.cy) / h),
        );
      case final ShapeLayer s:
        return s.copyWith(
          rect: NRect.centered(
            r.cx / w,
            r.cy / h,
            math.max(0.02, (lx - r.cx).abs() * 2 / w),
            math.max(0.008, (ly - r.cy).abs() * 2 / h),
          ),
        );
      case final HighlightLayer l:
        return l.copyWith(region: region(l.targetId));
      case final BlurLayer b:
        return b.copyWith(region: region(b.targetId));
    }
  }

  static bool canRotate(ShotLayer l) =>
      l is ScreenshotLayer || l is TextLayer || l is ShapeLayer;

  static ShotLayer rotated(ShotLayer l, double degrees) {
    var d = (degrees + 180) % 360 - 180;
    // Encaixa nos ângulos retos.
    for (final s in const [-180.0, -90.0, 0.0, 90.0, 180.0]) {
      if ((d - s).abs() < 2) d = s;
    }
    return switch (l) {
      final ScreenshotLayer s => s.copyWith(rotation: d),
      final TextLayer t => t.copyWith(rotation: d),
      final ShapeLayer s => s.copyWith(rotation: d),
      _ => l,
    };
  }

  /// Encosta a camada na margem esquerda ou direita, ou a centraliza. No texto,
  /// alinha também as linhas entre si.
  ShotLayer placed(ShotLayer l, TextAlignment side) {
    final layer = l is TextLayer ? l.copyWith(align: side) : l;
    final b = frameOf(layer)?.bounds;
    if (b == null) return l;
    // Camadas largas usam margem menor, para os três lados serem distintos.
    final margin = math.min(w * 0.06, math.max(0.0, (w - b.w) / 4));
    return moved(
      layer,
      switch (side) {
        TextAlignment.left => margin - b.x,
        TextAlignment.center => w / 2 - b.cx,
        TextAlignment.right => w - margin - b.right,
      },
      0,
    );
  }

  /// Um passo maior ou menor: 4 px na fonte ou 2% na largura do print.
  ShotLayer stepped(ShotLayer l, int direction) => switch (l) {
    final TextLayer t => t.copyWith(
      fontSize: (((t.fontSize * w).round() + 4 * direction) / w).clamp(
        0.012,
        0.4,
      ),
    ),
    final ScreenshotLayer s => s.copyWith(
      width: (s.width + 0.02 * direction).clamp(0.08, 3.0),
    ),
    _ => l,
  };

  ShotLayer centered(ShotLayer l, {required bool horizontal}) {
    final b = frameOf(l)?.bounds;
    if (b == null) return l;
    return horizontal
        ? moved(l, w / 2 - b.cx, 0)
        : moved(l, 0, h / 2 - b.cy);
  }

  /// Ajusta um deslocamento para encaixar em guias próximas.
  SnapResult snap(ShotLayer layer, double dx, double dy, double tolerance) {
    final b = frameOf(layer)?.bounds.shift(dx, dy);
    if (b == null) return SnapResult(dx, dy, null, null);
    final xs = [w / 2, w * 0.05, w * 0.95], ys = [h / 2, h * 0.05, h * 0.95];
    for (final o in doc.layers) {
      if (o.id == layer.id || !o.visible || !canRotate(o)) continue;
      final f = frameOf(o)?.bounds;
      if (f == null) continue;
      xs.addAll([f.cx, f.x, f.right]);
      ys.addAll([f.cy, f.y, f.bottom]);
    }
    (double, double)? best(List<double> guides, List<double> edges) {
      (double, double)? found;
      for (final g in guides) {
        for (final e in edges) {
          final d = g - e;
          if (d.abs() <= tolerance && (found == null || d.abs() < found.$1.abs())) {
            found = (d, g);
          }
        }
      }
      return found;
    }

    final sx = best(xs, [b.cx, b.x, b.right]);
    final sy = best(ys, [b.cy, b.y, b.bottom]);
    return SnapResult(dx + (sx?.$1 ?? 0), dy + (sy?.$1 ?? 0), sx?.$2, sy?.$2);
  }
}

class SnapResult {
  const SnapResult(this.dx, this.dy, this.guideX, this.guideY);
  final double dx, dy;

  /// Linhas-guia a mostrar, em pixels da imagem.
  final double? guideX, guideY;
}
