import 'dart:typed_data';

import '../../specs/domain/store_validator.dart';

/// Lê dimensões, tipo e presença de alfa direto do cabeçalho do arquivo.
/// Devolve `null` quando o conteúdo não é PNG, JPEG nem WebP reconhecível.
ImageFileInfo? probeImage(Uint8List b) {
  try {
    return _png(b) ?? _jpeg(b) ?? _webp(b);
  } on RangeError {
    return null;
  }
}

ImageFileInfo? _png(Uint8List b) {
  const sig = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
  if (b.length < 33) return null;
  for (var i = 0; i < 8; i++) {
    if (b[i] != sig[i]) return null;
  }
  final d = ByteData.sublistView(b);
  final colorType = b[25];
  var alpha = colorType == 4 || colorType == 6;
  // Um bloco tRNS também torna a imagem transparente.
  for (var p = 8; p + 12 <= b.length;) {
    final len = d.getUint32(p);
    final type = String.fromCharCodes(b, p + 4, p + 8);
    if (type == 'tRNS') alpha = true;
    if (type == 'IDAT' || type == 'IEND') break;
    p += len + 12;
  }
  return ImageFileInfo(
    kind: ImageFileKind.png,
    width: d.getUint32(16),
    height: d.getUint32(20),
    bytes: b.length,
    hasAlpha: alpha,
  );
}

ImageFileInfo? _jpeg(Uint8List b) {
  if (b.length < 4 || b[0] != 0xff || b[1] != 0xd8) return null;
  final d = ByteData.sublistView(b);
  var p = 2;
  var swap = false;
  while (p + 9 < b.length) {
    if (b[p] != 0xff) return null;
    final m = b[p + 1];
    if (m == 0xff) {
      p++;
      continue;
    }
    final len = d.getUint16(p + 2);
    if (m == 0xe1) swap = _exifOrientation(b, p + 4, len - 2) >= 5;
    final sof = m >= 0xc0 && m <= 0xcf && m != 0xc4 && m != 0xc8 && m != 0xcc;
    if (sof) {
      final h = d.getUint16(p + 5), w = d.getUint16(p + 7);
      return ImageFileInfo(
        kind: ImageFileKind.jpeg,
        width: swap ? h : w,
        height: swap ? w : h,
        bytes: b.length,
        hasAlpha: false,
      );
    }
    p += len + 2;
  }
  return null;
}

/// Orientação EXIF (1 a 8). De 5 a 8 a largura e a altura ficam trocadas.
int _exifOrientation(Uint8List b, int start, int len) {
  if (len < 14 || String.fromCharCodes(b, start, start + 4) != 'Exif') return 1;
  final t = start + 6;
  final d = ByteData.sublistView(b);
  final e = b[t] == 0x49 ? Endian.little : Endian.big;
  final ifd = t + d.getUint32(t + 4, e);
  final n = d.getUint16(ifd, e);
  for (var i = 0; i < n; i++) {
    final entry = ifd + 2 + i * 12;
    if (d.getUint16(entry, e) == 0x0112) return d.getUint16(entry + 8, e);
  }
  return 1;
}

ImageFileInfo? _webp(Uint8List b) {
  if (b.length < 30 ||
      String.fromCharCodes(b, 0, 4) != 'RIFF' ||
      String.fromCharCodes(b, 8, 12) != 'WEBP') {
    return null;
  }
  final d = ByteData.sublistView(b);
  final (int w, int h, bool a) = switch (String.fromCharCodes(b, 12, 16)) {
    'VP8 ' => (
      d.getUint16(26, Endian.little) & 0x3fff,
      d.getUint16(28, Endian.little) & 0x3fff,
      false,
    ),
    'VP8L' => () {
      final v = d.getUint32(21, Endian.little);
      return ((v & 0x3fff) + 1, ((v >> 14) & 0x3fff) + 1, (v >> 28) & 1 == 1);
    }(),
    'VP8X' => (
      (b[24] | b[25] << 8 | b[26] << 16) + 1,
      (b[27] | b[28] << 8 | b[29] << 16) + 1,
      b[20] & 0x10 != 0,
    ),
    _ => (0, 0, false),
  };
  if (w == 0 || h == 0) return null;
  return ImageFileInfo(
    kind: ImageFileKind.other,
    width: w,
    height: h,
    bytes: b.length,
    hasAlpha: a,
  );
}

/// Verdadeiro quando o arquivo termina antes do que o próprio formato declara.
bool isTruncated(Uint8List b, ImageFileKind kind) {
  final d = ByteData.sublistView(b);
  switch (kind) {
    case ImageFileKind.png:
      for (var p = 8; p + 12 <= b.length;) {
        final len = d.getUint32(p);
        if (p + 12 + len > b.length) return true;
        if (String.fromCharCodes(b, p + 4, p + 8) == 'IEND') return false;
        p += len + 12;
      }
      return true;
    case ImageFileKind.jpeg:
      for (var i = b.length - 2; i > 2; i--) {
        if (b[i] == 0xff && b[i + 1] == 0xd9) return false;
      }
      return true;
    case ImageFileKind.other:
      return d.getUint32(4, Endian.little) + 8 > b.length;
  }
}
