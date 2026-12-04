/// Budget periods and spend maths. Plain Dart so every rule is unit tested.
library;

import 'models.dart';

/// A budget period: [start] inclusive, [end] exclusive, in local time.
class BudgetPeriod {
  const BudgetPeriod(this.start, this.end);

  final DateTime start;
  final DateTime end;

  /// The period containing [at], for periods that start on [startDay]
  /// (1–28) of each month. Day 1 gives calendar months.
  factory BudgetPeriod.containing(DateTime at, {int startDay = 1}) {
    assert(startDay >= 1 && startDay <= 28);
    final day = startDay.clamp(1, 28);
    var start = DateTime(at.year, at.month, day);
    if (at.isBefore(start)) start = DateTime(at.year, at.month - 1, day);
    return BudgetPeriod(start, DateTime(start.year, start.month + 1, day));
  }

  BudgetPeriod get previous {
    final day = start.day;
    final s = DateTime(start.year, start.month - 1, day);
    return BudgetPeriod(s, start);
  }

  BudgetPeriod get next =>
      BudgetPeriod(end, DateTime(end.year, end.month + 1, end.day));

  bool contains(DateTime t) => !t.isBefore(start) && t.isBefore(end);

  int get totalDays => end.difference(start).inDays;

  /// Whole days left including today, for [now] inside the period.
  int daysLeft(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return end.difference(today).inDays.clamp(0, totalDays);
  }

  @override
  bool operator ==(Object other) =>
      other is BudgetPeriod && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'BudgetPeriod($start – $end)';
}

/// How close a tag is to its limit.
enum BudgetLevel {
  /// No limit set, or under 80%.
  ok,

  /// 80% of the limit or more.
  warning,

  /// Over the limit.
  over,
}

BudgetLevel budgetLevel({required int spentPaise, required int? limitPaise}) {
  if (limitPaise == null || limitPaise <= 0) return BudgetLevel.ok;
  if (spentPaise > limitPaise) return BudgetLevel.over;
  if (spentPaise * 10 >= limitPaise * 8) return BudgetLevel.warning;
  return BudgetLevel.ok;
}

/// What the payment screen says under the tags before the person pays.
class BudgetWarning {
  const BudgetWarning({
    required this.tag,
    required this.level,
    required this.spentAfterPaise,
    required this.limitPaise,
  });

  final Tag tag;
  final BudgetLevel level;
  final int spentAfterPaise;
  final int limitPaise;

  int get remainingAfterPaise => limitPaise - spentAfterPaise;
}

/// Amber at 80% of the limit including this payment, red when it goes over.
/// Information only; it never blocks Pay.
BudgetWarning? warningFor({
  required Tag? primaryTag,
  required int spentSoFarPaise,
  required int amountPaise,
}) {
  if (primaryTag == null || !primaryTag.hasBudget) return null;
  final after = spentSoFarPaise + amountPaise;
  final level = budgetLevel(
    spentPaise: after,
    limitPaise: primaryTag.monthlyLimitPaise,
  );
  if (level == BudgetLevel.ok) return null;
  return BudgetWarning(
    tag: primaryTag,
    level: level,
    spentAfterPaise: after,
    limitPaise: primaryTag.monthlyLimitPaise!,
  );
}

/// The spend that counts for budgets and analysis, from payments and the
/// refunds against them:
///
/// * only confirmed payments count, and only the person's own share;
/// * pay-backs that settle a split share are left out (the share was counted);
/// * a refund reduces the spend of its original payment, in the original's
///   period and under the original's tag.
class SpendLedger {
  SpendLedger(this.payments, {this.refunds = const []});

  /// Payments in the period (refund rows are ignored here).
  final List<Payment> payments;

  /// Refunds whose original payment is among [payments].
  final List<Payment> refunds;

  late final Map<int, int> _refundByOriginal = () {
    final m = <int, int>{};
    for (final r in refunds) {
      if (r.status != PaymentStatus.confirmed || r.refundOfId == null) continue;
      m[r.refundOfId!] = (m[r.refundOfId!] ?? 0) + r.amountPaise;
    }
    return m;
  }();

  /// Payments that count, with their net share.
  late final List<({Payment payment, int netPaise})> counted = [
    for (final p in payments)
      if (p.isConfirmed && !p.isRefund && p.settlesShareId == null)
        (payment: p, netPaise: _net(p)),
  ];

  int _net(Payment p) {
    final refunded = _refundByOriginal[p.id] ?? 0;
    if (refunded == 0) return p.mySharePaise;
    // Refunds come off the person's share in proportion to it, so a refund
    // on a split bill doesn't remove more than the person paid for.
    final share = p.amountPaise == 0
        ? 0
        : (refunded * p.mySharePaise / p.amountPaise).round();
    return (p.mySharePaise - share).clamp(0, p.mySharePaise);
  }

  int get totalPaise => counted.fold(0, (s, e) => s + e.netPaise);

  /// Spend per primary tag id; untagged spend is under key null.
  Map<int?, int> byTag() {
    final m = <int?, int>{};
    for (final e in counted) {
      final k = e.payment.primaryTag?.id;
      m[k] = (m[k] ?? 0) + e.netPaise;
    }
    return m;
  }

  int spentOnTag(int tagId) => byTag()[tagId] ?? 0;
}
