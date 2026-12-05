import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/domain/budget.dart';
import '../../core/format/dates.dart';
import '../../core/money/money.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/amount_text.dart';
import '../../core/widgets/budget_bar.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/payment_tile.dart';
import '../../core/widgets/tag_widgets.dart';
import 'widgets/backup_nudge.dart';
import 'widgets/pending_card.dart';
import 'widgets/splits_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentPaymentsProvider);
    final now = ref.watch(clockProvider)();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _TopBar()),
            const SliverToBoxAdapter(child: _MonthHero()),
            const SliverToBoxAdapter(child: _QuickActions()),
            const SliverToBoxAdapter(child: PendingCard()),
            const SliverToBoxAdapter(child: BackupNudge()),
            const SliverToBoxAdapter(child: _BudgetsCard()),
            const SliverToBoxAdapter(child: SplitsCard()),
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Recent',
                actionLabel: 'See all',
                onAction: () => context.go(Routes.history),
              ),
            ),
            SliverToBoxAdapter(
              child: recent.when(
                data: (list) => list.isEmpty
                    ? const _FirstRun()
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                        child: SurfaceCard(
                          padding: const EdgeInsets.symmetric(vertical: Space.xs),
                          child: Column(
                            children: [
                              for (final p in list)
                                PaymentTile(
                                  payment: p,
                                  showDate: true,
                                  now: now,
                                  onTap: () => context.push(Routes.payment(p.id)),
                                ),
                            ],
                          ),
                        ),
                      ),
                loading: () => const SizedBox(height: 120),
                error: (e, _) => _LoadError(error: e),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: Space.xxxl)),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.page, Space.md, Space.sm, Space.sm),
      child: Row(
        children: [
          const BucklogWordmark(),
          const Spacer(),
          IconButton(
            tooltip: 'Search payments',
            onPressed: () => context.go(Routes.historySearch),
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
    );
  }
}

