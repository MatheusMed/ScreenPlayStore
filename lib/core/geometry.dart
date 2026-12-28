import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'geometry.freezed.dart';
part 'geometry.g.dart';

/// Retângulo em coordenadas normalizadas (0 a 1) ou em pixels, conforme o uso.
@freezed
abstract class NRect with _$NRect {
  const NRect._();

  const factory NRect(double x, double y, double w, double h) = _NRect;

  factory NRect.fromJson(Map<String, dynamic> json) => _$NRectFromJson(json);

  factory NRect.ltrb(double l, double t, double r, double b) =>
      NRect(l, t, r - l, b - t);

  factory NRect.centered(double cx, double cy, double w, double h) =>
      NRect(cx - w / 2, cy - h / 2, w, h);

  static const full = NRect(0, 0, 1, 1);

  double get right => x + w;
  double get bottom => y + h;
  double get cx => x + w / 2;
  double get cy => y + h / 2;
  double get area => math.max(0, w) * math.max(0, h);

  NRect scale(double sx, double sy) => NRect(x * sx, y * sy, w * sx, h * sy);

  NRect shift(double dx, double dy) => NRect(x + dx, y + dy, w, h);

  NRect inflate(double dx, double dy) =>
      NRect(x - dx, y - dy, w + dx * 2, h + dy * 2);

  NRect union(NRect o) => NRect.ltrb(
    math.min(x, o.x),
    math.min(y, o.y),
    math.max(right, o.right),
    math.max(bottom, o.bottom),
  );

  NRect? intersect(NRect o) {
    final l = math.max(x, o.x), t = math.max(y, o.y);
    final r = math.min(right, o.right), b = math.min(bottom, o.bottom);
    return r > l && b > t ? NRect.ltrb(l, t, r, b) : null;
  }

  bool overlaps(NRect o) => intersect(o) != null;

  bool contains(NRect o, [double eps = 1e-6]) =>
      o.x >= x - eps &&
      o.y >= y - eps &&
      o.right <= right + eps &&
      o.bottom <= bottom + eps;

  bool containsPoint(double px, double py) =>
      px >= x && px <= right && py >= y && py <= bottom;

  /// Mantém o retângulo dentro de 0..1, preservando o tamanho quando possível.
  NRect clampUnit([double minSize = 0.01]) {
    final cw = w.clamp(minSize, 1.0), ch = h.clamp(minSize, 1.0);
    return NRect(x.clamp(0.0, 1 - cw), y.clamp(0.0, 1 - ch), cw, ch);
  }
}

/// Caixa alinhada aos eixos que envolve [r] girado [radians] em torno de (cx, cy).
NRect rotatedBounds(NRect r, double radians, double cx, double cy) {
  if (radians == 0) return r;
  final c = math.cos(radians), s = math.sin(radians);
  var l = double.infinity, t = double.infinity;
  var rr = double.negativeInfinity, b = double.negativeInfinity;
  for (final (px, py) in [
    (r.x, r.y),
    (r.right, r.y),
    (r.x, r.bottom),
    (r.right, r.bottom),
  ]) {
    final dx = px - cx, dy = py - cy;
    final qx = cx + dx * c - dy * s, qy = cy + dx * s + dy * c;
    l = math.min(l, qx);
    t = math.min(t, qy);
    rr = math.max(rr, qx);
    b = math.max(b, qy);
  }
  return NRect.ltrb(l, t, rr, b);
}
