import 'dart:async';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';

import '../db/database.dart';
import '../domain/budget.dart';
import '../domain/models.dart';
import 'tags_repository.dart';
import 'watch.dart';

/// Everything needed to save or edit a payment.
class PaymentDraft {
  const PaymentDraft({
    required this.payeeName,
    required this.amountPaise,
    required this.method,
    required this.status,
    required this.paidAt,
    this.payeeVpa,
    this.merchantCode,
    this.mySharePaise,
    this.tagIds = const [],
    this.note,
    this.location,
    this.placeLabel,
    this.photoPath,
    this.rawQr,
    this.upiApp,
    this.handoffMethod,
    this.settlesShareId,
    this.importRef,
    this.detailsDismissed = false,
  });

  final String payeeName;
  final String? payeeVpa;
  final String? merchantCode;
  final int amountPaise;

  /// Defaults to [amountPaise].
  final int? mySharePaise;
  final PaymentMethod method;
  final PaymentStatus status;
  final DateTime paidAt;
  final List<int> tagIds;
  final String? note;
  final GeoPoint? location;
  final String? placeLabel;
  final String? photoPath;
  final String? rawQr;
  final String? upiApp;
  final String? handoffMethod;
  final int? settlesShareId;

  /// Set when the payment comes from an imported statement.
  final String? importRef;

  /// Keeps an imported payment out of Pending's "Add details".
  final bool detailsDismissed;
}

/// History filters. Empty filter = everything.
class PaymentFilter {
  const PaymentFilter({
    this.query = '',
    this.tagIds = const {},
    this.payeeKey,
    this.from,
    this.to,
    this.method,
    this.minPaise,
    this.maxPaise,
  });

  final String query;
  final Set<int> tagIds;

  /// Merchant grouping key (see [merchantKey]).
  final String? payeeKey;
  final DateTime? from;

  /// Exclusive.
  final DateTime? to;
  final PaymentMethod? method;
  final int? minPaise;
  final int? maxPaise;

  bool get isEmpty =>
      query.trim().isEmpty &&
      tagIds.isEmpty &&
      payeeKey == null &&
      from == null &&
      to == null &&
      method == null &&
      minPaise == null &&
      maxPaise == null;

  int get activeCount =>
      (tagIds.isNotEmpty ? 1 : 0) +
      (payeeKey != null ? 1 : 0) +
      (from != null || to != null ? 1 : 0) +
      (method != null ? 1 : 0) +
      (minPaise != null || maxPaise != null ? 1 : 0);

  PaymentFilter copyWith({
    String? query,
    Set<int>? tagIds,
    String? Function()? payeeKey,
    DateTime? Function()? from,
    DateTime? Function()? to,
    PaymentMethod? Function()? method,
    int? Function()? minPaise,
    int? Function()? maxPaise,
  }) => PaymentFilter(
    query: query ?? this.query,
    tagIds: tagIds ?? this.tagIds,
    payeeKey: payeeKey != null ? payeeKey() : this.payeeKey,
    from: from != null ? from() : this.from,
    to: to != null ? to() : this.to,
    method: method != null ? method() : this.method,
    minPaise: minPaise != null ? minPaise() : this.minPaise,
    maxPaise: maxPaise != null ? maxPaise() : this.maxPaise,
  );

  @override
  bool operator ==(Object other) =>
      other is PaymentFilter &&
      other.query == query &&
      const SetEquality<int>().equals(other.tagIds, tagIds) &&
      other.payeeKey == payeeKey &&
      other.from == from &&
      other.to == to &&
      other.method == method &&
      other.minPaise == minPaise &&
      other.maxPaise == maxPaise;

  @override
  int get hashCode => Object.hash(
    query,
    const SetEquality<int>().hash(tagIds),
    payeeKey,
    from,
    to,
    method,
    minPaise,
    maxPaise,
  );
}

/// Merchants are grouped by UPI ID, so name variants count as one shop.
/// Cash payees without a UPI ID group by their lower-cased name.
String merchantKey(String? vpa, String name) =>
    vpa != null ? 'vpa:${vpa.toLowerCase()}' : 'name:${name.trim().toLowerCase()}';

