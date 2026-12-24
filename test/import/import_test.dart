import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bucklog/core/data/payments_repository.dart';
import 'package:bucklog/core/data/tags_repository.dart';
import 'package:bucklog/core/db/database.dart';
import 'package:bucklog/core/domain/models.dart';
import 'package:bucklog/features/import/domain/import_plan.dart';
import 'package:bucklog/features/import/domain/statement.dart';
import 'package:bucklog/features/import/import_service.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late PaymentsRepository repo;
  late ImportService service;
  final now = DateTime(2026, 12, 6, 23);

  setUp(() {
    db = AppDatabase.memory();
    repo = PaymentsRepository(db, clock: () => now);
    service = ImportService(repo, pdfText: (b, {password}) async => '');
  });
  tearDown(() => db.close());

  Future<int> record(int paise, DateTime at, {PaymentStatus status = PaymentStatus.confirmed, String name = 'Sharma Store', String? vpa = 'sharma@ybl', List<int> tags = const []}) =>
      repo.create(
        PaymentDraft(
          payeeName: name,
          payeeVpa: vpa,
          amountPaise: paise,
          method: PaymentMethod.upi,
          status: status,
          paidAt: at,
          tagIds: tags,
        ),
      );

  StatementEntry line(int paise, DateTime at, {String name = 'SHARMA STORE', String? ref, bool hasTime = true, String? vpa}) => StatementEntry(
    payeeName: name,
    payeeVpa: vpa,
    amountPaise: paise,
    at: at,
    hasTime: hasTime,
    direction: EntryDirection.debit,
    ref: ref,
  );

  ParsedStatement statement(List<StatementEntry> e) =>
      ParsedStatement(source: StatementSource.phonePe, entries: e, format: 'PDF');

  test('a pending Pay with UPI payment is confirmed, not duplicated', () async {
    final pending = await record(34000, DateTime(2026, 12, 6, 14, 2), status: PaymentStatus.pending);
    final plan = await service.plan(statement([line(34000, DateTime(2026, 12, 6, 14, 5), ref: '633412345678')]));
    expect(plan.items.single.kind, ImportKind.confirm);
    expect(plan.items.single.match!.id, pending);
    final r = await service.apply(plan, StatementSource.phonePe, askForDetails: true);
    expect(r, (added: 0, confirmed: 1, redated: 0));
    final p = (await repo.get(pending))!;
    expect(p.status, PaymentStatus.confirmed);
    expect(p.importRef, 'upi:633412345678');
    expect((await repo.all()), hasLength(1));
  });

  test('a recorded payment is recognised; a far one only flagged', () async {
    await record(34000, DateTime(2026, 12, 6, 14, 1));
    await record(12000, DateTime(2026, 12, 6, 9, 0));
    final plan = await service.plan(statement([
      line(34000, DateTime(2026, 12, 6, 14, 5), ref: '633412345678'),
      line(12000, DateTime(2026, 12, 6, 19, 30), ref: '633412345679'),
      line(5000, DateTime(2026, 12, 6, 19, 30), ref: '633412345680'),
    ]));
    final kinds = {for (final i in plan.items) i.entry.amountPaise: i.kind};
    expect(kinds, {34000: ImportKind.recorded, 12000: ImportKind.maybeRecorded, 5000: ImportKind.add});
    expect(plan.selected.map((i) => i.entry.amountPaise), [5000]);
  });

  test('a failed attempt and its retry: the statement line matches the retry', () async {
    await record(34000, DateTime(2026, 12, 6, 14, 0), status: PaymentStatus.failed);
    final retry = await record(34000, DateTime(2026, 12, 6, 14, 2));
    final plan = await service.plan(statement([line(34000, DateTime(2026, 12, 6, 14, 4))]));
    expect(plan.items.single.kind, ImportKind.recorded);
    expect(plan.items.single.match!.id, retry);
  });

  test('one Bucklog payment matches only one line', () async {
    await record(2000, DateTime(2026, 12, 6, 8, 0));
    final plan = await service.plan(statement([
      line(2000, DateTime(2026, 12, 6, 8, 3), ref: '633400000001'),
      line(2000, DateTime(2026, 12, 6, 8, 20), ref: '633400000002'),
    ]));
    expect(plan.items.map((i) => i.kind).toSet(), {ImportKind.recorded, ImportKind.add});
  });

  test('new lines are added with the payee\'s last tag, and not imported twice', () async {
    final food = (await TagsRepository(db).active()).firstWhere((t) => t.name == 'Food');
    await record(9900, DateTime(2026, 11, 1, 9), name: 'Swiggy', vpa: 'swiggy@icici', tags: [food.id]);
    final s = statement([
      line(24900, DateTime(2026, 12, 5, 21, 14), name: 'SWIGGY LIMITED', vpa: 'swiggy@icici', ref: '633412345678'),
      line(4500, DateTime(2026, 12, 5, 10), name: 'Chai Point'),
      line(4500, DateTime(2026, 12, 5, 10), name: 'Chai Point'), // the same line twice
    ]);
    final plan = await service.plan(s);
    expect(plan.items, hasLength(2));
    expect(plan.alreadyImported, 1);
    final r = await service.apply(plan, StatementSource.paytm, askForDetails: false);
    expect(r.added, 2);
    final all = await repo.all();
    final swiggy = all.firstWhere((p) => p.amountPaise == 24900);
    expect(swiggy.payeeName, 'Swiggy'); // the name the person knows it by
    expect(swiggy.primaryTag?.id, food.id);
    expect(swiggy.upiApp, 'net.one97.paytm');
    expect(swiggy.isConfirmed, isTrue);
    final chai = all.firstWhere((p) => p.amountPaise == 4500);
    expect(chai.detailsDismissed, isTrue);
    expect((await repo.watchPending().first), isEmpty);

    final again = await service.plan(s);
    expect(again.items, isEmpty);
    expect(again.alreadyImported, 3);
  });

  test('unticked "already recorded" lines are remembered', () async {
    final id = await record(34000, DateTime(2026, 12, 6, 14, 1));
    final s = statement([line(34000, DateTime(2026, 12, 6, 14, 5), ref: '633412345678')]);
    await service.apply(await service.plan(s), StatementSource.phonePe, askForDetails: true);
    expect((await repo.get(id))!.importRef, 'upi:633412345678');
    expect((await service.plan(s)).alreadyImported, 1);
  });

  test('credits and failed lines are left out', () async {
    final plan = await service.plan(statement([
      StatementEntry(payeeName: 'Asha', amountPaise: 100, at: now, direction: EntryDirection.credit),
      StatementEntry(payeeName: 'Ravi', amountPaise: 100, at: now, direction: EntryDirection.debit, status: EntryStatus.failed),
    ]));
    expect(plan.items, isEmpty);
    expect(plan.received, 1);
    expect(plan.notCompleted, 1);
  });

  test('a CSV end to end', () async {
    const csv = 'Date,Time,Transaction Details,Amount,UPI Ref No.\n06/12/2026,14:05:00,Paid to Sharma Store,-340,633412345678\n';
    final s = await service.read(Uint8List.fromList(utf8.encode(csv)), 'paytm.csv');
    final plan = await service.plan(s);
    await service.apply(plan, s.source, askForDetails: true);
    final p = (await repo.all()).single;
    expect(p.amountPaise, 34000);
    expect(p.needsDetails, isTrue);
  });

  test('a re-import corrects dates an earlier import misread', () async {
    // What the old PDF reader did with "30 Nov 10:15 PM": the year 2010.
    final wrong = line(24900, DateTime(2010, 11, 30, 22, 15), ref: '633412345678');
    await service.apply(await service.plan(statement([wrong])), StatementSource.paytm, askForDetails: false);
    final right = line(24900, DateTime(2026, 11, 30, 22, 15), ref: '633412345678');
    final plan = await service.plan(statement([right]));
    expect(plan.items.single.kind, ImportKind.redate);
    expect(plan.items.single.selected, isTrue);
    final r = await service.apply(plan, StatementSource.paytm, askForDetails: false);
    expect(r.redated, 1);
    final p = (await repo.all()).single;
    expect(p.paidAt, DateTime(2026, 11, 30, 22, 15));
    // Now it matches: nothing more to do.
    final again = await service.plan(statement([right]));
    expect(again.items, isEmpty);
    expect(again.alreadyImported, 1);
  });

  test('a payment matched (not added) by an import keeps its own date', () async {
    final id = await record(34000, DateTime(2026, 12, 6, 14, 1));
    final s = statement([line(34000, DateTime(2026, 12, 6, 14, 5), ref: '633412345678')]);
    await service.apply(await service.plan(s), StatementSource.phonePe, askForDetails: true);
    final later = statement([line(34000, DateTime(2026, 12, 9, 14, 5), ref: '633412345678')]);
    expect((await service.plan(later)).items, isEmpty);
    expect((await repo.get(id))!.paidAt, DateTime(2026, 12, 6, 14, 1));
  });

  test('a version 1 database gets the import column on upgrade', () async {
    final dir = Directory.systemTemp.createTempSync('bucklog');
    final file = File('${dir.path}/db.sqlite');
    var old = AppDatabase(NativeDatabase(file));
    await old.customStatement('SELECT 1'); // creates the file at schema 2
    await old.customStatement('DROP INDEX payments_import_ref');
    await old.customStatement('ALTER TABLE payments DROP COLUMN import_ref');
    await old.customStatement('PRAGMA user_version = 1');
    await old.close();
    final upgraded = AppDatabase(NativeDatabase(file));
    final cols = await upgraded.customSelect("SELECT name FROM pragma_table_info('payments')").get();
    expect(cols.map((r) => r.read<String>('name')), contains('import_ref'));
    expect(await PaymentsRepository(upgraded).knownImportRefs(['upi:1']), isEmpty);
    await upgraded.close();
    dir.deleteSync(recursive: true);
  });
}
