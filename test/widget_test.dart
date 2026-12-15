import 'package:flutter_test/flutter_test.dart';
import 'package:expense_ease/main.dart';

void main() {
  testWidgets('ExpenseEase app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const ExpenseEaseApp());

    expect(find.text('ExpenseEase'), findsOneWidget);
    expect(find.text('Total Balance'), findsOneWidget);
  });
}