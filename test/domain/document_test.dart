import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:screen_play_store/core/color_math.dart';
import 'package:screen_play_store/core/geometry.dart';
import 'package:screen_play_store/core/lru_cache.dart';
import 'package:screen_play_store/features/document/domain/document_migration.dart';
import 'package:screen_play_store/features/document/domain/edit_history.dart';
import 'package:screen_play_store/features/document/domain/screenshot_geometry.dart';
import 'package:screen_play_store/features/document/domain/shot_document.dart';
import 'package:screen_play_store/features/render/text_layout.dart';

import '../helpers/fixtures.dart';

const _backgrounds = [
  ShotBackground.solid(color: 0xff112233),
  ShotBackground.gradient(colors: [0xff000000, 0xffffffff], angle: 45, slice: 1, slices: 3),
  ShotBackground.pattern(kind: PatternKind.waves, color: 0xffffffff, foreground: 0x33000000),
  ShotBackground.image(assetId: 'bg', blur: 0.4, dim: 0.2),
];

final _allLayers = <ShotLayer>[
  shotLayer().copyWith(
    shadow: const ShadowSpec(),
    statusBar: const CleanStatusBar(height: 0.03, background: 0xffffffff, foreground: 0xff000000),
    crop: const NRect(0.1, 0.1, 0.8, 0.8),
  ),
  const TextLayer(id: 't', text: 'Olá, São João', rect: NRect(0, 0, 1, 0.2), emphasis: 'São', suggestions: ['a', 'b']),
  const HighlightLayer(id: 'h', targetId: 'shot', region: NRect(0.1, 0.2, 0.3, 0.1)),
  const ShapeLayer(id: 's', kind: ShapeKind.arrow, rect: NRect(0.1, 0.1, 0.2, 0.05)),
  const BlurLayer(id: 'b', targetId: 'shot', region: NRect(0, 0, 0.5, 0.1)),
];

