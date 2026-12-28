import 'package:flutter_test/flutter_test.dart';
import 'package:screen_play_store/core/color_math.dart';
import 'package:screen_play_store/core/geometry.dart';
import 'package:screen_play_store/features/document/domain/screenshot_geometry.dart';
import 'package:screen_play_store/features/document/domain/shot_document.dart';
import 'package:screen_play_store/features/render/shot_assets.dart';
import 'package:screen_play_store/features/render/shot_renderer.dart';

import '../helpers/fixtures.dart';

void near(int actual, int expected, [int tolerance = 6]) {
  for (final f in [redOf, greenOf, blueOf]) {
    expect(
      (f(actual) - f(expected)).abs(),
      lessThanOrEqualTo(tolerance),
      reason: '${actual.toRadixString(16)} x ${expected.toRadixString(16)}',
    );
  }
}

void main() {
  late MapShotAssets assets;
  setUpAll(() async {
    await loadAppFonts();
    assets = MapShotAssets({
      'a': await toUiImage(solidImage(270, 480, 0xffffffff, [
        (const NRect(0, 0.5, 1, 0.5), 0xff00aa00),
        (const NRect(0.4, 0.1, 0.2, 0.05), 0xffff0000),
      ])),
    });
  });
  tearDownAll(() => assets.dispose());

  final bare = shotLayer().copyWith(frame: FrameKind.none, cornerRadius: 0, width: 0.5);

  test('pixels conferidos em pontos conhecidos', () async {
    final p = await renderPixels(sampleDoc(layers: [bare]), assets);
    expect((p.width, p.height), (1080, 1920));
    near(p.pixel(10, 10), 0xff203040);
    near(p.pixel(540, 800), 0xffffffff);
    near(p.pixel(540, 1200), 0xff00aa00);
    var opaquePixels = true;
    for (var i = 3; i < p.data.length; i += 4) {
      opaquePixels &= p.data[i] == 255;
    }
    expect(opaquePixels, isTrue);
  });

  test('moldura, rotação, ocultar e imagem ausente', () async {
    final framed = bare.copyWith(frame: FrameKind.phone, frameColor: 0xffaa00aa);
    final g = ScreenshotGeometry(framed, 1080, 1920);
    var p = await renderPixels(sampleDoc(layers: [framed]), assets);
    near(p.pixel((g.outer.x + g.outer.w * 0.016).round(), 960), 0xffaa00aa);
    p = await renderPixels(sampleDoc(layers: [bare.copyWith(rotation: 90)]), assets);
    near(p.pixel(540 - 200, 960), 0xff00aa00);
    near(p.pixel(540 + 200, 960), 0xffffffff);
    p = await renderPixels(sampleDoc(layers: [bare.copyWith(visible: false)]), assets);
    near(p.pixel(540, 960), 0xff203040);
    p = await renderPixels(sampleDoc(layers: [bare.copyWith(assetId: 'x')]), assets);
    near(p.pixel(540, 960), 0xffc9c9cf);
  });

  test('escurecimento preserva só a região', () async {
    final p = await renderPixels(
      sampleDoc(layers: [
        bare,
        const HighlightLayer(id: 'h', targetId: 'shot', effect: HighlightEffect.dim,
            intensity: 1, region: NRect(0.2, 0.2, 0.6, 0.2)),
      ]),
      assets,
    );
    near(p.pixel(540, 768), 0xffffffff);
    expect(redOf(p.pixel(300, 940)), lessThan(100));
  });

  test('desfoque some com o conteúdo, inclusive dentro do zoom', () async {
    const red = NRect(0.4, 0.1, 0.2, 0.05);
    int reds(dynamic p) {
      var n = 0;
      final d = p.data as List<int>;
      for (var i = 0; i < d.length; i += 4) {
        if (d[i] > 240 && d[i + 1] < 40 && d[i + 2] < 40) n++;
      }
      return n;
    }

    const zoom = HighlightLayer(id: 'z', targetId: 'shot', effect: HighlightEffect.zoom,
        region: NRect(0.2, 0.05, 0.6, 0.2));
    expect(reds(await renderPixels(sampleDoc(layers: [bare, zoom]), assets)), greaterThan(500));
    final hidden = sampleDoc(layers: [
      bare, zoom,
      BlurLayer(id: 'b', targetId: 'shot', region: red.inflate(0.05, 0.02)),
    ]);
    expect(reds(await renderPixels(hidden, assets)), 0);
  });

  test('barra de status limpa cobre a original', () async {
    final p = await renderPixels(
      sampleDoc(layers: [
        bare.copyWith(statusBar: const CleanStatusBar(height: 0.05, background: 0xff0000ff, foreground: 0xffffffff)),
      ]),
      assets,
    );
    final g = ScreenshotGeometry(bare, 1080, 1920);
    near(p.pixel(540, (g.screen.y + g.screen.h * 0.02).round()), 0xff0000ff);
  });

  test('panorama contínuo: a borda de uma imagem encontra a da seguinte', () async {
    for (final make in <ShotBackground Function(int)>[
      (i) => ShotBackground.gradient(colors: const [0xffff0000, 0xff0000ff], angle: 0, slice: i, slices: 2),
      (i) => ShotBackground.pattern(kind: PatternKind.waves, color: 0xffffffff, foreground: 0x55000000, slice: i, slices: 2),
    ]) {
      final a = await renderPixels(sampleDoc(background: make(0), layers: []), assets);
      final b = await renderPixels(sampleDoc(background: make(1), layers: []), assets);
      for (var y = 0; y < 1920; y += 137) {
        near(a.pixel(1079, y), b.pixel(0, y), 12);
      }
    }
  });

  test('todos os elementos desenham sem erro', () async {
    for (final kind in PatternKind.values) {
      await renderPixels(
        sampleDoc(
          background: ShotBackground.pattern(kind: kind, color: 0xffffffff, foreground: 0x33000000),
          layers: [
            for (final f in FrameKind.values) bare.copyWith(id: f.name, frame: f, shadow: const ShadowSpec()),
            for (final e in HighlightEffect.values)
              HighlightLayer(id: 'h${e.name}', targetId: 'phone', effect: e, region: const NRect(0.1, 0.1, 0.5, 0.2)),
            for (final s in ShapeKind.values)
              ShapeLayer(id: 's${s.name}', kind: s, rect: const NRect(0.1, 0.1, 0.3, 0.05), label: 'Selo', rotation: 5),
            const TextLayer(id: 't', text: 'Olá mundo', emphasis: 'mundo', rotation: 5,
                shadow: ShadowSpec(), rect: NRect(0.1, 0.1, 0.8, 0.1)),
          ],
        ),
        assets,
      );
    }
    final p = await renderPixels(
      sampleDoc(background: const ShotBackground.image(assetId: 'a', blur: 0.5, dim: 1), layers: []),
      assets,
    );
    near(p.pixel(500, 500), 0xff000000);
  });
}
