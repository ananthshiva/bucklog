import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/domain/models.dart';
import '../../../core/format/dates.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/common.dart';
import '../../pay/pay_flow.dart';
import '../../pending/tag_quick_sheet.dart';

/// Home's "Needs you" card: unconfirmed payments with inline Yes / No, and
/// payments without a tag. Hidden when nothing is pending.
class PendingCard extends ConsumerWidget {
  const PendingCard({super.key, this.maxItems = 3});
  final int maxItems;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(pendingProvider).value ?? const [];
    if (items.isEmpty) return const SizedBox.shrink();
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Needs you',
          trailing: CountBadge(count: items.length),
          actionLabel: items.length > maxItems ? 'See all' : null,
          onAction: () => context.push(Routes.pending),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: SurfaceCard(
            padding: EdgeInsets.zero,
            borderColor: c.line,
            child: Column(
              children: [
                for (final (i, item) in items.take(maxItems).indexed) ...[
                  if (i > 0) const Divider(indent: Space.lg, endIndent: Space.lg),
                  PendingItemTile(item: item),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class PendingItemTile extends ConsumerWidget {
  const PendingItemTile({super.key, required this.item});
  final PendingItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = item.payment;
    final c = context.colors;
    final now = ref.watch(clockProvider)();
    final (icon, iconColor, iconBg, title) = switch (item) {
      UnconfirmedPayment() => (
        Icons.help_outline_rounded,
        c.warning,
        c.warningSoft,
        'Did ${formatRupees(p.amountPaise)} to ${p.payeeName} go through?',
      ),
      PaymentWithoutTag() => (
        Icons.sell_outlined,
        c.info,
        c.infoSoft,
        'Add details to ${formatRupees(p.amountPaise)} at ${p.payeeName}',
      ),
      BillMismatch() => (
        Icons.receipt_long_outlined,
        c.warning,
        c.warningSoft,
        'Check the bill for ${formatRupees(p.amountPaise)} at ${p.payeeName}',
      ),
    };

    return InkWell(
      onTap: () => _open(context, ref),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.md, Space.md),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    formatDayTime(p.paidAt, now: now),
                    style: context.text.bodySmall?.copyWith(color: c.inkMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.sm),
            switch (item) {
              UnconfirmedPayment() => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _RoundAction(
                    icon: Icons.close_rounded,
                    label: 'No',
                    color: c.inkMuted,
                    background: c.sunken,
                    onTap: () => _open(context, ref),
                  ),
                  const SizedBox(width: Space.sm),
                  _RoundAction(
                    icon: Icons.check_rounded,
                    label: 'Yes, it went through',
                    color: context.scheme.onPrimary,
                    background: context.scheme.primary,
                    onTap: () => _confirm(context, ref),
                  ),
                ],
              ),
              PaymentWithoutTag() || BillMismatch() => Icon(Icons.chevron_right_rounded, color: c.inkFaint),
            },
          ],
        ),
      ),
    );
  }

  Future<void> _confirm(BuildContext context, WidgetRef ref) async {
    final p = item.payment;
    await ref.read(paymentsRepoProvider).confirm(p.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Saved ${formatRupees(p.amountPaise)} to ${p.payeeName}'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => ref.read(paymentsRepoProvider).markPending(p.id),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    switch (item) {
      case UnconfirmedPayment(:final payment):
        await resolveUnconfirmed(context, ref, payment);
      case PaymentWithoutTag(:final payment):
        await showTagQuickSheet(context, ref, payment);
      case BillMismatch(:final billId):
        await context.push(Routes.splitBill(billId));
    }
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color, background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Material(
      color: background,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: color, size: 20, semanticLabel: label),
        ),
      ),
    ),
  );
}
