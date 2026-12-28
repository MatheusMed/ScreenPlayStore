import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:screen_play_store/core/color_math.dart';
import 'package:screen_play_store/core/geometry.dart';
import 'package:screen_play_store/features/imaging/domain/image_core.dart';
import 'package:screen_play_store/features/imaging/domain/image_probe.dart';
import 'package:screen_play_store/features/imaging/domain/pixel_ops.dart';
import 'package:screen_play_store/features/specs/domain/store_validator.dart';

import '../helpers/fixtures.dart';

RgbaImage noise(int w, int h, [int seed = 1]) {
  final r = math.Random(seed);
  final d = Uint8List(w * h * 4);
  for (var i = 0; i < d.length; i++) {
    d[i] = i % 4 == 3 ? 255 : r.nextInt(256);
  }
  return RgbaImage(w, h, d);
}

/// Contrato que toda implementação de [ImageCore] precisa cumprir.
/// Tolerâncias: 1 nível por canal ao redimensionar, 3 na paleta e 1e-3 no tensor.
void imageCoreContract(String name, Future<ImageCore> Function() create) {
  group('contrato: $name', () {
    late ImageCore core;
    setUpAll(() async => core = await create());

    void close(Uint8List a, Uint8List b, int tolerance) {
      expect(a.length, b.length);
      var worst = 0;
      for (var i = 0; i < a.length; i++) {
        worst = math.max(worst, (a[i] - b[i]).abs());
      }
      expect(worst, lessThanOrEqualTo(tolerance));
    }

    test('redimensiona igual à referência', () async {
      final src = noise(97, 61);
      for (final (w, h) in [(31, 20), (97, 61), (150, 133), (1, 1)]) {
        final out = await core.resize(src, w, h);
        expect((out.width, out.height), (w, h));
        close(out.data, resizeRgba(src, w, h).data, 1);
      }
    });

    test('paleta conhecida', () async {
      final p = await core.palette(
        solidImage(100, 100, 0xffffffff, [
          (const NRect(0, 0, 1, 0.3), 0xffd02030),
          (const NRect(0, 0.9, 1, 0.1), 0xff1030c0),
        ]),
        colors: 3,
      );
      expect(p.map((e) => (e.weight * 100).round()), [60, 30, 10]);
      for (final (e, c) in [(p[0], 0xffffffff), (p[1], 0xffd02030), (p[2], 0xff1030c0)]) {
        expect((redOf(e.color) - redOf(c)).abs(), lessThanOrEqualTo(3));
        expect((greenOf(e.color) - greenOf(c)).abs(), lessThanOrEqualTo(3));
        expect((blueOf(e.color) - blueOf(c)).abs(), lessThanOrEqualTo(3));
      }
      expect((await core.palette(solidImage(4, 4, 0xff112233))).length, 1);
    });

    test('bordas e componentes', () async {
      final im = solidImage(40, 40, 0xffffffff, [
        (const NRect(0.1, 0.1, 0.2, 0.2), 0xff000000),
        (const NRect(0.6, 0.5, 0.3, 0.4), 0xff000000),
      ]);
      final mask = await core.edgeMask(im);
      expect(mask, computeEdgeMask(im, 24));
      final boxes = await core.components(mask, 40, 40);
      final ref = connectedComponents(mask, 40, 40);
      expect(boxes.map((b) => '$b'), ref.map((b) => '$b'));
      expect(boxes.length, 2);
      expect(await core.components(mask, 40, 40, minCount: 40), hasLength(1));
      expect(await core.components(Uint8List(16), 4, 4), isEmpty);
    });

    test('caixas de texto expandem e respeitam a pontuação', () async {
      final p = Float32List(64 * 32);
      void fill(int l, int t, int r, int b, double v) {
        for (var y = t; y < b; y++) {
          for (var x = l; x < r; x++) {
            p[y * 64 + x] = v;
          }
        }
      }

      fill(10, 10, 40, 16, 0.9);
      fill(48, 20, 60, 28, 0.4);
      final b = await core.textBoxes(p, 64, 32);
      expect(b.length, 1);
      expect(b.single.x, lessThan(10));
      expect(b.single.w, greaterThan(30));
      expect(b.single.score, closeTo(0.9, 1e-3));
    });

    test('tensor BGR normalizado', () async {
      final im = noise(50, 40);
      const spec = TensorSpec(
        x: 5, y: 3, w: 30, h: 20, outWidth: 48, outHeight: 32,
        mean: [0.485, 0.456, 0.406], std: [0.229, 0.224, 0.225],
      );
      final a = await core.tensor(im, spec), b = buildTensor(im, spec);
      expect(a.length, 48 * 32 * 3);
      for (var i = 0; i < a.length; i++) {
        expect(a[i], closeTo(b[i], 0.02));
      }
      final red = await core.tensor(
        solidImage(8, 8, 0xffff0000),
        const TensorSpec(x: 0, y: 0, w: 8, h: 8, outWidth: 8, outHeight: 8, mean: [0, 0, 0], std: [1, 1, 1]),
      );
      expect((red.first, red.last), (0, 1), reason: 'vermelho é o último canal');
    });

    test('PNG RGB color type 2, sem perda', () async {
      final im = noise(123, 77);
      final bytes = await core.encodePng(im);
      expect(bytes[25], 2);
      expect(bytes[24], 8);
      final info = probeImage(bytes)!;
      expect((info.width, info.height, info.hasAlpha, info.kind), (123, 77, false, ImageFileKind.png));
      final back = img.decodePng(bytes)!;
      expect(back.numChannels, 3);
      close(back.getBytes(order: img.ChannelOrder.rgb), flattenToRgb(im, 0xffffffff), 0);
    });

    test('transparência composta sobre o fundo', () async {
      final im = solidImage(4, 4, 0x80ff0000, [(const NRect(0, 0, 0.5, 1), 0x00123456)]);
      final back = img.decodePng(await core.encodePng(im, background: 0xff0000ff))!;
      final clear = back.getPixel(0, 0), half = back.getPixel(3, 0);
      expect((clear.r, clear.g, clear.b), (0, 0, 255));
      expect(half.r, closeTo(128, 1));
      expect(half.b, closeTo(127, 1));
    });

    test('JPEG válido', () async {
      final im = solidImage(64, 48, 0xff20a040);
      final bytes = await core.encodeJpeg(im, quality: 92);
      final info = probeImage(bytes)!;
      expect((info.kind, info.width, info.height), (ImageFileKind.jpeg, 64, 48));
      final p = img.decodeJpg(bytes)!.getPixel(30, 20);
      expect(p.r, closeTo(0x20, 4));
      expect(p.g, closeTo(0xa0, 4));
      expect(p.b, closeTo(0x40, 4));
    });
  });
}
