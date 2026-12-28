import 'package:flutter_test/flutter_test.dart';
import 'package:screen_play_store/core/geometry.dart';
import 'package:screen_play_store/features/document/domain/shot_document.dart';
import 'package:screen_play_store/features/editor/application/editor_controller.dart';
import 'package:screen_play_store/features/editor/domain/layer_edit.dart';
import 'package:screen_play_store/features/render/text_layout.dart';
import 'package:screen_play_store/features/specs/domain/store_validator.dart';

import '../helpers/fixtures.dart';

const _m = FlutterTextMeasurer();

ShotDocument _doc({double rotation = 0}) => sampleDoc(
  layers: [
    shotLayer().copyWith(cx: 0.5, cy: 0.6, width: 0.5, rotation: rotation),
    const HighlightLayer(
      id: 'hl',
      targetId: 'shot',
      region: NRect(0.2, 0.4, 0.5, 0.2),
    ),
    const TextLayer(
      id: 'text',
      text: 'Organize seus gastos',
      rect: NRect(0.08, 0.04, 0.84, 0.15),
    ),
    const ShapeLayer(
      id: 'box',
      kind: ShapeKind.rectangle,
      rect: NRect(0.02, 0.9, 0.1, 0.05),
    ),
  ],
);

void main() {
  setUpAll(loadAppFonts);

  group('regras', () {
    test('alinhar encosta texto e print nas margens ou centraliza', () {
      final e = LayerEditor(_doc(), _m);
      for (final id in ['text', 'shot', 'box']) {
        for (final side in TextAlignment.values) {
          final l = e.placed(e.doc.layer(id)!, side);
          final b = LayerEditor(e.doc.replaceLayer(l), _m).frameOf(l)!.bounds;
          final (got, want) = switch (side) {
            TextAlignment.left => (b.x, 1080 * 0.06),
            TextAlignment.center => (b.cx, 540.0),
            TextAlignment.right => (b.right, 1080 * 0.94),
          };
          // Sombras e arredondamento de fonte não entram na conta.
          expect(got, closeTo(want, 45), reason: '$id $side');
          if (l is TextLayer) expect(l.align, side);
        }
      }
    });

    test('passos de tamanho vão e voltam e param no limite', () {
      final e = LayerEditor(_doc(), _m);
      final text = e.doc.layer('text')! as TextLayer;
      final less = e.stepped(text, -1) as TextLayer;
      expect(less.fontSize * 1080, closeTo((text.fontSize * 1080).round() - 4, 0.01));
      ShotLayer l = text;
      for (var i = 0; i < 200; i++) {
        l = e.stepped(l, -1);
      }
      expect((l as TextLayer).fontSize, 0.012);
      final shot = e.stepped(e.doc.layer('shot')!, 1) as ScreenshotLayer;
      expect(shot.width, closeTo(0.52, 1e-9));
    });

    test('toque escolhe a camada certa e respeita bloqueio e visibilidade', () {
      final e = LayerEditor(_doc(), _m);
      expect(e.hitTest(540, 1150), 'hl');
      expect(e.hitTest(540, 1550), 'shot');
      expect(e.hitTest(75, 1775), 'box');
      expect(e.hitTest(5, 5), isNull);
      final hidden = _doc();
      final d = hidden
          .replaceLayer(hidden.layer('hl')!.copyWith(visible: false))
          .replaceLayer(hidden.layer('box')!.copyWith(locked: true));
      expect(LayerEditor(d, _m).hitTest(540, 1150), 'shot');
      expect(LayerEditor(d, _m).hitTest(75, 1775), isNull);
    });

    test('mover desloca exatamente o pedido, em todos os tipos', () {
      for (final rotation in [0.0, 30.0]) {
        final d = _doc(rotation: rotation);
        final e = LayerEditor(d, _m);
        for (final l in d.layers) {
          final a = e.frameOf(l)!.bounds;
          final moved = e.moved(l, 40, -25);
          final b = LayerEditor(d.replaceLayer(moved), _m)
              .frameOf(moved)!
              .bounds;
          expect(b.cx - a.cx, closeTo(40, 1.5), reason: '${l.id} $rotation');
          expect(b.cy - a.cy, closeTo(-25, 1.5), reason: '${l.id} $rotation');
        }
      }
    });

    test('região de destaque nunca sai do print', () {
      final d = _doc();
      final e = LayerEditor(d, _m);
      final h = e.moved(d.layer('hl')!, 5000, 5000) as HighlightLayer;
      expect(h.region.right, lessThanOrEqualTo(1.0001));
      expect(h.region.bottom, lessThanOrEqualTo(1.0001));
      expect(h.region.w, closeTo(0.5, 1e-6));
    });

    test('redimensionar leva o canto ao ponto e preserva a proporção', () {
      final d = _doc();
      final e = LayerEditor(d, _m);
      final shot = d.layer('shot')! as ScreenshotLayer;
      final r = e.frameOf(shot)!.rect;
      final bigger = e.resized(
        shot,
        r.cx + r.w * 0.75,
        r.cy + r.h * 0.75,
      );
      final after = LayerEditor(
        d.replaceLayer(bigger),
        _m,
      ).frameOf(bigger)!.rect;
      expect(after.w / r.w, closeTo(1.5, 0.01));
      expect(after.w / after.h, closeTo(r.w / r.h, 0.01));

      final text = d.layer('text')! as TextLayer;
      final t = e.frameOf(text)!.rect;
      final big =
          e.resized(text, t.cx + t.w * 0.6, t.cy + t.h * 0.6) as TextLayer;
      expect(big.fontSize / text.fontSize, closeTo(1.2, 0.01));

      final box = d.layer('box')! as ShapeLayer;
      final s = e.resized(box, 300, 1900) as ShapeLayer;
      expect(s.rect.cx, closeTo(box.rect.cx, 1e-6));
      expect(s.rect.right * 1080, closeTo(300, 0.5));

      final hl = d.layer('hl')! as HighlightLayer;
      final f = e.frameOf(hl)!.rect;
      final wide =
          e.resized(hl, f.right + 30, f.bottom, corner: 2) as HighlightLayer;
      expect(wide.region.x, closeTo(hl.region.x, 1e-3));
      expect(wide.region.w, greaterThan(hl.region.w));
    });

    test('girar encaixa nos ângulos retos e normaliza', () {
      final l = shotLayer();
      double at(double d) =>
          (LayerEditor.rotated(l, d) as ScreenshotLayer).rotation;
      expect(at(1.5), 0);
      expect(at(91), 90);
      expect(at(45), 45);
      expect(at(270), -90);
      const h = HighlightLayer(id: 'h', targetId: 'shot', region: NRect.full);
      expect(LayerEditor.canRotate(h), isFalse);
      expect(LayerEditor.rotated(h, 30), h);
    });

    test('guias encaixam no centro só quando perto', () {
      final d = _doc();
      final e = LayerEditor(d, _m);
      final box = d.layer('box')!;
      final dx = 540 - e.frameOf(box)!.bounds.cx;
      final near = e.snap(box, dx + 5, -900, 8);
      expect(near.dx, closeTo(dx, 1e-6));
      expect(near.guideX, 540);
      final far = e.snap(box, dx + 30, -400, 8);
      expect(far.guideX, isNull);
      expect(far.dx, dx + 30);
    });

    test('centralizar', () {
      final d = _doc();
      final e = LayerEditor(d, _m);
      final l = e.centered(d.layer('box')!, horizontal: true) as ShapeLayer;
      expect(l.rect.cx, closeTo(0.5, 1e-6));
      final v = e.centered(d.layer('box')!, horizontal: false) as ShapeLayer;
      expect(v.rect.cy, closeTo(0.5, 1e-6));
    });
  });

  group('sessão', () {
    late EditorController c;
    late ShotDocument initial;
    setUp(() {
      initial = _doc();
      c = EditorController(
        initial,
        measurer: _m,
        review: (d) => validateDocument(d, _m),
      );
    });
    tearDown(() => c.dispose());

    test('um arraste contínuo vira um único passo', () {
      final text = c.document.layer('text')! as TextLayer;
      for (var i = 1; i <= 20; i++) {
        c.previewLayer(text.copyWith(fontSize: 0.05 + i * 0.001));
      }
      expect(c.canUndo, isFalse);
      c.commit();
      expect(c.canUndo, isTrue);
      c.undo();
      expect(c.document, initial);
      expect(c.canUndo, isFalse);
      c.redo();
      expect((c.document.layer('text')! as TextLayer).fontSize, 0.07);
    });

    test('desfaz pelo menos 50 passos', () {
      c.selected.value = 'box';
      for (var i = 0; i < 60; i++) {
        c.nudge(1, 0);
      }
      for (var i = 0; i < 60; i++) {
        c.undo();
      }
      expect(c.document, initial);
      expect(c.dirty.value, isFalse);
    });

    test('só a camada alterada é repintada', () {
      final hits = <String, int>{};
      for (final id in ['shot', 'hl', 'text', 'box', 'background']) {
        c.signal(id).addListener(() => hits[id] = (hits[id] ?? 0) + 1);
      }
      c.selected.value = 'box';
      c.nudge(5, 0);
      expect(hits, {'box': 1});
      hits.clear();
      // O destaque acompanha o print.
      c.applyLayer(
        (c.document.layer('shot')! as ScreenshotLayer).copyWith(cx: 0.4),
      );
      expect(hits.keys.toSet(), {'shot', 'hl'});
      hits.clear();
      c.add(const BlurLayer(id: 'b', targetId: 'shot', region: NRect.full));
      expect(hits.keys, contains('shot'));
    });

    test('arrastar não muda o documento até soltar', () {
      c.dragBy('shot', 100, 50, 0);
      expect(c.document, initial);
      expect(c.follows('hl', 'shot'), isTrue);
      expect(c.follows('text', 'shot'), isFalse);
      c.endDrag();
      final s = c.document.layer('shot')! as ScreenshotLayer;
      expect(s.cx * 1080, closeTo(640, 0.01));
      c.undo();
      expect(c.document, initial);
      c
        ..dragBy('shot', 9, 9, 0)
        ..cancelDrag()
        ..endDrag();
      expect(c.document, initial);
    });

    test('duplicar, excluir, bloquear e ocultar', () {
      c
        ..selected.value = 'box'
        ..duplicateSelected();
      expect(c.document.layers, hasLength(5));
      expect(c.selected.value, isNot('box'));
      c.deleteSelected();
      expect(c.document.layers, hasLength(4));
      expect(c.selected.value, isNull);
      c
        ..selected.value = 'box'
        ..toggleLock(c.selectedLayer!)
        ..deleteSelected()
        ..nudge(9, 9)
        ..dragBy('box', 9, 9, 0);
      expect(c.drag.value, isNull);
      expect(c.document.layer('box')!.locked, isTrue);
      expect(
        (c.document.layer('box')! as ShapeLayer).rect,
        (initial.layer('box')! as ShapeLayer).rect,
      );
      c.toggleVisible(c.selectedLayer!);
      expect(c.selectedLayer!.visible, isFalse);
    });

    test('avisos acompanham a edição', () async {
      final text = c.document.layer('text')! as TextLayer;
      c.previewLayer(text.copyWith(text: 'Baixe agora grátis'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(
        c.issues.value.map((i) => i.code),
        contains(IssueCode.discouragedTerm),
      );
      c
        ..commit()
        ..undo();
      expect(
        c.issues.value.map((i) => i.code),
        isNot(contains(IssueCode.discouragedTerm)),
      );
    });

    test('salvo é a nova referência de alterações pendentes', () {
      c
        ..selected.value = 'box'
        ..nudge(3, 0);
      expect(c.dirty.value, isTrue);
      c.markSaved();
      expect(c.dirty.value, isFalse);
      c.undo();
      expect(c.dirty.value, isTrue);
    });
  });
}
