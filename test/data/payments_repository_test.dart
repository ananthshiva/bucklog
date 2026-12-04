import 'package:bucklog/core/data/payments_repository.dart';
import 'package:bucklog/core/data/tags_repository.dart';
import 'package:bucklog/core/db/database.dart';
import 'package:bucklog/core/domain/budget.dart';
import 'package:bucklog/core/domain/models.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late PaymentsRepository repo;
  late TagsRepository tags;
  var now = DateTime(2026, 12, 10, 12);

  setUp(() {
    db = AppDatabase.memory();
    repo = PaymentsRepository(db, clock: () => now);
    tags = TagsRepository(db);
  });
  tearDown(() => db.close());

  Future<Tag> tagNamed(String n) async =>
      (await tags.active()).firstWhere((t) => t.name == n);

  PaymentDraft draft({
    int amount = 34000,
    int? share,
    List<int> tagIds = const [],
    PaymentStatus status = PaymentStatus.confirmed,
    DateTime? at,
    String name = 'Sharma Store',
    String? vpa = 'sharma@ybl',
  }) => PaymentDraft(
    payeeName: name,
    payeeVpa: vpa,
    amountPaise: amount,
    mySharePaise: share,
    method: PaymentMethod.upi,
    status: status,
    paidAt: at ?? now,
    tagIds: tagIds,
  );

  test('starter tags are seeded in order', () async {
    final names = (await tags.active()).map((t) => t.name).toList();
    expect(names, [
      'Food', 'Groceries', 'Transport', 'Shopping',
      'Bills', 'Health', 'Entertainment', 'Other',
    ]);
  });

  test('create stores payee, tags and remembers last tag', () async {
    final food = await tagNamed('Food');
    final id = await repo.create(draft(tagIds: [food.id]));
    final p = (await repo.get(id))!;
    expect(p.payeeVpa, 'sharma@ybl');
    expect(p.primaryTag?.name, 'Food');
    expect(p.mySharePaise, 34000);
    final payee = await repo.payeeByVpa('SHARMA@ybl');
    expect(payee?.lastTagId, food.id);
  });

  test('pending lists unconfirmed then untagged', () async {
    final food = await tagNamed('Food');
    await repo.create(draft(status: PaymentStatus.pending, tagIds: [food.id]));
    final untagged = await repo.create(draft(name: 'Chai', vpa: null));
    await repo.create(draft(tagIds: [food.id]));
    final items = await repo.watchPending().first;
    expect(items.length, 2);
    expect(items[0], isA<UnconfirmedPayment>());
    expect(items[1], isA<PaymentWithoutTag>());
    await repo.dismissDetails(untagged);
    expect((await repo.watchPending().first).length, 1);
  });

  test('ledger counts my share, nets refunds, skips pending', () async {
    final food = await tagNamed('Food');
    final period = BudgetPeriod.containing(now);
    final a = await repo.create(draft(amount: 100000, tagIds: [food.id]));
    await repo.create(draft(amount: 120000, share: 20000, tagIds: [food.id]));
    await repo.create(draft(amount: 5000, status: PaymentStatus.pending, tagIds: [food.id]));
    await repo.addRefund(originalId: a, amountPaise: 30000, at: now.add(const Duration(days: 30)));
    final l = await repo.ledger(period);
    expect(l.totalPaise, 100000 - 30000 + 20000);
    expect(await repo.spentOnTag(food.id, period), 90000);
  });

  test('refund cannot exceed what is left', () async {
    final a = await repo.create(draft(amount: 1000));
    await repo.addRefund(originalId: a, amountPaise: 600, at: now);
    expect(
      () => repo.addRefund(originalId: a, amountPaise: 500, at: now),
      throwsArgumentError,
    );
  });

  test('soft delete hides, undo restores, purge removes', () async {
    final id = await repo.create(draft());
    await repo.softDelete(id);
    expect(await repo.history(const PaymentFilter()), isEmpty);
    await repo.undoDelete(id);
    expect((await repo.history(const PaymentFilter())).length, 1);
    await repo.softDelete(id);
    now = now.add(const Duration(minutes: 1));
    await repo.purgeDeleted(before: now);
    expect(await repo.get(id), isNull);
  });

  test('history search and filters', () async {
    final food = await tagNamed('Food');
    final travel = await tagNamed('Transport');
    await repo.create(draft(name: 'Sharma Store', tagIds: [food.id]));
    await repo.create(draft(name: 'Uber', vpa: 'uber@axis', amount: 25000, tagIds: [travel.id]));
    expect((await repo.history(const PaymentFilter(query: 'shar'))).length, 1);
    expect((await repo.history(const PaymentFilter(query: 'axis'))).single.payeeName, 'Uber');
    expect((await repo.history(PaymentFilter(tagIds: {travel.id}))).single.payeeName, 'Uber');
    expect((await repo.history(const PaymentFilter(minPaise: 30000))).single.payeeName, 'Sharma Store');
    expect((await repo.history(const PaymentFilter(query: '100%'))), isEmpty);
    expect((await repo.history(const PaymentFilter(payeeKey: 'vpa:uber@axis'))).length, 1);
  });

  test('cash payees group by name', () async {
    await repo.create(draft(name: 'Chai stall', vpa: null));
    await repo.create(draft(name: 'chai stall ', vpa: null));
    final payees = await repo.searchPayees('chai');
    expect(payees.length, 1);
  });
}
