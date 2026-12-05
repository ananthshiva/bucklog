import 'package:bucklog/core/data/payments_repository.dart';
import 'package:bucklog/core/data/split_repository.dart';
import 'package:bucklog/core/db/database.dart';
import 'package:bucklog/core/domain/budget.dart';
import 'package:bucklog/core/domain/models.dart';
import 'package:bucklog/features/split/domain/split_math.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late PaymentsRepository payments;
  late SplitRepository splits;
  final now = DateTime(2026, 12, 10, 21);

  setUp(() {
    db = AppDatabase.memory();
    payments = PaymentsRepository(db, clock: () => now);
    splits = SplitRepository(db, payments, clock: () => now);
  });
  tearDown(() => db.close());

  const lines = BillLines(items: [BillItem(name: 'Thali', pricePaise: 120000)], totalPaise: 120000);
  SplitResult fourWays(Payer payer) =>
      computeSplit(SplitInput(items: lines.items, totalPaise: 120000, headcount: 4, payer: payer));

  test('splitting my payment: only my share counts, the rest is to collect', () async {
    final id = await payments.create(
      PaymentDraft(
        payeeName: 'Toit',
        amountPaise: 120000,
        method: PaymentMethod.upi,
        status: PaymentStatus.confirmed,
        paidAt: now,
      ),
    );
    final billId = await splits.save(
      SplitDraft(title: 'Toit', lines: lines, result: fourWays(const PaidByMe()), headcount: 4, payer: const PaidByMe(), paidAt: now, paymentId: id),
    );
    expect((await payments.get(id))!.mySharePaise, 30000);

    var open = await splits.open();
    expect(open.single.iPaid, isTrue);
    expect(open.single.outstandingPaise, 90000);
    expect(open.single.peopleLeft, 3);

    final saved = await splits.watchBill(billId).first;
    final rest = saved!.shares.firstWhere((s) => !s.isMe);
    await splits.setPaidCount(rest.id, 3);
    open = await splits.open();
    expect(open, isEmpty);

    // Editing the payment keeps the split share.
    final p = (await payments.get(id))!;
    await payments.update(
      id,
      PaymentDraft(payeeName: p.payeeName, amountPaise: p.amountPaise, method: p.method, status: p.status, paidAt: p.paidAt, note: 'Friday'),
    );
    expect((await payments.get(id))!.mySharePaise, 30000);

    await splits.delete(billId);
    expect((await payments.get(id))!.mySharePaise, 120000);
  });

  test('someone else paid: my share is spending and To pay until I pay back', () async {
    const payer = PaidByOther(name: 'Rahul');
    await splits.save(
      SplitDraft(title: 'Dinner', lines: lines, result: fourWays(payer), headcount: 4, payer: payer, paidAt: now),
    );
    final open = await splits.open();
    expect(open.single.iPaid, isFalse);
    expect(open.single.outstandingPaise, 30000);
    expect(open.single.payerName, 'Rahul');

    final created = (await payments.all()).single;
    expect(created.method, PaymentMethod.otherPaid);
    expect(created.mySharePaise, 30000);
    expect(created.note, 'Paid by Rahul');

    // Paying Rahul back through Bucklog settles the share and doesn't count twice.
    final back = await payments.create(
      PaymentDraft(
        payeeName: 'Rahul',
        payeeVpa: 'rahul@okaxis',
        amountPaise: 30000,
        method: PaymentMethod.upi,
        status: PaymentStatus.pending,
        paidAt: now,
        settlesShareId: open.single.myShareId,
      ),
    );
    await payments.confirm(back);
    expect(await splits.open(), isEmpty);
    final ledger = await payments.ledger(BudgetPeriod.containing(now));
    expect(ledger.totalPaise, 30000);
  });
}
