import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'more_screens_test.dart' show setUpMoreTests, startScreen;

void main() {
  setUpMoreTests();

  for (final arabic in [false, true]) {
    final label = arabic ? 'المجموعات المنضم إليها' : 'Joined Groups';

    testWidgets('$label switches to the Groups tab without pushing a route',
        (tester) async {
      final router = await startScreen(tester, '/more', arabic: arabic);
      final controller =
          tester.widget<PageView>(find.byType(PageView)).controller!;
      expect(controller.page, 3);

      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(controller.page, 1);
      expect(find.text('Groups destination'), findsOneWidget);
      expect(router.canPop(), isFalse);
      expect(tester.takeException(), isNull);
    });
  }
}
