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

  test('experience is shown in years, months, and days', () {
    expect(ExperienceClock.short(DateTime(2026, 12, 29)), '3Y 5M 19D');
    expect(ExperienceClock.long(DateTime(2026, 12, 29)), '3 years, 5 months, 19 days');
    expect(ExperienceClock.long(DateTime(2024, 8, 11)), '1 year, 1 month, 1 day');
    expect(ExperienceClock.short(DateTime(2027, 1, 5)), '3Y 5M 26D');
    expect(ExperienceClock.short(DateTime(2027, 3, 5)), '3Y 7M 23D');
    expect(ExperienceClock.long(DateTime(2027, 7, 10)), '4 years');
    expect(ExperienceClock.short(DateTime(2027, 7, 9)), '3Y 11M 29D');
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
    expect(find.text(ExperienceClock.short()), findsOneWidget);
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
