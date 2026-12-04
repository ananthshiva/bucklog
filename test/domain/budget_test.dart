import 'package:bucklog/core/domain/budget.dart';
import 'package:bucklog/core/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

Payment pay(int id, int amount, {int? share, Tag? tag, PaymentStatus status = PaymentStatus.confirmed, int? refundOf, int? settles}) {
  final t = DateTime(2026, 12, 10);
  return Payment(
    id: id,
    payeeName: 'x',
    amountPaise: amount,
    mySharePaise: share ?? amount,
    method: PaymentMethod.upi,
    status: status,
    paidAt: t,
    createdAt: t,
    updatedAt: t,
    tags: [?tag],
    refundOfId: refundOf,
    settlesShareId: settles,
  );
}

void main() {
  const food = Tag(id: 1, name: 'Food', color: 0, icon: 'food', monthlyLimitPaise: 10000);

  group('period', () {
    test('calendar month', () {
      final p = BudgetPeriod.containing(DateTime(2026, 12, 18), startDay: 1);
      expect(p.start, DateTime(2026, 12, 1));
      expect(p.end, DateTime(2027, 1, 1));
      expect(p.daysLeft(DateTime(2026, 12, 18, 20)), 14);
    });
    test('salary day before the start day falls in the previous period', () {
      final p = BudgetPeriod.containing(DateTime(2026, 1, 3), startDay: 5);
      expect(p.start, DateTime(2025, 12, 5));
      expect(p.end, DateTime(2026, 1, 5));
      expect(p.previous.start, DateTime(2025, 11, 5));
    });
  });

  group('levels and warnings', () {
    test('80% is amber, over is red', () {
      expect(budgetLevel(spentPaise: 7999, limitPaise: 10000), BudgetLevel.ok);
      expect(budgetLevel(spentPaise: 8000, limitPaise: 10000), BudgetLevel.warning);
      expect(budgetLevel(spentPaise: 10000, limitPaise: 10000), BudgetLevel.warning);
      expect(budgetLevel(spentPaise: 10001, limitPaise: 10000), BudgetLevel.over);
      expect(budgetLevel(spentPaise: 99, limitPaise: null), BudgetLevel.ok);
    });
    test('warning includes this payment', () {
      final w = warningFor(primaryTag: food, spentSoFarPaise: 7000, amountPaise: 1500)!;
      expect(w.level, BudgetLevel.warning);
      expect(w.remainingAfterPaise, 1500);
      expect(warningFor(primaryTag: food, spentSoFarPaise: 1000, amountPaise: 100), isNull);
    });
  });

  group('ledger', () {
    test('only confirmed own share, refunds netted, pay-backs skipped', () {
      final l = SpendLedger(
        [
          pay(1, 10000, tag: food),
          pay(2, 40000, share: 10000, tag: food),
          pay(3, 5000, status: PaymentStatus.pending, tag: food),
          pay(4, 3000, settles: 9),
          pay(5, 2000),
        ],
        refunds: [pay(6, 4000, refundOf: 1), pay(7, 20000, refundOf: 2)],
      );
      // 1: 10000-4000; 2: share 10000 minus 1/4 of 20000 refund; 5: 2000
      expect(l.totalPaise, 6000 + 5000 + 2000);
      expect(l.byTag()[1], 11000);
      expect(l.byTag()[null], 2000);
    });
  });
}
