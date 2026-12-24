import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loganathan_portfolio/experience.dart';
import 'package:loganathan_portfolio/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('experience years increase from one day to the next', () {
    final first = DateTime(2026, 12, 24);
    final next = DateTime(2026, 12, 25);
    expect(ExperienceClock.days(next), ExperienceClock.days(first) + 1);
    expect(ExperienceClock.years(next), greaterThan(ExperienceClock.years(first)));
  });

  testWidgets('portfolio shows the developer name', (tester) async {
    await tester.pumpWidget(const PortfolioApp());
    await tester.pump();
    expect(find.text('Loganathan A'), findsWidgets);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('desktop layout shows hero metrics', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PortfolioApp());
    await tester.pump();
    expect(find.text('Loganathan A'), findsWidgets);
    expect(find.textContaining('Years of experience'), findsOneWidget);
    expect(find.text(ExperienceClock.yearsText()), findsWidgets);
    expect(find.text('Chennai'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('theme toggle switches to light mode', (tester) async {
    await tester.pumpWidget(const PortfolioApp());
    await tester.pump();
    expect(find.byTooltip('Switch to light theme'), findsOneWidget);
    await tester.tap(find.byTooltip('Switch to light theme'));
    await tester.pump();
    expect(find.byTooltip('Switch to dark theme'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