/// The app's wordmark: a small ledger glyph and "bucklog".
class BucklogWordmark extends StatelessWidget {
  const BucklogWordmark({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = context.scheme;
    return Semantics(
      label: 'Bucklog',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size + 6,
            height: size + 6,
            decoration: BoxDecoration(
              color: s.primary,
              borderRadius: BorderRadius.circular((size + 6) * 0.3),
            ),
            alignment: Alignment.center,
            child: Text(
              '₹',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontWeight: FontWeight.w800,
                fontSize: size * 0.8,
                color: s.onPrimary,
                height: 1,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'bucklog',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontWeight: FontWeight.w800,
              fontSize: size,
              letterSpacing: -0.6,
              color: context.colors.ink,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Spent in December": total (own share only) against the sum of budgets.
class _MonthHero extends ConsumerWidget {
  const _MonthHero();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(currentPeriodProvider);
    final now = ref.watch(clockProvider)();
    final ledger = ref.watch(ledgerProvider(period)).value;
    final budgets = ref.watch(currentBudgetsProvider).value ?? const [];
    final c = context.colors;
    final spent = ledger?.totalPaise ?? 0;
    final budgeted = budgets.fold<int>(0, (s, b) => s + b.limitPaise);
    final budgetedSpent = budgets.fold<int>(0, (s, b) => s + b.spentPaise);
    final daysLeft = period.daysLeft(now);
    final label = formatPeriod(period.start, period.end, now: now);

    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl, Space.xl, Space.xl),
        decoration: BoxDecoration(
          color: c.hero,
          borderRadius: BorderRadius.circular(Radii.xl),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c.hero, Color.lerp(c.hero, Colors.black, 0.25)!],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Spent in $label',
              style: context.text.labelLarge?.copyWith(color: c.onHeroMuted),
            ),
            const SizedBox(height: Space.xs),
            AmountText(
              spent,
              style: context.text.displayMedium,
              color: c.onHero,
              semanticsPrefix: 'Spent in $label: ',
            ),
            const SizedBox(height: Space.md),
            if (budgeted > 0) ...[
              BudgetBar(
                spentPaise: budgetedSpent,
                limitPaise: budgeted,
                height: 6,
                color: Palette.green300,
                trackColor: Colors.white.withValues(alpha: 0.16),
              ),
              const SizedBox(height: Space.sm),
              Text(
                '${formatRupees(budgetedSpent)} of ${formatRupees(budgeted)} budgeted'
                ' · $daysLeft ${daysLeft == 1 ? 'day' : 'days'} left',
                style: context.text.bodySmall?.copyWith(color: c.onHeroMuted),
              ),
            ] else
              Text(
                '$daysLeft ${daysLeft == 1 ? 'day' : 'days'} left in this period',
                style: context.text.bodySmall?.copyWith(color: c.onHeroMuted),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 0),
      child: Row(
        children: [
          Expanded(
            child: _ActionTile(
              icon: Icons.add_rounded,
              label: 'Add payment',
              onTap: () => context.push(Routes.record),
            ),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: _ActionTile(
              icon: Icons.call_split_rounded,
              label: 'Split a bill',
              onTap: () => context.push(Routes.splitNew),
            ),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: _ActionTile(
              icon: Icons.photo_library_outlined,
              label: 'Scan photo',
              onTap: () => context.push(Routes.scanGallery),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: Space.md, horizontal: Space.sm),
      child: Column(
        children: [
          Icon(icon, color: context.scheme.primary, size: 24),
          const SizedBox(height: 6),
          Text(
            label,
            style: context.text.labelMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _BudgetsCard extends ConsumerWidget {
  const _BudgetsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(currentBudgetsProvider).value;
    if (budgets == null) return const SizedBox.shrink();
    final sorted = [...budgets]
      ..sort((a, b) => (b.spentPaise / b.limitPaise).compareTo(a.spentPaise / a.limitPaise));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Budgets',
          actionLabel: budgets.isEmpty ? null : 'Edit',
          onAction: () => context.push(Routes.budgets),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: budgets.isEmpty
              ? SurfaceCard(
                  onTap: () => context.push(Routes.budgets),
                  child: Row(
                    children: [
                      Icon(Icons.savings_outlined, color: context.scheme.primary),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Text(
                          'Set monthly limits per tag and get a heads-up before you overspend.',
                          style: context.text.bodyMedium,
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                )
              : SurfaceCard(
                  padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.sm),
                  child: Column(
                    children: [
                      for (final b in sorted.take(5))
                        _BudgetRow(
                          budget: b,
                          onTap: () => context.push(Routes.historyForTag(b.tag.id)),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({required this.budget, required this.onTap});
  final TagBudget budget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = budget;
    final c = context.colors;
    final left = b.limitPaise - b.spentPaise;
    final status = switch (b.level) {
      BudgetLevel.over => ('${formatRupees(-left)} over', c.danger),
      BudgetLevel.warning => ('${formatRupees(left)} left', c.warning),
      BudgetLevel.ok => ('${formatRupees(left)} left', c.inkMuted),
    };
    return InkWell(
      onTap: onTap,
      borderRadius: Radii.field,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.sm + 2),
        child: Row(
          children: [
            TagAvatar(tag: b.tag, size: 36),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(b.tag.name, style: context.text.titleSmall),
                      ),
                      Text(
                        status.$1,
                        style: context.text.labelMedium?.copyWith(color: status.$2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  BudgetBar(
                    spentPaise: b.spentPaise,
                    limitPaise: b.limitPaise,
                    height: 6,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${formatRupees(b.spentPaise)} of ${formatRupees(b.limitPaise)}',
                    style: context.text.bodySmall?.copyWith(color: c.inkMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FirstRun extends StatelessWidget {
  const _FirstRun();

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.qr_code_scanner_rounded,
      title: 'Your first payment starts here',
      message:
          'Scan a UPI QR, pay in your own UPI app, and Bucklog remembers what it was for.',
      action: FilledButton.icon(
        onPressed: () => context.push(Routes.scan),
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: const Text('Scan a QR'),
      ),
      compact: true,
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error});
  final Object error;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.error_outline_rounded,
    title: 'Something went wrong',
    message: 'Your payments could not be loaded. Try closing and reopening Bucklog.',
    compact: true,
  );
}
