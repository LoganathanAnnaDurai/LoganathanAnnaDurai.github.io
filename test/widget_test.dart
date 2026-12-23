import 'package:flutter_test/flutter_test.dart';
import 'package:loganathan_portfolio/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('portfolio shows the developer name', (tester) async {
    await tester.pumpWidget(const PortfolioApp());
    await tester.pump();
    expect(find.text('Loganathan A'), findsWidgets);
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
