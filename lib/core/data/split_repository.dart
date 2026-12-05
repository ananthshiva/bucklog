import 'package:collection/collection.dart';
import 'package:drift/drift.dart';

import '../../features/split/domain/split_math.dart';
import '../db/database.dart';
import '../domain/models.dart';
import 'payments_repository.dart';
import 'watch.dart';

/// Everything needed to save a split the person approved.
class SplitDraft {
  const SplitDraft({
    required this.title,
    required this.lines,
    required this.result,
    required this.headcount,
    required this.payer,
    required this.paidAt,
    this.paymentId,
    this.photoPath,
    this.ocrText,
    this.instruction,
    this.tagIds = const [],
    this.mismatchAccepted = false,
  });

  /// "Dinner at Toit"; also the payee name of a payment created for it.
  final String title;
  final BillLines lines;
  final SplitResult result;
  final int headcount;
  final Payer payer;
  final DateTime paidAt;

  /// The payment being split, when the person paid it through Bucklog.
  final int? paymentId;
  final String? photoPath;
  final String? ocrText;
  final String? instruction;

  /// For a payment created by the split (someone else paid, or the person
  /// paid outside Bucklog).
  final List<int> tagIds;
  final bool mismatchAccepted;
}

class SavedSplit {
  const SavedSplit({required this.bill, required this.items, required this.shares, this.payment});
  final BillRow bill;
  final List<BillItemRow> items;
  final List<SplitShareRow> shares;
  final Payment? payment;

  bool get iPaid => bill.payer == 'me';
  SplitShareRow? get myShare => shares.firstWhereOrNull((s) => s.isMe);

  /// People in a row other than the user, for "7 of 10 paid".
  static int othersIn(SplitShareRow s) => s.isMe ? 0 : s.count;
}

/// A split with money still to move: To collect when the person paid,
/// To pay when someone else did.
class OpenSplit {
  const OpenSplit({
    required this.billId,
    required this.title,
    required this.at,
    required this.iPaid,
    required this.outstandingPaise,
    required this.peopleLeft,
    this.payerName,
    this.myShareId,
  });

  final int billId;
  final String title;
  final DateTime at;
  final bool iPaid;
  final int outstandingPaise;

  /// People who still owe (To collect); 1 for To pay.
  final int peopleLeft;
  final String? payerName;
  final int? myShareId;
}

