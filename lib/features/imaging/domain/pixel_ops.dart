/// Núcleo síncrono das operações de imagem, sem dependência de plataforma.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../../../core/color_math.dart';
import 'image_core.dart';

RgbaImage resizeRgba(RgbaImage src, int dw, int dh) {
  if (dw == src.width && dh == src.height) return src;
  final down = dw <= src.width && dh <= src.height;
  return RgbaImage(dw, dh, down ? _area(src, dw, dh) : _bilinear(src, dw, dh));
}

Uint8List _area(RgbaImage src, int dw, int dh) {
  final out = Uint8List(dw * dh * 4);
  final s = src.data, sw = src.width, sh = src.height;
  for (var y = 0; y < dh; y++) {
    final y0 = y * sh ~/ dh, y1 = math.max(y0 + 1, (y + 1) * sh ~/ dh);
    for (var x = 0; x < dw; x++) {
      final x0 = x * sw ~/ dw, x1 = math.max(x0 + 1, (x + 1) * sw ~/ dw);
      var r = 0, g = 0, b = 0, a = 0;
      for (var yy = y0; yy < y1; yy++) {
        var i = (yy * sw + x0) * 4;
        for (var xx = x0; xx < x1; xx++, i += 4) {
          r += s[i];
          g += s[i + 1];
          b += s[i + 2];
          a += s[i + 3];
        }
      }
      final n = (y1 - y0) * (x1 - x0), o = (y * dw + x) * 4, h = n >> 1;
      out[o] = (r + h) ~/ n;
      out[o + 1] = (g + h) ~/ n;
      out[o + 2] = (b + h) ~/ n;
      out[o + 3] = (a + h) ~/ n;
    }
  }
  return out;
}

Uint8List _bilinear(RgbaImage src, int dw, int dh) {
  final out = Uint8List(dw * dh * 4);
  final s = src.data, sw = src.width, sh = src.height;
  for (var y = 0; y < dh; y++) {
    final fy = ((y + 0.5) * sh / dh - 0.5).clamp(0.0, sh - 1.0);
    final y0 = fy.floor(), y1 = math.min(y0 + 1, sh - 1);
    final ty = fy - y0;
    for (var x = 0; x < dw; x++) {
      final fx = ((x + 0.5) * sw / dw - 0.5).clamp(0.0, sw - 1.0);
      final x0 = fx.floor(), x1 = math.min(x0 + 1, sw - 1);
      final tx = fx - x0;
      final a = (y0 * sw + x0) * 4, b = (y0 * sw + x1) * 4;
      final c = (y1 * sw + x0) * 4, d = (y1 * sw + x1) * 4;
      final o = (y * dw + x) * 4;
      for (var k = 0; k < 4; k++) {
        final top = s[a + k] + (s[b + k] - s[a + k]) * tx;
        final bottom = s[c + k] + (s[d + k] - s[c + k]) * tx;
        out[o + k] = (top + (bottom - top) * ty + 0.5).floor();
      }
    }
  }
  return out;
}

/// Agrupamento determinístico: histograma de 4 bits por canal e k-means em OKLab.
List<PaletteEntry> extractPalette(RgbaImage image, int colors) {
  final count = Int32List(4096);
  final sr = Float64List(4096), sg = Float64List(4096), sb = Float64List(4096);
  final d = image.data;
  for (var i = 0; i < d.length; i += 4) {
    final r = d[i], g = d[i + 1], b = d[i + 2];
    final k = (r >> 4) << 8 | (g >> 4) << 4 | (b >> 4);
    count[k]++;
    sr[k] += r;
    sg[k] += g;
    sb[k] += b;
  }
  final bins = <(OkLab, double)>[];
  var total = 0.0;
  for (var k = 0; k < 4096; k++) {
    final n = count[k];
    if (n == 0) continue;
    bins.add((
      OkLab.fromRgb(
        (sr[k] / n).round(),
        (sg[k] / n).round(),
        (sb[k] / n).round(),
      ),
      n.toDouble(),
    ));
    total += n;
  }
  if (bins.isEmpty) return const [];

  // Início: a cor mais comum e, depois, as mais distantes e relevantes.
  final centers = <OkLab>[];
  var first = 0;
  for (var i = 1; i < bins.length; i++) {
    if (bins[i].$2 > bins[first].$2) first = i;
  }
  centers.add(bins[first].$1);
  while (centers.length < math.min(colors, bins.length)) {
    var best = -1.0, at = -1;
    for (var i = 0; i < bins.length; i++) {
      var near = double.infinity;
      for (final c in centers) {
        near = math.min(near, c.distance(bins[i].$1));
      }
      final score = near * math.sqrt(bins[i].$2 / total);
      if (near > 0.02 && score > best) {
        best = score;
        at = i;
      }
    }
    if (at < 0) break;
    centers.add(bins[at].$1);
  }

  final weights = List.filled(centers.length, 0.0);
  for (var pass = 0; pass < 12; pass++) {
    final sum = List.generate(centers.length, (_) => [0.0, 0.0, 0.0]);
    weights.fillRange(0, weights.length, 0);
    for (final (lab, n) in bins) {
      var best = 0;
      var near = double.infinity;
      for (var c = 0; c < centers.length; c++) {
        final dist = centers[c].distance(lab);
        if (dist < near) {
          near = dist;
          best = c;
        }
      }
      weights[best] += n;
      sum[best][0] += lab.l * n;
      sum[best][1] += lab.a * n;
      sum[best][2] += lab.b * n;
    }
    for (var c = 0; c < centers.length; c++) {
      if (weights[c] > 0) {
        centers[c] = OkLab(
          sum[c][0] / weights[c],
          sum[c][1] / weights[c],
          sum[c][2] / weights[c],
        );
      }
    }
  }
  final out = [
    for (var c = 0; c < centers.length; c++)
      if (weights[c] > 0) PaletteEntry(centers[c].toArgb(), weights[c] / total),
  ];
  out.sort((a, b) {
    final w = b.weight.compareTo(a.weight);
    return w != 0 ? w : a.color.compareTo(b.color);
  });
  return out;
}

