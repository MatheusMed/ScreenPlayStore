import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:screen_play_store/features/imaging/domain/image_probe.dart';
import 'package:screen_play_store/features/specs/domain/store_validator.dart';

void main() {
  test('PNG com alfa é reconhecido', () {
    final a = probeImage(img.encodePng(img.Image(width: 10, height: 6, numChannels: 4)))!;
    expect((a.width, a.height, a.hasAlpha), (10, 6, true));
  });
  test('JPEG girado por EXIF troca largura e altura', () {
    final im = img.Image(width: 20, height: 10)..exif.imageIfd.orientation = 6;
    final p = probeImage(img.encodeJpg(im))!;
    expect((p.width, p.height), (10, 20));
  });
  test('WebP nos três formatos', () {
    Uint8List riff(String tag, void Function(ByteData) fill) {
      final b = Uint8List(40)
        ..setAll(0, 'RIFF'.codeUnits)
        ..setAll(8, 'WEBP'.codeUnits)
        ..setAll(12, tag.codeUnits);
      fill(ByteData.sublistView(b));
      return b;
    }

    final lossy = probeImage(riff('VP8 ', (d) => d
      ..setUint16(26, 300, Endian.little)
      ..setUint16(28, 200, Endian.little)))!;
    expect((lossy.width, lossy.height, lossy.kind), (300, 200, ImageFileKind.other));
    final ext = probeImage(riff('VP8X', (d) => d
      ..setUint8(20, 0x10)
      ..setUint16(24, 639, Endian.little)
      ..setUint16(27, 479, Endian.little)))!;
    expect((ext.width, ext.height, ext.hasAlpha), (640, 480, true));
    final lossless = probeImage(riff('VP8L', (d) =>
        d.setUint32(21, 99 | (49 << 14), Endian.little)))!;
    expect((lossless.width, lossless.height), (100, 50));
  });
  test('conteúdo inválido devolve nulo', () {
    expect(probeImage(Uint8List(0)), isNull);
    expect(probeImage(Uint8List.fromList(List.filled(100, 7))), isNull);
    expect(probeImage(Uint8List.fromList([0xff, 0xd8, 0xff, 0xc0, 0, 9])), isNull);
    expect(probeImage(Uint8List.fromList([0xff, 0xd8, ...List.filled(20, 0)])), isNull);
  });
}
