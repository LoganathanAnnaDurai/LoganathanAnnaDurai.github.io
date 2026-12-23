import 'package:flutter_test/flutter_test.dart';
import 'package:loganathan_portfolio/main.dart';

void main() {
  testWidgets('portfolio shows the developer name', (tester) async {
    await tester.pumpWidget(const PortfolioApp());
    await tester.pump();
    expect(find.text('Loganathan A'), findsWidgets);
    await tester.pump(const Duration(seconds: 2));
  });
}
