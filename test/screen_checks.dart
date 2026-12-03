import 'package:catuss_social/src/app.dart';
import 'package:catuss_social/src/catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void phone(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void checkScreens(Iterable<Screen> screens) {
  for (final screen in screens) {
    testWidgets('${screen.name} renders at the design width', (tester) async {
      phone(tester);
      await tester.pumpWidget(CatussApp(initialScreen: screen));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey(screen.name)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
