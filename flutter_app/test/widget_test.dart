import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sham_cash/balance_api.dart';
import 'package:sham_cash/main.dart';

void main() {
  testWidgets('shows the demo marker and API balance', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BalancePage(
          loadBalance: () async => const DemoBalance(
            amountMinor: 4_500_000_000,
            currency: 'USD',
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('رصيد تجريبي'), findsOneWidget);
    expect(find.text('USD 45,000,000.00'), findsOneWidget);
  });

  test('rejects an API response that is not explicitly marked as demo', () {
    expect(
      () => DemoBalance.fromJson({
        'mode': 'live',
        'isDemo': false,
        'balance': {'amountMinor': 4_500_000_000, 'currency': 'USD'},
      }),
      throwsFormatException,
    );
  });
}
