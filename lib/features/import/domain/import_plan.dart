/// Decides what each statement line becomes: a new expense, the answer to a
/// payment still waiting in Pending, or nothing because it is already in
/// Bucklog. Plain Dart, so the rules are tested without a database.
library;

import '../../../core/domain/models.dart';
import 'statement.dart';

enum ImportKind {
  /// Not in Bucklog: added as a new expense.
  add,

  /// A Pay with UPI payment still waiting for "Did it go through?" (or one
  /// marked "No"): the statement says it went through, so it is confirmed.
  confirm,

  /// The same amount was recorded around the same time: almost surely this
  /// payment. Left out unless the person ticks it.
  recorded,

  /// The same amount was recorded the same day, but not close in time.
  /// Left out unless the person ticks it.
  maybeRecorded,
}

class ImportItem {
  ImportItem(this.entry, this.kind, {this.match}) : selected = kind == ImportKind.add || kind == ImportKind.confirm;

  final StatementEntry entry;
  final ImportKind kind;

  /// The Bucklog payment this line matched, for every kind but [ImportKind.add].
  final Payment? match;

  /// Ticked on the review screen. A ticked [recorded] or [maybeRecorded] line
  /// is added as a new expense.
  bool selected;
}

class ImportPlan {
  const ImportPlan({
    required this.items,
    required this.alreadyImported,
    required this.received,
    required this.notCompleted,
  });

  /// Expenses to review, newest first.
  final List<ImportItem> items;

  /// Lines skipped because they were imported before.
  final int alreadyImported;

  /// Money received (credits, refunds, cashback): never expenses.
  final int received;

  /// Failed or pending payments in the statement.
  final int notCompleted;

  Iterable<ImportItem> get selected => items.where((i) => i.selected);
}

/// How far apart a statement's time and Bucklog's time can be and still be
/// the same payment. Bucklog saves a Pay with UPI payment before the UPI app
/// opens, so the statement's time is a little later.
const closeMatch = Duration(minutes: 45);

/// [existing] holds Bucklog's UPI payments around the statement's dates;
/// [knownRefs] the import keys already on payments.
ImportPlan planImport(
  ParsedStatement statement, {
  required List<Payment> existing,
  required Set<String> knownRefs,
}) {
  var received = 0, notCompleted = 0, already = 0;
  final seen = <String>{...knownRefs};
  final lines = <StatementEntry>[];
  for (final e in statement.entries) {
    if (e.direction == EntryDirection.credit) {
      received++;
    } else if (e.status != EntryStatus.completed) {
      notCompleted++;
    } else if (!seen.add(e.importKey)) {
      already++;
    } else {
      lines.add(e);
    }
  }
  lines.sort((a, b) => a.at.compareTo(b.at));

  final open = existing.where((p) => p.importRef == null && !p.isRefund).toList();
  final claimed = <int>{};
  final items = <ImportItem>[];

  bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
  Duration gap(StatementEntry e, Payment p) => e.at.difference(p.paidAt).abs();

  // Pending first (they need the answer), then recorded payments, then failed.
  int rank(Payment p) => switch (p.status) {
    PaymentStatus.pending => 0,
    PaymentStatus.confirmed => 1,
    PaymentStatus.failed => 2,
  };

  for (final e in lines) {
    final same = open.where((p) => !claimed.contains(p.id) && p.amountPaise == e.amountPaise).toList();
    bool close(Payment p) => e.hasTime ? gap(e, p) <= closeMatch : sameDay(e.at, p.paidAt);
    // A payment left waiting can be answered hours later, so the same day is
    // close enough for one still pending.
    bool closeEnough(Payment p) => close(p) || (p.isPending && (sameDay(e.at, p.paidAt) || gap(e, p) <= const Duration(hours: 12)));

    final strong = same.where(closeEnough).toList()
      ..sort((a, b) {
        final r = rank(a).compareTo(rank(b));
        return r != 0 ? r : gap(e, a).compareTo(gap(e, b));
      });
    if (strong.isNotEmpty) {
      final p = strong.first;
      claimed.add(p.id);
      items.add(ImportItem(e, p.isConfirmed ? ImportKind.recorded : ImportKind.confirm, match: p));
      continue;
    }
    final weak = same.where((p) => p.isConfirmed && sameDay(e.at, p.paidAt)).toList()
      ..sort((a, b) => gap(e, a).compareTo(gap(e, b)));
    if (weak.isNotEmpty) {
      claimed.add(weak.first.id);
      items.add(ImportItem(e, ImportKind.maybeRecorded, match: weak.first));
      continue;
    }
    items.add(ImportItem(e, ImportKind.add));
  }

  return ImportPlan(
    items: items.reversed.toList(),
    alreadyImported: already,
    received: received,
    notCompleted: notCompleted,
  );
}
