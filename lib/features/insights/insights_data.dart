import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/data/payments_repository.dart';
import '../../core/domain/budget.dart';
import '../../core/domain/models.dart';
import '../../core/format/dates.dart';

/// The period Insights is showing; starts at the current one.
class InsightsPeriodNotifier extends Notifier<BudgetPeriod> {
  @override
  BudgetPeriod build() => ref.watch(currentPeriodProvider);

  void previous() => state = state.previous;
  void next() {
    if (state.end.isAfter(ref.read(clockProvider)())) return;
    state = state.next;
  }
}

final insightsPeriodProvider = NotifierProvider<InsightsPeriodNotifier, BudgetPeriod>(
  InsightsPeriodNotifier.new,
);

class TagSpend {
  const TagSpend(this.tag, this.spentPaise, this.previousPaise, this.count);

  /// Null = untagged.
  final Tag? tag;
  final int spentPaise;
  final int previousPaise;
  final int count;

  /// Change from the previous period, or null when there was no spend then.
  double? get change => previousPaise == 0 ? null : (spentPaise - previousPaise) / previousPaise;
}

class MerchantSpend {
  const MerchantSpend(this.key, this.name, this.vpa, this.spentPaise, this.visits, this.primaryTag);
  final String key;
  final String name;
  final String? vpa;
  final int spentPaise;
  final int visits;
  final Tag? primaryTag;
}

class InsightsData {
  InsightsData({required this.period, required this.current, required this.previous, required this.history});

  final BudgetPeriod period;
  final SpendLedger current;
  final SpendLedger previous;

  /// Totals for the last six periods, oldest first (including [period]).
  final List<(BudgetPeriod, int)> history;

  late final List<TagSpend> byTag = () {
    final prev = previous.byTag();
    final counts = <int?, int>{};
    final tags = <int?, Tag?>{};
    for (final e in current.counted) {
      final t = e.payment.primaryTag;
      counts[t?.id] = (counts[t?.id] ?? 0) + 1;
      tags[t?.id] = t;
    }
    final now = current.byTag();
    return [
      for (final e in now.entries)
        if (e.value > 0) TagSpend(tags[e.key], e.value, prev[e.key] ?? 0, counts[e.key] ?? 0),
    ]..sort((a, b) => b.spentPaise.compareTo(a.spentPaise));
  }();

  late final List<MerchantSpend> byMerchant = () {
    final groups = groupBy(current.counted, (e) => merchantKey(e.payment.payeeVpa, e.payment.payeeName));
    return [
      for (final g in groups.entries)
        MerchantSpend(
          g.key,
          // Most recent name wins for display.
          g.value.map((e) => e.payment).sortedBy((p) => p.paidAt).last.payeeName,
          g.value.first.payment.payeeVpa,
          g.value.fold(0, (s, e) => s + e.netPaise),
          g.value.length,
          g.value.map((e) => e.payment.primaryTag).nonNulls.firstOrNull,
        ),
    ];
  }();

  /// Spend per day of the period.
  late final Map<DateTime, int> byDay = () {
    final m = <DateTime, int>{};
    for (final e in current.counted) {
      final d = dateOnly(e.payment.paidAt);
      m[d] = (m[d] ?? 0) + e.netPaise;
    }
    return m;
  }();

  /// Confirmed payments with a location, for the map.
  late final List<Payment> located = [
    for (final e in current.counted)
      if (e.payment.location != null) e.payment,
  ];
}

final insightsProvider = FutureProvider<InsightsData>((ref) async {
  final period = ref.watch(insightsPeriodProvider);
  final repo = ref.watch(paymentsRepoProvider);
  // Recompute when payments change.
  ref.watch(ledgerProvider(period));
  final periods = <BudgetPeriod>[period];
  for (var i = 0; i < 5; i++) {
    periods.insert(0, periods.first.previous);
  }
  final ledgers = [for (final p in periods) await repo.ledger(p)];
  return InsightsData(
    period: period,
    current: ledgers.last,
    previous: ledgers[ledgers.length - 2],
    history: [for (final (i, p) in periods.indexed) (p, ledgers[i].totalPaise)],
  );
});
