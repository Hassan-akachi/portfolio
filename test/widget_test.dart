import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/main.dart';

void main() {
  testWidgets('narrow screens show the phone home screen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PortfolioApp());
    expect(find.text('Lagos'), findsWidgets);
    expect(find.text('Toronto'), findsOneWidget);
    expect(find.text('SofiBanque'), findsOneWidget);
    await _teardown(tester);
  });

  testWidgets('wide screens show the Windows desktop with Projects open', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PortfolioApp());
    expect(find.text('Projects'), findsWidgets);
    expect(find.text('Hassan_Sorunke_Resume.pdf'), findsNothing); // Start menu closed
    await _teardown(tester);
  });
}

/// Unmount and let the weather request's timeout run out.
Future<void> _teardown(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 10));
}
