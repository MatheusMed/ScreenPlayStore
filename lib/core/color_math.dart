import 'dart:math' as math;

/// Cores como inteiros ARGB (0xAARRGGBB), para o domínio não depender do Flutter.
typedef Argb = int;

int alphaOf(Argb c) => (c >> 24) & 0xff;
int redOf(Argb c) => (c >> 16) & 0xff;
int greenOf(Argb c) => (c >> 8) & 0xff;
int blueOf(Argb c) => c & 0xff;

Argb argb(int a, int r, int g, int b) => (a << 24) | (r << 16) | (g << 8) | b;

Argb opaque(Argb c) => c | 0xff000000;

Argb withAlpha(Argb c, double opacity) =>
    (c & 0x00ffffff) | ((opacity.clamp(0.0, 1.0) * 255).round() << 24);

double _toLinear(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _toSrgb(double c) => c <= 0.0031308
    ? c * 12.92
    : 1.055 * math.pow(c, 1 / 2.4).toDouble() - 0.055;

double _cbrt(double v) =>
    v < 0 ? -math.pow(-v, 1 / 3).toDouble() : math.pow(v, 1 / 3).toDouble();

class OkLab {
  const OkLab(this.l, this.a, this.b);

  factory OkLab.fromRgb(int r8, int g8, int b8) {
    final r = _toLinear(r8 / 255),
        g = _toLinear(g8 / 255),
        b = _toLinear(b8 / 255);
    final l = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    return OkLab(
      0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
      1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
      0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
    );
  }

  factory OkLab.fromArgb(Argb c) =>
      OkLab.fromRgb(redOf(c), greenOf(c), blueOf(c));

  factory OkLab.lch(double l, double c, double h) =>
      OkLab(l, c * math.cos(h), c * math.sin(h));

  final double l, a, b;

  double get chroma => math.sqrt(a * a + b * b);
  double get hue => math.atan2(b, a);

  double distance(OkLab o) => math.sqrt(
    (l - o.l) * (l - o.l) + (a - o.a) * (a - o.a) + (b - o.b) * (b - o.b),
  );

  (double, double, double) _linear() {
    final l_ = l + 0.3963377774 * a + 0.2158037573 * b;
    final m_ = l - 0.1055613458 * a - 0.0638541728 * b;
    final s_ = l - 0.0894841775 * a - 1.2914855480 * b;
    final ll = l_ * l_ * l_, mm = m_ * m_ * m_, ss = s_ * s_ * s_;
    return (
      4.0767416621 * ll - 3.3077115913 * mm + 0.2309699292 * ss,
      -1.2684380046 * ll + 2.6097574011 * mm - 0.3413193965 * ss,
      -0.0041960863 * ll - 0.7034186147 * mm + 1.7076147010 * ss,
    );
  }

  bool get _inGamut {
    final (r, g, b) = _linear();
    const e = 1e-4;
    return r >= -e &&
        r <= 1 + e &&
        g >= -e &&
        g <= 1 + e &&
        b >= -e &&
        b <= 1 + e;
  }

  /// Converte para sRGB reduzindo o croma até a cor caber no gamut.
  Argb toArgb() {
    var c = this;
    for (var i = 0; i < 24 && !c._inGamut; i++) {
      c = OkLab(c.l.clamp(0.0, 1.0), c.a * 0.9, c.b * 0.9);
    }
    final (r, g, b) = c._linear();
    int ch(double v) => (_toSrgb(v.clamp(0.0, 1.0)) * 255).round().clamp(0, 255);
    return argb(255, ch(r), ch(g), ch(b));
  }
}

double relativeLuminance(Argb c) =>
    0.2126 * _toLinear(redOf(c) / 255) +
    0.7152 * _toLinear(greenOf(c) / 255) +
    0.0722 * _toLinear(blueOf(c) / 255);

double contrastRatio(Argb a, Argb b) {
  final la = relativeLuminance(a), lb = relativeLuminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Mistura linear em sRGB, igual à interpolação de gradientes do Flutter.
Argb lerpArgb(Argb a, Argb b, double t) {
  int m(int x, int y) => (x + (y - x) * t).round();
  return argb(
    m(alphaOf(a), alphaOf(b)),
    m(redOf(a), redOf(b)),
    m(greenOf(a), greenOf(b)),
    m(blueOf(a), blueOf(b)),
  );
}

/// Compõe [top] sobre [bottom] opaco.
Argb compositeOver(Argb top, Argb bottom) {
  final a = alphaOf(top) / 255;
  int m(int t, int b) => (t * a + b * (1 - a)).round();
  return argb(
    255,
    m(redOf(top), redOf(bottom)),
    m(greenOf(top), greenOf(bottom)),
    m(blueOf(top), blueOf(bottom)),
  );
}

/// Menor contraste entre [fg] e qualquer uma das cores de fundo.
double minContrast(Argb fg, Iterable<Argb> backgrounds) =>
    backgrounds.map((b) => contrastRatio(fg, b)).fold(21.0, math.min);

/// Aproxima [preferred] de branco ou preto até atingir [target] em todos os fundos.
Argb ensureContrast(Argb preferred, List<Argb> backgrounds, double target) {
  if (minContrast(preferred, backgrounds) >= target) return preferred;
  final white = minContrast(0xffffffff, backgrounds);
  final black = minContrast(0xff000000, backgrounds);
  final goal = white >= black ? 0xffffffff : 0xff000000;
  for (var t = 0.1; t < 1; t += 0.1) {
    final c = lerpArgb(preferred, goal, t);
    if (minContrast(c, backgrounds) >= target) return c;
  }
  return goal;
}
