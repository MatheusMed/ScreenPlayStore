import 'package:flutter_test/flutter_test.dart';


import '../helpers/flow.dart';

void main() {
  setUpFlow();

  for (final size in [narrow, wide]) {
    testWidgets('acessibilidade e texto grande em ${size.width}', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await toReview(tester, size);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await openSecond(tester);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  }
}
