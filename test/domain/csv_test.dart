import 'package:bucklog/core/domain/models.dart';
import 'package:bucklog/features/history/csv_export.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('quotes, escapes and neutralises formulas', () {
    final t = DateTime(2026, 12, 1, 9, 5);
    final csv = paymentsToCsv([
      Payment(
        id: 1,
        payeeName: '=HYPERLINK("x")',
        amountPaise: 34050,
        mySharePaise: 34050,
        method: PaymentMethod.cash,
        status: PaymentStatus.confirmed,
        paidAt: t,
        createdAt: t,
        updatedAt: t,
        note: 'tea, "masala"',
      ),
    ]);
    final row = csv.split('\n')[1];
    expect(row, startsWith('1,2026-12-01,09:05,"\'=HYPERLINK(""x"")",,340.50,340.50,cash,confirmed,,"tea, ""masala"""'));
  });
}
