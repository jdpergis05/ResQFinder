import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:project/main.dart';

void main() {
  testWidgets('App builds without crashing', (WidgetTester tester) async {
    // Build the app with isLoggedIn set to false
    await tester.pumpWidget(MyApp(isLoggedIn: false));

    // Verify that the WelcomePage is displayed
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