Uint8List computeEdgeMask(RgbaImage image, int threshold) {
  final w = image.width, h = image.height, d = image.data;
  final out = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4;
      var m = 0;
      for (var k = 0; k < 3; k++) {
        if (x + 1 < w) m = math.max(m, (d[i + k] - d[i + 4 + k]).abs());
        if (y + 1 < h) m = math.max(m, (d[i + k] - d[i + w * 4 + k]).abs());
      }
      if (m >= threshold) out[y * w + x] = 1;
    }
  }
  return out;
}

List<PixelBox> connectedComponents(
  Uint8List mask,
  int w,
  int h, {
  int minCount = 1,
  Float32List? values,
}) {
  final seen = Uint8List(w * h);
  final stack = <int>[];
  final out = <PixelBox>[];
  for (var start = 0; start < mask.length; start++) {
    if (mask[start] == 0 || seen[start] != 0) continue;
    var l = w, t = h, r = 0, b = 0, n = 0;
    var sum = 0.0;
    seen[start] = 1;
    stack.add(start);
    while (stack.isNotEmpty) {
      final p = stack.removeLast();
      final x = p % w, y = p ~/ w;
      n++;
      if (values != null) sum += values[p];
      l = math.min(l, x);
      r = math.max(r, x);
      t = math.min(t, y);
      b = math.max(b, y);
      for (var dy = -1; dy <= 1; dy++) {
        final ny = y + dy;
        if (ny < 0 || ny >= h) continue;
        for (var dx = -1; dx <= 1; dx++) {
          final nx = x + dx;
          if (nx < 0 || nx >= w) continue;
          final q = ny * w + nx;
          if (mask[q] != 0 && seen[q] == 0) {
            seen[q] = 1;
            stack.add(q);
          }
        }
      }
    }
    if (n >= minCount) {
      out.add(
        PixelBox(l, t, r - l + 1, b - t + 1, n, values == null ? 1 : sum / n),
      );
    }
  }
  return out;
}

/// Regiões acima do limiar, expandidas como no DBPostProcess (unclip 1,5).
List<PixelBox> detectTextBoxes(
  Float32List prob,
  int w,
  int h,
  double threshold,
  double boxThreshold,
) {
  final mask = Uint8List(w * h);
  for (var i = 0; i < mask.length; i++) {
    if (prob[i] > threshold) mask[i] = 1;
  }
  final out = <PixelBox>[];
  for (final c in connectedComponents(mask, w, h, minCount: 6, values: prob)) {
    if (c.score < boxThreshold || c.w < 3 || c.h < 3) continue;
    final grow = (c.w * c.h * 1.5 / (2 * (c.w + c.h))).round();
    final x = math.max(0, c.x - grow), y = math.max(0, c.y - grow);
    out.add(
      PixelBox(
        x,
        y,
        math.min(w, c.x + c.w + grow) - x,
        math.min(h, c.y + c.h + grow) - y,
        c.count,
        c.score,
      ),
    );
  }
  return out;
}

RgbaImage cropRgba(RgbaImage s, int x, int y, int w, int h) {
  if (x == 0 && y == 0 && w == s.width && h == s.height) return s;
  final out = Uint8List(w * h * 4);
  for (var r = 0; r < h; r++) {
    final from = ((y + r) * s.width + x) * 4;
    out.setRange(r * w * 4, (r + 1) * w * 4, s.data, from);
  }
  return RgbaImage(w, h, out);
}

