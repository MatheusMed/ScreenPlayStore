import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vitrine_shot/features/document/domain/shot_document.dart';
import 'package:vitrine_shot/features/editor/presentation/editor_canvas.dart';
import 'package:vitrine_shot/features/editor/presentation/editor_screen.dart';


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
}
