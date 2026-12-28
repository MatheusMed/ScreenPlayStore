import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screen_play_store/features/document/domain/shot_document.dart';
import 'package:screen_play_store/features/editor/presentation/editor_canvas.dart';
import 'package:screen_play_store/features/editor/presentation/editor_screen.dart';


import '../helpers/flow.dart';

void main() {
  setUpFlow();

  testWidgets('atalhos: excluir, desfazer, refazer, mover e salvar', (
    tester,
  ) async {
    await toReview(tester);
    await openSecond(tester);
    await tester.tapAt(tester.getCenter(find.byType(EditorCanvas)));
    await tester.pumpAndSettle();
    Finder undo() => find.widgetWithIcon(IconButton, Icons.undo);
    bool enabled(Finder f) => tester.widget<IconButton>(f).onPressed != null;
    expect(enabled(undo()), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(enabled(undo()), isTrue);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.pump();
    expect(enabled(undo()), isFalse);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(enabled(undo()), isTrue);
    final count = project().items[1].document!.layers.length;
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await rest(tester);
    expect(find.byType(EditorScreen), findsNothing);
    expect(project().items[1].document!.layers.length, lessThan(count));
  });

  testWidgets('arrastar e dar zoom no editor', (tester) async {
    await toReview(tester);
    await openSecond(tester);
    final canvas = find.byType(EditorCanvas);
    final before = project().items[1].document!;
    await tester.dragFrom(tester.getCenter(canvas), const Offset(40, 30));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.zoom_in));
    await tester.pumpAndSettle();
    final a = await tester.startGesture(
      tester.getCenter(canvas) - const Offset(30, 0),
    );
    final b = await tester.startGesture(
      tester.getCenter(canvas) + const Offset(30, 0),
    );
    await a.moveBy(const Offset(-40, 0));
    await b.moveBy(const Offset(40, 0));
    await a.up();
    await b.up();
    await tester.pumpAndSettle();
    final view = tester.widget<EditorCanvas>(canvas).view.value;
    expect(view.scale, greaterThan(1.5));
    await tester.tap(button('Salvar'));
    await rest(tester);
    expect(project().items[1].document, isNot(before));
  });

  testWidgets('adicionar elementos, propriedades e fundo sem erros', (
    tester,
  ) async {
    await toReview(tester);
    await openSecond(tester);
    final base = project().items[1].document!.layers.length;
    const labels = [
      'Texto',
      'Destaque',
      'Desfoque',
      'Retângulo',
      'Círculo',
      'Linha',
      'Seta',
      'Selo',
    ];
    for (final label in labels) {
      await tester.tap(button('Adicionar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: label);
    }
    final background = find.widgetWithText(ListTile, 'Fundo');
    final panel = find
        .descendant(
          of: find.byType(EditorScreen),
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axis == Axis.vertical,
          ),
        )
        .last;
    await tester.scrollUntilVisible(background, 150, scrollable: panel);
    await tester.ensureVisible(background);
    await tester.pumpAndSettle();
    await tester.tap(background);
    await tester.pumpAndSettle();
    for (final kind in ['Cor', 'Gradiente', 'Padrão']) {
      final chip = find.widgetWithText(ChoiceChip, kind);
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }
    await tester.tap(button('Salvar'));
    await rest(tester);
    final doc = project().items[1].document!;
    expect(doc.layers, hasLength(base + labels.length));
    expect(doc.background, isA<PatternBackground>());
  });

  for (final size in [wide, narrow]) {
    testWidgets('tamanho e alinhamento do texto, $size', (tester) async {
      await toReview(tester, size);
      await openSecond(tester);
      final canvas = find.byType(EditorCanvas);
      final c = tester.widget<EditorCanvas>(canvas).controller;
      TextLayer text() => c.document.texts.first;
      final area = tester.getRect(canvas);
      final format = c.document.format;
      final k = math.min(
        (area.width - 48) / format.width,
        (area.height - 56) / format.height,
      );
      Offset at(double x, double y) =>
          area.center +
          Offset(x - format.width / 2, y - format.height / 2) * k;
      Offset middle() {
        final r = c.edit.frameOf(text())!.rect;
        return at(r.cx, r.cy);
      }

      await tester.tapAt(middle());
      await tester.pumpAndSettle();
      expect(c.selected.value, text().id);

      // Puxar o canto para dentro, com o dedo, diminui.
      final before = text().fontSize;
      final r = c.edit.frameOf(text())!.rect;
      // O dedo quase nunca acerta o centro da alça.
      final corner = at(r.right, r.bottom) + const Offset(-12, -6);
      await tester.timedDragFrom(
        corner,
        (middle() - corner) * 0.5,
        const Duration(milliseconds: 500),
      );
      await tester.pumpAndSettle();
      expect(text().fontSize, lessThan(before * 0.8));

      // A barra funciona sem encerrar a digitação sobre a imagem.
      await tester.tapAt(middle());
      await tester.pumpAndSettle();
      final inline = find.descendant(
        of: canvas,
        matching: find.byType(TextField),
      );
      expect(inline, findsOneWidget);
      final dragged = text().fontSize;
      await tester.tap(find.byTooltip('Diminuir'));
      await tester.pumpAndSettle();
      expect(text().fontSize, lessThan(dragged));
      expect(inline, findsOneWidget);
      expect(
        tester.widget<TextField>(inline).style!.fontSize,
        closeTo(text().fontSize * format.width * k, 0.01),
      );
      await tester.tap(find.byTooltip('Alinhar à direita'));
      await tester.pumpAndSettle();
      expect(text().align, TextAlignment.right);

      c.selected.value = c.document.screenshots.first.id;
      await tester.pumpAndSettle();
      final width = c.document.screenshots.first.width;
      await tester.tap(find.byTooltip('Diminuir'));
      await tester.tap(find.byTooltip('Alinhar ao centro'));
      await tester.pumpAndSettle();
      final shot = c.document.screenshots.first;
      expect(shot.width, lessThan(width));
      expect(
        c.edit.frameOf(shot)!.bounds.cx,
        closeTo(format.width / 2, 0.01),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