Float32List buildTensor(RgbaImage image, TensorSpec t) {
  final crop = cropRgba(image, t.x, t.y, t.w, t.h);
  final r = resizeRgba(crop, t.outWidth, t.outHeight);
  final n = t.outWidth * t.outHeight;
  final out = Float32List(n * 3);
  for (var i = 0; i < n; i++) {
    for (var c = 0; c < 3; c++) {
      out[c * n + i] = (r.data[i * 4 + 2 - c] / 255 - t.mean[c]) / t.std[c];
    }
  }
  return out;
}

/// Compõe sobre um fundo opaco e devolve RGB de 3 canais.
Uint8List flattenToRgb(RgbaImage image, Argb background) {
  final d = image.data, n = image.width * image.height;
  final out = Uint8List(n * 3);
  final br = redOf(background), bg = greenOf(background), bb = blueOf(background);
  for (var i = 0, o = 0; i < n * 4; i += 4, o += 3) {
    final a = d[i + 3];
    if (a == 255) {
      out[o] = d[i];
      out[o + 1] = d[i + 1];
      out[o + 2] = d[i + 2];
    } else {
      out[o] = (d[i] * a + br * (255 - a) + 127) ~/ 255;
      out[o + 1] = (d[i + 1] * a + bg * (255 - a) + 127) ~/ 255;
      out[o + 2] = (d[i + 2] * a + bb * (255 - a) + 127) ~/ 255;
    }
  }
  return out;
}

/// Aplica a cada linha o filtro PNG de menor custo estimado.
void filterPngRows(
  Uint8List rgb,
  int w,
  int firstRow,
  int lastRow,
  Uint8List out,
) {
  final stride = w * 3;
  final trial = List.generate(4, (_) => Uint8List(stride));
  for (var y = firstRow; y < lastRow; y++) {
    final row = y * stride, up = row - stride;
    final cost = [0, 0, 0, 0];
    for (var i = 0; i < stride; i++) {
      final v = rgb[row + i];
      final a = i >= 3 ? rgb[row + i - 3] : 0;
      final b = y > 0 ? rgb[up + i] : 0;
      final c = i >= 3 && y > 0 ? rgb[up + i - 3] : 0;
      final p = a + b - c;
      final pa = (p - a).abs(), pb = (p - b).abs(), pc = (p - c).abs();
      final paeth = pa <= pb && pa <= pc ? a : (pb <= pc ? b : c);
      final r0 = v, r1 = (v - a) & 255, r2 = (v - b) & 255;
      final r3 = (v - paeth) & 255;
      trial[0][i] = r0;
      trial[1][i] = r1;
      trial[2][i] = r2;
      trial[3][i] = r3;
      cost[0] += r0 < 128 ? r0 : 256 - r0;
      cost[1] += r1 < 128 ? r1 : 256 - r1;
      cost[2] += r2 < 128 ? r2 : 256 - r2;
      cost[3] += r3 < 128 ? r3 : 256 - r3;
    }
    var best = 0;
    for (var k = 1; k < 4; k++) {
      if (cost[k] < cost[best]) best = k;
    }
    final o = y * (stride + 1);
    out[o] = best == 3 ? 4 : best;
    out.setRange(o + 1, o + 1 + stride, trial[best]);
  }
}

final _crcTable = () {
  final t = Uint32List(256);
  for (var n = 0; n < 256; n++) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = c & 1 != 0 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    }
    t[n] = c;
  }
  return t;
}();

int _crc(Uint8List data) {
  var c = 0xffffffff;
  for (final b in data) {
    c = _crcTable[(c ^ b) & 0xff] ^ (c >>> 8);
  }
  return c ^ 0xffffffff;
}

/// Monta o arquivo PNG RGB (color type 2) a partir dos dados já comprimidos.
Uint8List assemblePng(int w, int h, Uint8List zlibData) {
  final out = BytesBuilder(copy: false)
    ..add(const [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
  void chunk(String type, Uint8List body) {
    final typed = Uint8List(4 + body.length)
      ..setAll(0, type.codeUnits)
      ..setAll(4, body);
    out
      ..add((ByteData(4)..setUint32(0, body.length)).buffer.asUint8List())
      ..add(typed)
      ..add((ByteData(4)..setUint32(0, _crc(typed))).buffer.asUint8List());
  }

  final ihdr = ByteData(13)
    ..setUint32(0, w)
    ..setUint32(4, h)
    ..setUint8(8, 8)
    ..setUint8(9, 2);
  chunk('IHDR', ihdr.buffer.asUint8List());
  chunk('sRGB', Uint8List(1));
  chunk('IDAT', zlibData);
  chunk('IEND', Uint8List(0));
  return out.takeBytes();
}