void main() {
  setUpAll(loadAppFonts);

  test('ida e volta em JSON com todos os fundos e camadas', () {
    for (final bg in _backgrounds) {
      final d = sampleDoc(background: bg, layers: _allLayers);
      final text = jsonEncode(d.toJson());
      expect(documentFromStoredJson(jsonDecode(text) as Map<String, dynamic>), d);
    }
  });

  test('migra a versão 1 e recusa versões futuras', () {
    final json = sampleDoc().toJson()
      ..remove('background')
      ..['version'] = 1
      ..['backgroundColor'] = 0xff00ff00;
    final d = documentFromStoredJson(jsonDecode(jsonEncode(json)) as Map<String, dynamic>);
    expect(d.version, currentDocumentVersion);
    expect(d.background, const ShotBackground.solid(color: 0xff00ff00));
    expect(
      () => documentFromStoredJson({...json, 'version': 99}),
      throwsA(isA<UnsupportedDocumentVersion>().having((e) => '$e', 'texto', contains('99'))),
    );
  });

  test('coordenadas normalizadas mantêm a proporção em qualquer tamanho', () {
    final s = shotLayer().copyWith(cx: 0.4, cy: 0.6, width: 0.5, crop: const NRect(0, 0.2, 1, 0.5));
    final a = ScreenshotGeometry(s, 1080, 1920), b = ScreenshotGeometry(s, 270, 480);
    expect(a.outer.w / 1080, closeTo(b.outer.w / 270, 1e-9));
    expect(a.screen.y / 1920, closeTo(b.screen.y / 480, 1e-9));
    // Proporção do recorte preservada: nunca estica.
    expect(a.screen.w / a.screen.h, closeTo(1080 / 960, 1e-9));
    const m = FlutterTextMeasurer();
    const t = TextLayer(id: 't', text: 'Planeje a semana toda', rect: NRect(0.1, 0.1, 0.6, 0.2));
    final big = m.measure(t, 1080, 1920), small = m.measure(t, 540, 960);
    expect(big.lineRects.length, small.lineRects.length);
    expect(big.bounds.w / 1080, closeTo(small.bounds.w / 540, 0.01));
  });

  test('geometria: região vai e volta e rotação envolve a caixa', () {
    final g = ScreenshotGeometry(shotLayer().copyWith(rotation: 10), 1080, 1920);
    const r = NRect(0.2, 0.3, 0.4, 0.1);
    final back = g.screenToSource(g.sourceToScreen(r));
    expect(back.x, closeTo(r.x, 1e-9));
    expect(back.h, closeTo(r.h, 1e-9));
    expect(g.outerBounds.contains(NRect.centered(g.outer.cx, g.outer.cy, 1, 1)), isTrue);
    expect(g.outerBounds.w, greaterThan(g.outer.w));
    final (x, y) = g.unrotate(g.outer.cx, g.outer.cy + 100);
    expect(math.sqrt(math.pow(x - g.outer.cx, 2) + math.pow(y - g.outer.cy, 2)), closeTo(100, 1e-6));
    final z = zoomCalloutRect(g, const NRect(0, 0, 1, 0.2), 1, 1080, 1920);
    expect(const NRect(0, 0, 1080, 1920).contains(z), isTrue);
  });

  test('operações de camada', () {
    final d = sampleDoc(layers: _allLayers);
    expect(d.assetIds, {'a'});
    expect(sampleDoc(background: _backgrounds.last).assetIds, {'a', 'bg'});
    // Remover o print leva junto o destaque e o desfoque dele.
    expect(d.removeLayer('shot').layers.map((l) => l.id), ['t', 's']);
    expect(d.moveLayer('shot', 1).layers.first.id, 't');
    expect(d.moveLayer('shot', -1), d);
    expect(d.moveLayer('nada', 1), d);
    expect(d.addLayer(_allLayers.last).layers.length, 6);
    expect(d.screenshot('t'), isNull);
    expect(d.layer('zzz'), isNull);
  });

  group('desfazer e refazer', () {
    test('sequência', () {
      final h = EditHistory(0);
      for (var i = 1; i <= 60; i++) {
        h.push(i);
      }
      expect(h.undoCount, 60);
      for (var i = 59; i >= 0; i--) {
        expect(h.undo(), i);
      }
      expect(h.canUndo, isFalse);
      expect(h.undo(), 0);
      expect(h.redo(), 1);
    });
    test('limite e descarte do refazer', () {
      final h = EditHistory(0, limit: 50);
      for (var i = 1; i <= 80; i++) {
        h.push(i);
      }
      expect(h.undoCount, 50);
      h.undo();
      expect(h.canRedo, isTrue);
      h.push(200);
      expect(h.canRedo, isFalse);
      expect(h.redo(), 200);
      expect(h.undo(), 79);
      h.push(79);
      expect(h.canRedo, isTrue, reason: 'estado igual não é uma nova edição');
    });
  });

  test('cores: OKLab, contraste e composição', () {
    for (final c in [0xffff0000, 0xff00ff00, 0xff123456, 0xffffffff]) {
      final back = OkLab.fromArgb(c).toArgb();
      expect((redOf(back) - redOf(c)).abs(), lessThan(3));
      expect((blueOf(back) - blueOf(c)).abs(), lessThan(3));
    }
    expect(contrastRatio(0xff000000, 0xffffffff), closeTo(21, 0.01));
    expect(compositeOver(0x80000000, 0xffffffff), 0xff7f7f7f);
    for (final bg in [0xff808080, 0xff0040ff, 0xffffee00]) {
      expect(contrastRatio(ensureContrast(0xff888888, [bg], 4.5), bg), greaterThanOrEqualTo(4.5));
    }
    expect(OkLab.lch(0.7, 0.5, 1).toArgb() >>> 24, 255);
    expect(alphaOf(withAlpha(0xff000000, 0.5)), 128);
  });

  test('retângulos', () {
    const r = NRect(0.8, -0.2, 0.4, 0.5);
    expect(r.clampUnit(), const NRect(0.6, 0, 0.4, 0.5));
    expect(r.intersect(const NRect(2, 2, 1, 1)), isNull);
    expect(r.overlaps(NRect.full), isTrue);
    expect(NRect.full.containsPoint(0.5, 1), isTrue);
    expect(NRect.full.inflate(1, 1).area, 9);
    expect(r.shift(1, 1).x, 1.8);
  });

  test('cache LRU descarta o mais antigo e libera cada valor uma vez', () {
    final gone = <int>[];
    final c = LruCache<String, int>(maxCost: 10, costOf: (v) => v, onEvict: gone.add)
      ..put('a', 4)
      ..put('b', 5);
    expect(c.get('a'), 4);
    c.put('c', 3);
    expect(gone, [5]);
    expect(c.keys, ['a', 'c']);
    c.put('d', 50);
    expect(c.length, 1);
    c.removeWhere((k) => k == 'x');
    c.clear();
    expect(gone, [5, 4, 3, 50]);
    expect(c.cost, 0);
    expect(c.get('a'), isNull);
  });
}
