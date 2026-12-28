import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screen_play_store/features/editor/presentation/editor_screen.dart';


import '../helpers/flow.dart';

void main() {
  setUpFlow();

  for (final (name, size) in [('larga', wide), ('estreita', narrow)]) {
    testWidgets('tela $name: enviar 3, editar a segunda e salvar', (
      tester,
    ) async {
      await toReview(tester, size);
      expect(project().items, hasLength(3));
      await tester.dragUntilVisible(
        cards().last,
        find.byType(CustomScrollView),
        const Offset(0, -200),
      );
      final before = project().items;
      final scroll = tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            ),
          )
          .position;
      await openSecond(tester);
      final offset = scroll.pixels;
      await typeText(tester, 'Suas contas em ordem');
      await tester.tap(button('Salvar'));
      await rest(tester);
      expect(find.byType(EditorScreen), findsNothing);
      expect(cards(), findsWidgets);
      final after = project().items;
      expect(
        after[1].document!.texts.first.text,
        'Suas contas em ordem',
      );
      expect(after[1].edited, isTrue);
      expect(after[0], before[0]);
      expect(after[2], before[2]);
      expect(scroll.pixels, offset);
    });
  }

  testWidgets('cancelar a edição não muda nada', (tester) async {
    await toReview(tester);
    final before = project().items;
    await openSecond(tester);
    await typeText(tester, 'Isto será descartado');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Descartar'), findsOneWidget);
    await tester.tap(button('Descartar'));
    await rest(tester);
    expect(find.byType(EditorScreen), findsNothing);
    expect(project().items, before);
  });
}
