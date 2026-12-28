import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screen_play_store/app/app.dart';
import 'package:screen_play_store/app/providers.dart';
import 'package:screen_play_store/features/imaging/application/image_import.dart';


import '../helpers/flow.dart';

void main() {
  setUpFlow();

  testWidgets('exportar valida e entrega todas', (tester) async {
    await toReview(tester);
    await tester.tap(button('Exportar'));
    await until(
      tester,
      () => find.text('meu-bolso_celular_03.png').evaluate().isNotEmpty,
    );
    await rest(tester);
    await tester.tap(button('Salvar em uma pasta'));
    await rest(tester);
    expect(app.gateway.delivered, hasLength(3));
  });

  testWidgets('arquivo ruim avisa só naquele item', (tester) async {
    app.seedProject();
    app.gateway.next = [
      shots.first,
      IncomingFile('ruim.png', () async => Uint8List.fromList([1, 2, 3])),
    ];
    await start(tester);
    await tester.tap(find.text('Meu Bolso'));
    await rest(tester);
    await tester.tap(button('Continuar'));
    await rest(tester);
    await tester.tap(button('Adicionar imagens').first);
    await until(tester, () => project().items.isNotEmpty);
    await rest(tester);
    expect(find.textContaining('ruim.png'), findsOneWidget);
    expect(find.text('1. print_1.png'), findsOneWidget);
  });

  testWidgets('nome é obrigatório e projeto pode ser excluído', (tester) async {
    await start(tester);
    await tester.tap(button('Novo projeto'));
    await tester.pumpAndSettle();
    await tester.tap(button('Continuar'));
    await tester.pumpAndSettle();
    expect(app.repo.projects, isEmpty);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    app.seedProject();
    await app.repo.save(project());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(button('Excluir'));
    await tester.pumpAndSettle();
    expect(app.repo.projects, isEmpty);
  });

  testWidgets('nuvem exige consentimento e o idioma muda na hora', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(button('Cancelar'));
    await tester.pumpAndSettle();
    expect(app.settings.values['cloud'], isNull);
    final box = ProviderScope.containerOf(
      tester.element(find.byType(ScreenPlayStoreApp)),
    );
    await box.read(settingsProvider.notifier).setLanguage('en');
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
  });
}
