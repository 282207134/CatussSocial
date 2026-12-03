import 'package:catuss_social/src/app.dart';
import 'package:catuss_social/src/catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screen_checks.dart';

void main() {
  testWidgets('login, search and send a private message', (tester) async {
    phone(tester);
    await tester.pumpWidget(const CatussApp(initialScreen: Screen.login));
    await tester.enterText(find.byType(TextFormField).first, 'demo@catuss.app');
    await tester.enterText(find.byType(TextFormField).last, 'catuss2026');
    await tester.tap(find.text('Log in').last);
    await tester.pumpAndSettle();
    expect(find.text('Hello, Jasmine'), findsOneWidget);

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Sofia');
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Text && widget.data == 'Sofia',
      ),
      findsOneWidget,
    );
    expect(find.text('Emill'), findsNothing);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Direct'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sofia'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Meet at the park?');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Meet at the park?'), findsOneWidget);
  });

  testWidgets('publish a local post and retain its caption', (tester) async {
    phone(tester);
    await tester.pumpWidget(const CatussApp(initialScreen: Screen.newPost));
    await tester.enterText(find.byType(TextFormField), 'A new adventure');
    await tester.tap(find.byTooltip('Publish'));
    await tester.pumpAndSettle();
    expect(find.text('Hello, Jasmine'), findsOneWidget);
    expect(find.text('A new adventure', findRichText: true), findsOneWidget);
  });
}