class PaymentsRepository {
  PaymentsRepository(this._db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  // ---------------------------------------------------------------- reading

  Stream<T> _watch<T>(Future<T> Function() load, Set<ResultSetImplementation> tables) =>
      watchTables(_db, load, tables);

  late final Set<ResultSetImplementation> _paymentTables = {
    _db.payments,
    _db.paymentTags,
    _db.tags,
    _db.payees,
  };

  Future<Map<int, Tag>> _tagsById() async => {
    for (final r in await _db.select(_db.tags).get()) r.id: tagFromRow(r),
  };

  /// Maps rows to [Payment]s with tags, payee UPI IDs and refund totals.
  Future<List<Payment>> _hydrate(List<PaymentRow> rows) async {
    if (rows.isEmpty) return const [];
    final ids = rows.map((r) => r.id).toList();
    final tags = await _tagsById();
    final links = await (_db.select(_db.paymentTags)
          ..where((pt) => pt.paymentId.isIn(ids))
          ..orderBy([(pt) => OrderingTerm(expression: pt.position)]))
        .get();
    final tagsByPayment = <int, List<Tag>>{};
    for (final l in links) {
      final t = tags[l.tagId];
      if (t != null) tagsByPayment.putIfAbsent(l.paymentId, () => []).add(t);
    }
    final payeeIds = rows.map((r) => r.payeeId).nonNulls.toSet();
    final payees = payeeIds.isEmpty
        ? <int, PayeeRow>{}
        : {
            for (final p in await (_db.select(
              _db.payees,
            )..where((p) => p.id.isIn(payeeIds))).get())
              p.id: p,
          };
    final refundSum = _db.payments.amountPaise.sum();
    final refundRows =
        await (_db.selectOnly(_db.payments)
              ..addColumns([_db.payments.refundOfId, refundSum])
              ..where(
                _db.payments.refundOfId.isIn(ids) &
                    _db.payments.deletedAt.isNull() &
                    _db.payments.status.equals(PaymentStatus.confirmed.name),
              )
              ..groupBy([_db.payments.refundOfId]))
            .get();
    final refunded = {
      for (final r in refundRows)
        r.read(_db.payments.refundOfId)!: r.read(refundSum) ?? 0,
    };
    return [
      for (final r in rows)
        _fromRow(
          r,
          tagsByPayment[r.id] ?? const [],
          payees[r.payeeId]?.vpa,
          refunded[r.id] ?? 0,
        ),
    ];
  }

  Payment _fromRow(PaymentRow r, List<Tag> tags, String? vpa, int refunded) =>
      Payment(
        id: r.id,
        payeeId: r.payeeId,
        payeeName: r.payeeName,
        payeeVpa: vpa,
        amountPaise: r.amountPaise,
        mySharePaise: r.mySharePaise,
        method: PaymentMethod.parse(r.method),
        status: PaymentStatus.parse(r.status),
        paidAt: r.paidAt,
        tags: tags,
        note: r.note,
        location: r.lat != null && r.lng != null ? GeoPoint(r.lat!, r.lng!) : null,
        placeLabel: r.placeLabel,
        photoPath: r.photoPath,
        rawQr: r.rawQr,
        upiApp: r.upiApp,
        refundOfId: r.refundOfId,
        settlesShareId: r.settlesShareId,
        detailsDismissed: r.detailsDismissed,
        refundedPaise: refunded,
        importRef: r.importRef,
        createdAt: r.createdAt,
        updatedAt: r.updatedAt,
      );

  Expression<bool> _live($PaymentsTable p) => p.deletedAt.isNull();

  Future<Payment?> get(int id) async {
    final row = await (_db.select(
      _db.payments,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    return (await _hydrate([row])).single;
  }

  Stream<Payment?> watchPayment(int id) => _watch(() => get(id), _paymentTables);

  /// The latest payments, newest first. Failed payments are left out.
  Stream<List<Payment>> watchRecent({int limit = 5}) => _watch(() async {
    final rows = await (_db.select(_db.payments)
          ..where(
            (p) =>
                _live(p) & p.status.equals(PaymentStatus.failed.name).not(),
          )
          ..orderBy([
            (p) => OrderingTerm.desc(p.paidAt),
            (p) => OrderingTerm.desc(p.id),
          ])
          ..limit(limit))
        .get();
    return _hydrate(rows);
  }, _paymentTables);

  /// History: filtered, newest first.
  Stream<List<Payment>> watchHistory(PaymentFilter f) =>
      _watch(() => history(f), _paymentTables);

  Future<List<Payment>> history(PaymentFilter f) async {
    final q = _db.select(_db.payments)
      ..where((p) {
        Expression<bool> e =
            _live(p) & p.status.equals(PaymentStatus.failed.name).not();
        final text = f.query.trim().toLowerCase();
        if (text.isNotEmpty) {
          final like = '%${_escapeLike(text)}%';
          final payeeMatch = existsQuery(
            _db.select(_db.payees)..where(
              (y) =>
                  y.id.equalsExp(p.payeeId) &
                  y.vpa.lower().like(like, escapeChar: r'\'),
            ),
          );
          e &= p.payeeName.lower().like(like, escapeChar: r'\') |
              p.note.lower().like(like, escapeChar: r'\') |
              p.placeLabel.lower().like(like, escapeChar: r'\') |
              payeeMatch;
        }
        if (f.tagIds.isNotEmpty) {
          e &= existsQuery(
            _db.select(_db.paymentTags)..where(
              (pt) => pt.paymentId.equalsExp(p.id) & pt.tagId.isIn(f.tagIds),
            ),
          );
        }
        if (f.from != null) e &= p.paidAt.isBiggerOrEqualValue(f.from!);
        if (f.to != null) e &= p.paidAt.isSmallerThanValue(f.to!);
        if (f.method != null) e &= p.method.equals(f.method!.name);
        if (f.minPaise != null) {
          e &= p.amountPaise.isBiggerOrEqualValue(f.minPaise!);
        }
        if (f.maxPaise != null) {
          e &= p.amountPaise.isSmallerOrEqualValue(f.maxPaise!);
        }
        return e;
      })
      ..orderBy([
        (p) => OrderingTerm.desc(p.paidAt),
        (p) => OrderingTerm.desc(p.id),
      ]);
    var payments = await _hydrate(await q.get());
    if (f.payeeKey != null) {
      payments = payments
          .where((p) => merchantKey(p.payeeVpa, p.payeeName) == f.payeeKey)
          .toList();
    }
    return payments;
  }

  static String _escapeLike(String s) => s
      .replaceAll(r'\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');

  /// Payments still waiting for an answer to "Did it go through?".
  Future<List<Payment>> unconfirmed() async {
    final rows = await (_db.select(_db.payments)
          ..where(
            (p) => _live(p) & p.status.equals(PaymentStatus.pending.name),
          )
          ..orderBy([(p) => OrderingTerm.desc(p.createdAt)]))
        .get();
    return _hydrate(rows);
  }

  /// Everything in Pending: unconfirmed payments first, then confirmed
  /// payments without a tag.
  Stream<List<PendingItem>> watchPending() => _watch(() async {
    final unconfirmedRows = await (_db.select(_db.payments)
          ..where(
            (p) => _live(p) & p.status.equals(PaymentStatus.pending.name),
          )
          ..orderBy([(p) => OrderingTerm.desc(p.createdAt)]))
        .get();
    final untaggedRows = await (_db.select(_db.payments)
          ..where(
            (p) =>
                _live(p) &
                p.status.equals(PaymentStatus.confirmed.name) &
                p.refundOfId.isNull() &
                p.detailsDismissed.not() &
                notExistsQuery(
                  _db.select(_db.paymentTags)
                    ..where((pt) => pt.paymentId.equalsExp(p.id)),
                ),
          )
          ..orderBy([(p) => OrderingTerm.desc(p.paidAt)]))
        .get();
    final mismatchRows = await (_db.select(_db.bills).join([
      innerJoin(_db.payments, _db.payments.id.equalsExp(_db.bills.paymentId)),
    ])
          ..where(_db.bills.mismatchOpen & _live(_db.payments))
          ..orderBy([OrderingTerm.desc(_db.payments.paidAt)]))
        .get();
    final mismatchPayments = await _hydrate([for (final r in mismatchRows) r.readTable(_db.payments)]);
    return [
      for (final p in await _hydrate(unconfirmedRows)) UnconfirmedPayment(p),
      for (final p in await _hydrate(untaggedRows)) PaymentWithoutTag(p),
      for (var i = 0; i < mismatchRows.length; i++)
        BillMismatch(mismatchPayments[i], mismatchRows[i].readTable(_db.bills).id),
    ];
  }, {..._paymentTables, _db.bills});

  /// The ledger for a budget period: payments made in it, and refunds of
  /// those payments (whenever the refund was recorded).
  Future<SpendLedger> ledger(BudgetPeriod period) async {
    final rows = await (_db.select(_db.payments)
          ..where(
            (p) =>
                _live(p) &
                p.refundOfId.isNull() &
                p.paidAt.isBiggerOrEqualValue(period.start) &
                p.paidAt.isSmallerThanValue(period.end),
          ))
        .get();
    final ids = rows.map((r) => r.id).toList();
    final refundRows = ids.isEmpty
        ? <PaymentRow>[]
        : await (_db.select(
            _db.payments,
          )..where((p) => _live(p) & p.refundOfId.isIn(ids))).get();
    return SpendLedger(
      await _hydrate(rows),
      refunds: await _hydrate(refundRows),
    );
  }

  Stream<SpendLedger> watchLedger(BudgetPeriod period) =>
      _watch(() => ledger(period), _paymentTables);

  /// Confirmed spend in [period] under [tagId] as primary tag, leaving out
  /// [excludePaymentId] (the payment being edited).
  Future<int> spentOnTag(
    int tagId,
    BudgetPeriod period, {
    int? excludePaymentId,
  }) async {
    final l = await ledger(period);
    return l.counted
        .where(
          (e) =>
              e.payment.primaryTag?.id == tagId &&
              e.payment.id != excludePaymentId,
        )
        .fold<int>(0, (s, e) => s + e.netPaise);
  }

  /// Number of confirmed payments ever recorded (for the backup nudge).
  Future<int> confirmedCount() async {
    final c = _db.payments.id.count();
    final r = await (_db.selectOnly(_db.payments)
          ..addColumns([c])
          ..where(
            _db.payments.deletedAt.isNull() &
                _db.payments.status.equals(PaymentStatus.confirmed.name),
          ))
        .getSingle();
    return r.read(c) ?? 0;
  }

  Stream<int> watchConfirmedCount() =>
      _watch(confirmedCount, {_db.payments});

  Future<Payee?> payeeByVpa(String vpa) async {
    final r = await (_db.select(
      _db.payees,
    )..where((p) => p.vpa.equals(vpa.toLowerCase()))).getSingleOrNull();
    return r == null ? null : _payee(r);
  }

  Payee _payee(PayeeRow r) => Payee(
    id: r.id,
    vpa: r.vpa,
    displayName: r.displayName,
    merchantCode: r.merchantCode,
    lastTagId: r.lastTagId,
  );

  /// Payee names for autocomplete when recording a payment by hand.
  Future<List<Payee>> searchPayees(String text, {int limit = 8}) async {
    final like = '%${_escapeLike(text.trim().toLowerCase())}%';
    final rows = await (_db.select(_db.payees)
          ..where(
            (p) =>
                p.displayName.lower().like(like, escapeChar: r'\') |
                p.vpa.lower().like(like, escapeChar: r'\'),
          )
          ..orderBy([(p) => OrderingTerm.desc(p.createdAt)])
          ..limit(limit))
        .get();
    return rows.map(_payee).toList();
  }

  /// A place name used before within [radiusMetres] of [point].
  Future<String?> nearbyPlaceLabel(GeoPoint point, {double radiusMetres = 150}) async {
    final rows = await (_db.select(_db.payments)
          ..where(
            (p) =>
                _live(p) &
                p.placeLabel.isNotNull() &
                p.lat.isNotNull() &
                p.lng.isNotNull(),
          )
          ..orderBy([(p) => OrderingTerm.desc(p.paidAt)])
          ..limit(500))
        .get();
    String? best;
    var bestD = double.infinity;
    for (final r in rows) {
      final d = distanceMetres(point, GeoPoint(r.lat!, r.lng!));
      if (d <= radiusMetres && d < bestD) {
        bestD = d;
        best = r.placeLabel;
      }
    }
    return best;
  }

  // ---------------------------------------------------------------- writing

  Future<int> _upsertPayee(PaymentDraft d, int? primaryTagId) async {
    final now = _now();
    final vpa = d.payeeVpa?.trim().toLowerCase();
    PayeeRow? existing;
    if (vpa != null && vpa.isNotEmpty) {
      existing = await (_db.select(
        _db.payees,
      )..where((p) => p.vpa.equals(vpa))).getSingleOrNull();
    } else {
      existing = await (_db.select(_db.payees)
            ..where(
              (p) =>
                  p.vpa.isNull() &
                  p.displayName.lower().equals(d.payeeName.trim().toLowerCase()),
            )
            ..limit(1))
          .getSingleOrNull();
    }
    if (existing == null) {
      return _db
          .into(_db.payees)
          .insert(
            PayeesCompanion.insert(
              vpa: Value(vpa?.isEmpty ?? true ? null : vpa),
              displayName: d.payeeName.trim(),
              merchantCode: Value(d.merchantCode),
              lastTagId: Value(primaryTagId),
              createdAt: now,
            ),
          );
    }
    await (_db.update(_db.payees)..where((p) => p.id.equals(existing!.id)))
        .write(
          PayeesCompanion(
            displayName: Value(d.payeeName.trim()),
            merchantCode: d.merchantCode == null
                ? const Value.absent()
                : Value(d.merchantCode),
            lastTagId: primaryTagId == null
                ? const Value.absent()
                : Value(primaryTagId),
          ),
        );
    return existing.id;
  }

  Future<void> _writeTags(int paymentId, List<int> tagIds) async {
    await (_db.delete(
      _db.paymentTags,
    )..where((pt) => pt.paymentId.equals(paymentId))).go();
    final unique = tagIds.toSet().toList();
    await _db.batch((b) {
      for (final (i, t) in unique.indexed) {
        b.insert(
          _db.paymentTags,
          PaymentTagsCompanion.insert(paymentId: paymentId, tagId: t, position: i),
        );
      }
    });
  }

  PaymentsCompanion _companion(PaymentDraft d, int payeeId, DateTime now) =>
      PaymentsCompanion(
        payeeId: Value(payeeId),
        payeeName: Value(d.payeeName.trim()),
        amountPaise: Value(d.amountPaise),
        mySharePaise: Value(d.mySharePaise ?? d.amountPaise),
        method: Value(d.method.name),
        status: Value(d.status.name),
        paidAt: Value(d.paidAt),
        note: Value(_blankToNull(d.note)),
        lat: Value(d.location?.lat),
        lng: Value(d.location?.lng),
        placeLabel: Value(_blankToNull(d.placeLabel)),
        photoPath: Value(d.photoPath),
        rawQr: Value(d.rawQr),
        upiApp: Value(d.upiApp),
        handoffMethod: d.handoffMethod == null
            ? const Value.absent()
            : Value(d.handoffMethod),
        settlesShareId: Value(d.settlesShareId),
        updatedAt: Value(now),
      );

  static String? _blankToNull(String? s) =>
      s == null || s.trim().isEmpty ? null : s.trim();

  void _validate(PaymentDraft d) {
    if (d.amountPaise <= 0) throw ArgumentError('Amount must be above zero');
    if (d.payeeName.trim().isEmpty) throw ArgumentError('Payee is required');
    final share = d.mySharePaise;
    if (share != null && (share < 0 || share > d.amountPaise)) {
      throw ArgumentError('Share must be between zero and the amount');
    }
  }

  Future<int> create(PaymentDraft d) {
    _validate(d);
    return _db.transaction(() async {
      final now = _now();
      final payeeId = await _upsertPayee(d, d.tagIds.firstOrNull);
      final id = await _db
          .into(_db.payments)
          .insert(
            _companion(d, payeeId, now).copyWith(
              createdAt: Value(now),
              importRef: Value(d.importRef),
              detailsDismissed: Value(d.detailsDismissed),
            ),
          );
      await _writeTags(id, d.tagIds);
      return id;
    });
  }

  /// Replaces a payment's details. Status is kept unless the draft changes it.
  Future<void> update(int id, PaymentDraft d) {
    _validate(d);
    return _db.transaction(() async {
      final now = _now();
      final payeeId = await _upsertPayee(d, d.tagIds.firstOrNull);
      final old = await (_db.select(_db.payments)..where((p) => p.id.equals(id))).getSingle();
      var c = _companion(d, payeeId, now);
      // The edit form doesn't carry split details: keep the person's share of
      // a split bill (scaled if the amount changed) and any settle link.
      if (d.mySharePaise == null && old.mySharePaise != old.amountPaise && old.amountPaise > 0) {
        c = c.copyWith(
          mySharePaise: Value(
            old.amountPaise == d.amountPaise
                ? old.mySharePaise
                : (old.mySharePaise * d.amountPaise / old.amountPaise).round().clamp(0, d.amountPaise),
          ),
        );
      }
      if (d.settlesShareId == null) c = c.copyWith(settlesShareId: const Value.absent());
      await (_db.update(_db.payments)..where((p) => p.id.equals(id))).write(c);
      await _writeTags(id, d.tagIds);
    });
  }

  Future<void> setTags(int id, List<int> tagIds) => _db.transaction(() async {
    await _writeTags(id, tagIds);
    final row = await (_db.select(
      _db.payments,
    )..where((p) => p.id.equals(id))).getSingle();
    if (row.payeeId != null && tagIds.isNotEmpty) {
      await (_db.update(_db.payees)..where((p) => p.id.equals(row.payeeId!)))
          .write(PayeesCompanion(lastTagId: Value(tagIds.first)));
    }
    await _touch(id);
  });

  Future<void> _touch(int id, [PaymentsCompanion extra = const PaymentsCompanion()]) =>
      (_db.update(_db.payments)..where((p) => p.id.equals(id))).write(
        extra.copyWith(updatedAt: Value(_now())),
      );

  /// "Yes, it went through."
  /// "Yes, it went through". A pay-back marks the split share it settles
  /// as paid.
  Future<void> confirm(int id) => _db.transaction(() async {
    await _touch(id, PaymentsCompanion(status: Value(PaymentStatus.confirmed.name)));
    final row = await (_db.select(_db.payments)..where((p) => p.id.equals(id))).getSingleOrNull();
    final shareId = row?.settlesShareId;
    if (shareId != null) {
      await (_db.update(_db.splitShares)..where((s) => s.id.equals(shareId))).write(
        const SplitSharesCompanion(paidCount: Value(1)),
      );
    }
  });

  /// "No" — kept as failed so the attempt is not lost; hidden from lists.
  Future<void> markFailed(int id) => _touch(
    id,
    PaymentsCompanion(status: Value(PaymentStatus.failed.name)),
  );

  /// Back to waiting for an answer (e.g. "Try again").
  Future<void> markPending(int id, {String? upiApp, String? handoffMethod}) =>
      _touch(
        id,
        PaymentsCompanion(
          status: Value(PaymentStatus.pending.name),
          upiApp: upiApp == null ? const Value.absent() : Value(upiApp),
          handoffMethod: handoffMethod == null
              ? const Value.absent()
              : Value(handoffMethod),
        ),
      );

  /// "No details" from Pending: keeps the payment, clears the reminder.
  Future<void> dismissDetails(int id) =>
      _touch(id, const PaymentsCompanion(detailsDismissed: Value(true)));

  /// Deletes with an undo window: hidden at once, purged later.
  Future<void> softDelete(int id) =>
      _touch(id, PaymentsCompanion(deletedAt: Value(_now())));

  Future<void> undoDelete(int id) =>
      _touch(id, const PaymentsCompanion(deletedAt: Value(null)));

  /// Removes payments deleted before [before] for good. Returns the photo
  /// paths that are no longer referenced, for the caller to delete.
  Future<List<String>> purgeDeleted({required DateTime before}) {
    return _db.transaction(() async {
      final rows = await (_db.select(_db.payments)
            ..where((p) => p.deletedAt.isSmallerThanValue(before)))
          .get();
      if (rows.isEmpty) return const <String>[];
      final ids = rows.map((r) => r.id).toList();
      final refunds = await (_db.select(
        _db.payments,
      )..where((p) => p.refundOfId.isIn(ids))).get();
      await (_db.delete(_db.payments)..where((p) => p.id.isIn(ids))).go();
      return [
        ...rows.map((r) => r.photoPath),
        ...refunds.map((r) => r.photoPath),
      ].nonNulls.toList();
    });
  }

  /// Discards an unconfirmed payment the person says didn't happen.
  /// Returns its photo path, if any, for deletion.
  Future<String?> discard(int id) => _db.transaction(() async {
    final row = await (_db.select(
      _db.payments,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    await (_db.delete(_db.payments)..where((p) => p.id.equals(id))).go();
    return row.photoPath;
  });

  /// Records a refund against [originalId]. The refund can't exceed what's
  /// left to refund.
  Future<int> addRefund({
    required int originalId,
    required int amountPaise,
    required DateTime at,
    String? note,
  }) {
    return _db.transaction(() async {
      final original = await get(originalId);
      if (original == null) throw StateError('Payment not found');
      if (original.isRefund) throw ArgumentError('Cannot refund a refund');
      final left = original.amountPaise - original.refundedPaise;
      if (amountPaise <= 0 || amountPaise > left) {
        throw ArgumentError('Refund must be between ₹0.01 and what is left');
      }
      final now = _now();
      return _db
          .into(_db.payments)
          .insert(
            PaymentsCompanion.insert(
              payeeId: Value(original.payeeId),
              payeeName: original.payeeName,
              amountPaise: amountPaise,
              mySharePaise: amountPaise,
              method: original.method.name,
              status: PaymentStatus.confirmed.name,
              paidAt: at,
              note: Value(_blankToNull(note)),
              refundOfId: Value(originalId),
              createdAt: now,
              updatedAt: now,
            ),
          );
    });
  }

  Future<List<Payment>> refundsOf(int originalId) async {
    final rows = await (_db.select(_db.payments)
          ..where((p) => _live(p) & p.refundOfId.equals(originalId))
          ..orderBy([(p) => OrderingTerm.desc(p.paidAt)]))
        .get();
    return _hydrate(rows);
  }

  Stream<List<Payment>> watchRefundsOf(int originalId) =>
      _watch(() => refundsOf(originalId), _paymentTables);

  // ------------------------------------------------------------- importing

  /// UPI payments, refunds left out, made between [from] and [to]: what a
  /// statement's lines are matched against. Failed ones are included, since
  /// a statement can show that a payment the person marked "No" went through.
  Future<List<Payment>> importCandidates(DateTime from, DateTime to) async {
    final rows = await (_db.select(_db.payments)
          ..where(
            (p) =>
                _live(p) &
                p.refundOfId.isNull() &
                p.method.equals(PaymentMethod.upi.name) &
                p.paidAt.isBiggerOrEqualValue(from) &
                p.paidAt.isSmallerThanValue(to),
          ))
        .get();
    return _hydrate(rows);
  }

  /// Which of [keys] are already on a payment (deleted ones included, so a
  /// line the person deleted after importing stays deleted).
  Future<Set<String>> knownImportRefs(Iterable<String> keys) async {
    final all = keys.toSet().toList();
    final found = <String>{};
    for (var i = 0; i < all.length; i += 500) {
      final chunk = all.sublist(i, math.min(i + 500, all.length));
      final rows = await (_db.selectOnly(_db.payments)
            ..addColumns([_db.payments.importRef])
            ..where(_db.payments.importRef.isIn(chunk)))
          .get();
      found.addAll(rows.map((r) => r.read(_db.payments.importRef)).nonNulls);
    }
    return found;
  }

  /// Payments that came from earlier imports, by import key, among [keys]:
  /// a re-import can correct a date an earlier Bucklog read wrong.
  Future<Map<String, ({int id, DateTime paidAt, int amountPaise})>> importedByRef(Iterable<String> keys) async {
    final all = keys.toSet().toList();
    final found = <String, ({int id, DateTime paidAt, int amountPaise})>{};
    for (var i = 0; i < all.length; i += 500) {
      final chunk = all.sublist(i, math.min(i + 500, all.length));
      final rows = await (_db.select(_db.payments)
            ..where((p) => _live(p) & p.importRef.isIn(chunk) & p.handoffMethod.equals('import')))
          .get();
      for (final r in rows) {
        found[r.importRef!] = (id: r.id, paidAt: r.paidAt, amountPaise: r.amountPaise);
      }
    }
    return found;
  }

  /// The tag last used for this payee, by UPI ID or else by name.
  Future<({String? name, int? tagId})> knownPayee({String? vpa, required String name}) async {
    PayeeRow? row;
    if (vpa != null) {
      row = await (_db.select(_db.payees)..where((p) => p.vpa.equals(vpa.toLowerCase()))).getSingleOrNull();
    }
    row ??= await (_db.select(_db.payees)
          ..where((p) => p.displayName.lower().equals(name.trim().toLowerCase()))
          ..orderBy([(p) => OrderingTerm.desc(p.createdAt)])
          ..limit(1))
        .getSingleOrNull();
    return (name: row?.displayName, tagId: row?.lastTagId);
  }

  /// Applies a reviewed import in one go: new payments, payments the
  /// statement shows went through (confirmed), and payments it shows were
  /// already recorded (only marked, so the line isn't offered again).
  Future<List<int>> applyImport({
    required List<PaymentDraft> create,
    required List<({int id, String ref})> confirm,
    required List<({int id, String ref})> mark,
    List<({int id, DateTime paidAt})> redate = const [],
  }) => _db.transaction(() async {
    final ids = <int>[];
    for (final d in create) {
      ids.add(await this.create(d));
    }
    for (final c in confirm) {
      await this.confirm(c.id);
      await _touch(c.id, PaymentsCompanion(importRef: Value(c.ref)));
    }
    for (final r in redate) {
      await _touch(r.id, PaymentsCompanion(paidAt: Value(r.paidAt)));
    }
    for (final m in mark) {
      await (_db.update(_db.payments)..where((p) => p.id.equals(m.id) & p.importRef.isNull()))
          .write(PaymentsCompanion(importRef: Value(m.ref)));
    }
    return ids;
  });

  /// All live payments for CSV export, oldest first.
  Future<List<Payment>> all() async {
    final rows = await (_db.select(_db.payments)
          ..where((p) => _live(p))
          ..orderBy([(p) => OrderingTerm(expression: p.paidAt)]))
        .get();
    return _hydrate(rows);
  }
}

/// Great-circle distance in metres.
double distanceMetres(GeoPoint a, GeoPoint b) {
  const r = 6371000.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(b.lat - a.lat);
  final dLng = rad(b.lng - a.lng);
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.lat)) * math.cos(rad(b.lat)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * r * math.asin(math.min(1, math.sqrt(h)));
}
