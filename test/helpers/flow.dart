import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screen_play_store/app/app.dart';
import 'package:screen_play_store/features/editor/presentation/editor_canvas.dart';
import 'package:screen_play_store/features/editor/presentation/editor_screen.dart';
import 'package:screen_play_store/features/imaging/application/image_import.dart';
import 'package:screen_play_store/features/projects/domain/project.dart';
import 'package:screen_play_store/features/projects/presentation/review_screen.dart';

import 'fakes.dart';
import 'fixtures.dart';

const wide = Size(1280, 900), narrow = Size(400, 860);

late List<IncomingFile> shots;
late TestApp app;

/// Prepara os shots e um app novo para cada teste.
void setUpFlow() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
    shots = await samplePrints(3);
  });
  setUp(() => app = TestApp());
}

Project project() => app.repo.projects.values.single;

Future<void> start(WidgetTester tester, [Size size = wide]) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.localesTestValue = const [Locale('pt', 'BR')];
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(
    ProviderScope(overrides: app.overrides, child: const ScreenPlayStoreApp()),
  );
  await tester.pumpAndSettle();
}

/// Avança o relógio real (isolates, decodificação) e o da tela.
Future<void> until(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 600 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(done(), isTrue, reason: 'a condição não foi atingida');
}

Future<void> rest(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

Finder button(String text) => find.ancestor(
  of: find.text(text),
  matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
);

Future<void> toReview(WidgetTester tester, [Size size = wide]) async {
  app.gateway.next = shots;
  await start(tester, size);
  await tester.tap(button('Novo projeto').first);
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).first, 'Meu Bolso');
  await tester.tap(button('Continuar'));
  await rest(tester);
  await tester.tap(button('Adicionar imagens').first);
  await until(tester, () => find.text('3. print_3.png').evaluate().isNotEmpty);
  await rest(tester);
  await tester.tap(button('Continuar'));
  await tester.pumpAndSettle();
  await tester.tap(button('Gerar imagens'));
  await until(
    tester,
    () => find.byType(ReviewScreen).evaluate().isNotEmpty,
  );
  await rest(tester);
}

Finder cards() => find.byWidgetPredicate(
  (w) => w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('open-'),
);

Future<void> openSecond(WidgetTester tester) async {
  final card = find.byKey(ValueKey('open-${project().items[1].id}'));
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await rest(tester);
  expect(find.byType(EditorScreen), findsOneWidget);
  // Só a imagem escolhida é editada.
  expect(find.byType(EditorCanvas), findsOneWidget);
}

Future<void> typeText(WidgetTester tester, String text) async {
  final layer = project().items[1].document!.texts.first.text;
  final tile = find.descendant(
    of: find.byType(EditorScreen),
    matching: find.widgetWithText(ListTile, layer),
  );
  await tester.scrollUntilVisible(
    tile.first,
    120,
    scrollable: find
        .descendant(
          of: find.byType(EditorScreen),
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axis == Axis.vertical,
          ),
        )
        .last,
  );
  await tester.tap(tile.first);
  await tester.pumpAndSettle();
  final field = find.byKey(const ValueKey('text-content'));
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