class SplitRepository {
  SplitRepository(this._db, this._payments, {DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final PaymentsRepository _payments;
  final DateTime Function() _now;

  late final Set<ResultSetImplementation> _tables = {_db.bills, _db.billItems, _db.splitShares, _db.payments};

  /// Saves a split and makes only the person's share count as spending.
  /// Replaces an earlier split of the same payment.
  Future<int> save(SplitDraft d) {
    final me = d.result.me;
    if (d.result.totalPaise <= 0) throw ArgumentError('Nothing to split');
    return _db.transaction(() async {
      int? paymentId = d.paymentId;
      final title = d.title.trim().isEmpty ? 'Shared bill' : d.title.trim();

      switch (d.payer) {
        case PaidByMe():
          if (paymentId != null) {
            final p = await _payments.get(paymentId);
            if (p == null) throw StateError('Payment $paymentId is gone');
            // The bill may differ from what was paid (a tip, a misread total):
            // the share is the same fraction of the payment.
            final share = p.amountPaise == d.result.totalPaise
                ? me.amountEachPaise
                : (me.amountEachPaise * p.amountPaise / d.result.totalPaise).round().clamp(0, p.amountPaise);
            await (_db.update(_db.payments)..where((x) => x.id.equals(paymentId!))).write(
              PaymentsCompanion(mySharePaise: Value(share), updatedAt: Value(_now())),
            );
          } else {
            paymentId = await _payments.create(
              PaymentDraft(
                payeeName: title,
                amountPaise: d.result.totalPaise,
                mySharePaise: me.amountEachPaise,
                method: PaymentMethod.upi,
                status: PaymentStatus.confirmed,
                paidAt: d.paidAt,
                tagIds: d.tagIds,
              ),
            );
          }
        case PaidByOther(:final name):
          if (paymentId != null) throw ArgumentError('A payment you made can\'t be paid by someone else');
          paymentId = await _payments.create(
            PaymentDraft(
              payeeName: title,
              amountPaise: d.result.totalPaise,
              mySharePaise: me.amountEachPaise,
              method: PaymentMethod.otherPaid,
              status: PaymentStatus.confirmed,
              paidAt: d.paidAt,
              tagIds: d.tagIds,
              note: name == null || name.trim().isEmpty ? null : 'Paid by ${name.trim()}',
            ),
          );
      }

      final existing = await (_db.select(_db.bills)..where((b) => b.paymentId.equals(paymentId!))).get();
      for (final b in existing) {
        await (_db.delete(_db.bills)..where((x) => x.id.equals(b.id))).go();
      }

      final payerName = switch (d.payer) {
        PaidByOther(:final name) => name?.trim().isEmpty ?? true ? null : name!.trim(),
        PaidByMe() => null,
      };
      final billId = await _db
          .into(_db.bills)
          .insert(
            BillsCompanion.insert(
              paymentId: Value(paymentId),
              payer: Value(d.payer is PaidByMe ? 'me' : 'other'),
              payerName: Value(payerName),
              title: Value(title),
              photoPath: Value(d.photoPath),
              ocrText: Value(d.ocrText),
              subtotalPaise: Value(d.lines.itemsPaise),
              taxPaise: Value(d.lines.taxPaise),
              servicePaise: Value(d.lines.servicePaise),
              totalPaise: d.result.totalPaise,
              instruction: Value(d.instruction?.trim().isEmpty ?? true ? null : d.instruction!.trim()),
              headcount: Value(d.headcount),
              mismatchOpen: Value(d.lines.hasMismatch && !d.mismatchAccepted),
              createdAt: _now(),
            ),
          );
      for (final i in d.lines.items) {
        await _db
            .into(_db.billItems)
            .insert(BillItemsCompanion.insert(billId: billId, name: i.name, qty: Value(i.qty), pricePaise: i.pricePaise));
      }
      for (final r in d.result.rows) {
        await _db
            .into(_db.splitShares)
            .insert(
              SplitSharesCompanion.insert(
                billId: billId,
                label: r.label,
                count: Value(r.count),
                amountEachPaise: r.amountEachPaise,
                isMe: Value(r.isMe),
                basis: Value(r.basis),
              ),
            );
      }
      return billId;
    });
  }

  Future<SavedSplit?> _load(int billId) async {
    final bill = await (_db.select(_db.bills)..where((b) => b.id.equals(billId))).getSingleOrNull();
    if (bill == null) return null;
    final items = await (_db.select(_db.billItems)
          ..where((i) => i.billId.equals(billId))
          ..orderBy([(i) => OrderingTerm.asc(i.id)]))
        .get();
    final shares = await (_db.select(_db.splitShares)
          ..where((s) => s.billId.equals(billId))
          ..orderBy([(s) => OrderingTerm.asc(s.id)]))
        .get();
    final payment = bill.paymentId == null ? null : await _payments.get(bill.paymentId!);
    return SavedSplit(bill: bill, items: items, shares: shares, payment: payment);
  }

  Stream<SavedSplit?> watchBill(int billId) => watchTables(_db, () => _load(billId), _tables);

  Future<int?> billIdForPayment(int paymentId) async {
    final b = await (_db.select(_db.bills)
          ..where((b) => b.paymentId.equals(paymentId))
          ..limit(1))
        .getSingleOrNull();
    return b?.id;
  }

  Stream<int?> watchBillIdForPayment(int paymentId) =>
      watchTables(_db, () => billIdForPayment(paymentId), {_db.bills});

  Future<List<OpenSplit>> open() async {
    final q = _db.select(_db.bills).join([
      innerJoin(_db.payments, _db.payments.id.equalsExp(_db.bills.paymentId)),
    ])
      ..where(_db.payments.deletedAt.isNull() & _db.payments.status.equals(PaymentStatus.confirmed.name))
      ..orderBy([OrderingTerm.desc(_db.payments.paidAt)]);
    final rows = await q.get();
    if (rows.isEmpty) return const [];
    final billIds = rows.map((r) => r.readTable(_db.bills).id).toList();
    final shares = await (_db.select(_db.splitShares)..where((s) => s.billId.isIn(billIds))).get();
    final byBill = groupBy(shares, (SplitShareRow s) => s.billId);

    final out = <OpenSplit>[];
    for (final r in rows) {
      final b = r.readTable(_db.bills);
      final p = r.readTable(_db.payments);
      final list = byBill[b.id] ?? const <SplitShareRow>[];
      if (b.payer == 'me') {
        var owed = 0;
        var people = 0;
        for (final s in list.where((s) => !s.isMe)) {
          final left = (s.count - s.paidCount).clamp(0, s.count);
          owed += left * s.amountEachPaise;
          people += left;
        }
        if (owed > 0) {
          out.add(OpenSplit(billId: b.id, title: b.title ?? p.payeeName, at: p.paidAt, iPaid: true, outstandingPaise: owed, peopleLeft: people));
        }
      } else {
        final mine = list.firstWhereOrNull((s) => s.isMe);
        if (mine != null && mine.paidCount == 0 && mine.amountEachPaise > 0) {
          out.add(
            OpenSplit(
              billId: b.id,
              title: b.title ?? p.payeeName,
              at: p.paidAt,
              iPaid: false,
              outstandingPaise: mine.amountEachPaise,
              peopleLeft: 1,
              payerName: b.payerName,
              myShareId: mine.id,
            ),
          );
        }
      }
    }
    return out;
  }

  Stream<List<OpenSplit>> watchOpen() => watchTables(_db, open, _tables);

  /// Ticks people off: 0..count for a row (the user's own row in a bill they
  /// paid is never owed).
  Future<void> setPaidCount(int shareId, int paid) async {
    final s = await (_db.select(_db.splitShares)..where((x) => x.id.equals(shareId))).getSingle();
    await (_db.update(_db.splitShares)..where((x) => x.id.equals(shareId))).write(
      SplitSharesCompanion(paidCount: Value(paid.clamp(0, s.count))),
    );
  }

  /// "I accept the difference" on a bill whose lines didn't add up.
  Future<void> acceptMismatch(int billId) => (_db.update(_db.bills)..where((b) => b.id.equals(billId))).write(
    const BillsCompanion(mismatchOpen: Value(false)),
  );

  /// Removes a split. A bill the person paid counts in full again; a share
  /// of someone else's bill goes with its payment (soft-deleted, so the
  /// caller can offer undo through the payments repository).
  Future<void> delete(int billId) => _db.transaction(() async {
    final b = await (_db.select(_db.bills)..where((x) => x.id.equals(billId))).getSingleOrNull();
    if (b == null) return;
    final paymentId = b.paymentId;
    await (_db.delete(_db.bills)..where((x) => x.id.equals(billId))).go();
    if (paymentId == null) return;
    if (b.payer == 'me') {
      await (_db.update(_db.payments)..where((p) => p.id.equals(paymentId))).write(
        PaymentsCompanion.custom(mySharePaise: _db.payments.amountPaise, updatedAt: Variable(_now())),
      );
    } else {
      await _payments.softDelete(paymentId);
    }
  });
}
