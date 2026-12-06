import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/data/split_repository.dart';
import '../../core/db/database.dart';
import '../../core/format/dates.dart';
import '../../core/money/money.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/amount_text.dart';
import '../../core/widgets/common.dart';
import '../pay/payment_screen.dart' show PayBack, openPayWithUpi;
import 'share_split.dart';

/// A saved split: who owes what, ticking people off, and sharing.
class SplitBillScreen extends ConsumerWidget {
  const SplitBillScreen({super.key, required this.billId});
  final int billId;

  Future<void> _delete(BuildContext context, WidgetRef ref, SavedSplit s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this split?'),
        content: Text(
          s.iPaid
              ? 'The whole ${formatRupees(s.bill.totalPaise)} counts as your spending again.'
              : 'Your share of this bill is removed from your spending.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(splitRepoProvider).delete(s.bill.id);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final split = ref.watch(splitBillProvider(billId));
    final myUpi = ref.watch(settingsProvider).value?.myUpiId;
    return split.when(
      loading: () => Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: EmptyState(icon: Icons.error_outline_rounded, title: 'This split couldn\'t be opened', message: '$e'),
      ),
      data: (s) {
        if (s == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(icon: Icons.call_split_rounded, title: 'Split deleted', message: 'This split no longer exists.'),
          );
        }
        return _Body(s: s, myUpi: myUpi, onDelete: () => _delete(context, ref, s), onSetUpi: () => editMyUpiId(context, ref));
      },
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.s, required this.myUpi, required this.onDelete, required this.onSetUpi});
  final SavedSplit s;
  final String? myUpi;
  final VoidCallback onDelete, onSetUpi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final repo = ref.read(splitRepoProvider);
    final me = s.myShare;
    final others = s.shares.where((r) => !r.isMe).toList();
    final owed = others.fold<int>(0, (t, r) => t + (r.count - r.paidCount) * r.amountEachPaise);
    final people = others.fold<int>(0, (t, r) => t + r.count);
    final paidPeople = others.fold<int>(0, (t, r) => t + r.paidCount);
    final payment = s.payment;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.bill.title ?? 'Split'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'delete') onDelete();
              if (v == 'payment' && payment != null) context.push(Routes.payment(payment.id));
              if (v == 'upi') onSetUpi();
            },
            itemBuilder: (_) => [
              if (payment != null) const PopupMenuItem(value: 'payment', child: Text('Open the payment')),
              if (s.iPaid) const PopupMenuItem(value: 'upi', child: Text('Your UPI ID for sharing')),
              const PopupMenuItem(value: 'delete', child: Text('Delete split')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.xxxl),
        children: [
          SurfaceCard(
            color: colors.hero,
            borderColor: Colors.transparent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.iPaid ? 'To collect' : 'Your share',
                  style: context.text.labelLarge?.copyWith(color: colors.onHeroMuted),
                ),
                const SizedBox(height: Space.xs),
                AmountText(
                  s.iPaid ? owed : (me?.amountEachPaise ?? 0),
                  style: context.text.displaySmall,
                  color: colors.onHero,
                ),
                const SizedBox(height: Space.sm),
                Text(
                  [
                    if (s.iPaid) '$paidPeople of $people paid',
                    if (!s.iPaid) s.bill.payerName == null ? 'Paid by someone else' : 'Paid by ${s.bill.payerName}',
                    'Bill ${formatRupees(s.bill.totalPaise)} · ${s.bill.headcount} people',
                    if (payment != null) formatDay(payment.paidAt),
                  ].join(' · '),
                  style: context.text.bodyMedium?.copyWith(color: colors.onHeroMuted),
                ),
                if (s.iPaid && me != null) ...[
                  const SizedBox(height: Space.md),
                  Text(
                    'Your share ${formatRupees(me.amountEachPaise)} is what counts as your spending.',
                    style: context.text.bodySmall?.copyWith(color: colors.onHeroMuted),
                  ),
                ],
              ],
            ),
          ),
          if (s.bill.mismatchOpen) ...[
            const SizedBox(height: Space.md),
            SurfaceCard(
              color: colors.warningSoft,
              borderColor: Colors.transparent,
              child: Row(
                children: [
                  Icon(Icons.error_outline_rounded, color: colors.warning),
                  const SizedBox(width: Space.md),
                  const Expanded(child: Text('The items didn\'t add up to the bill total.')),
                  TextButton(onPressed: () => ref.read(splitRepoProvider).acceptMismatch(s.bill.id), child: const Text('It\'s fine')),
                ],
              ),
            ),
          ],
          if (!s.iPaid && me != null) ...[
            const SizedBox(height: Space.lg),
            _ToPay(s: s, me: me),
          ],
          if (s.iPaid) ...[
            SectionHeader(
              title: 'Who owes you',
              padding: const EdgeInsets.fromLTRB(Space.xs, Space.xl, Space.xs, Space.sm),
              actionLabel: myUpi == null ? 'Add your UPI ID' : null,
              onAction: onSetUpi,
            ),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(vertical: Space.xs),
              child: Column(
                children: [
                  for (final r in others)
                    _ShareRow(
                      row: r,
                      onPaid: (n) => repo.setPaidCount(r.id, n),
                      onShare: (ctx) => shareRow(ctx, s, r, myUpiId: myUpi),
                    ),
                ],
              ),
            ),
          ] else ...[
            const SectionHeader(title: 'The split', padding: EdgeInsets.fromLTRB(Space.xs, Space.xl, Space.xs, Space.sm)),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(vertical: Space.xs),
              child: Column(
                children: [
                  for (final r in s.shares)
                    ListTile(
                      title: Text(r.isMe ? 'You' : r.count > 1 ? '${r.label} (×${r.count})' : r.label),
                      subtitle: r.basis == null ? null : Text(r.basis!),
                      trailing: AmountText(r.amountEachPaise, style: context.text.titleSmall),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: Space.lg),
          Builder(
            builder: (ctx) => OutlinedButton.icon(
              onPressed: () => shareSummary(ctx, s, myUpiId: myUpi),
              icon: const Icon(Icons.ios_share_rounded),
              label: const Text('Share full summary'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            ),
          ),
          if (s.items.isNotEmpty || s.bill.photoPath != null) ...[
            const SizedBox(height: Space.lg),
            SurfaceCard(
              padding: EdgeInsets.zero,
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  title: Text('The bill', style: context.text.titleSmall),
                  subtitle: Text('${s.items.length} items'),
                  shape: const RoundedRectangleBorder(),
                  children: [
                    if (s.bill.photoPath != null && File(s.bill.photoPath!).existsSync())
                      Padding(
                        padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(Radii.md),
                          child: Image.file(File(s.bill.photoPath!), height: 220, width: double.infinity, fit: BoxFit.cover),
                        ),
                      ),
                    for (final i in s.items)
                      ListTile(
                        dense: true,
                        title: Text(i.qty > 1 ? '${i.name} × ${i.qty}' : i.name),
                        trailing: AmountText(i.pricePaise, style: context.text.bodyMedium),
                      ),
                    if (s.bill.taxPaise != 0)
                      ListTile(dense: true, title: const Text('Tax'), trailing: AmountText(s.bill.taxPaise, style: context.text.bodyMedium)),
                    if (s.bill.servicePaise != 0)
                      ListTile(
                        dense: true,
                        title: const Text('Service and other charges'),
                        trailing: AmountText(s.bill.servicePaise, style: context.text.bodyMedium),
                      ),
                    if (s.bill.instruction != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.lg),
                        child: Text('"${s.bill.instruction}"', style: context.text.bodyMedium?.copyWith(color: colors.inkMuted, fontStyle: FontStyle.italic)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({required this.row, required this.onPaid, required this.onShare});
  final SplitShareRow row;
  final ValueChanged<int> onPaid;
  final void Function(BuildContext) onShare;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final single = row.count == 1;
    final done = row.paidCount >= row.count;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.xs, Space.xs, Space.xs, Space.xs),
      child: Row(
        children: [
          if (single)
            Checkbox(value: done, onChanged: (v) => onPaid(v == true ? 1 : 0))
          else
            const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  single ? row.label : '${row.label} (×${row.count})',
                  style: context.text.titleSmall?.copyWith(
                    decoration: done ? TextDecoration.lineThrough : null,
                    color: done ? colors.inkMuted : null,
                  ),
                ),
                if (row.basis != null)
                  Text(row.basis!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall?.copyWith(color: colors.inkMuted)),
                if (!single)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.xs),
                    child: Row(
                      children: [
                        _Tiny(icon: Icons.remove_rounded, onTap: row.paidCount > 0 ? () => onPaid(row.paidCount - 1) : null),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                          child: Text('${row.paidCount} of ${row.count} paid', style: context.text.labelLarge),
                        ),
                        _Tiny(icon: Icons.add_rounded, onTap: row.paidCount < row.count ? () => onPaid(row.paidCount + 1) : null),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: Space.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AmountText(row.amountEachPaise, style: context.text.titleMedium, color: done ? colors.inkMuted : null),
              if (!single) Text('each', style: context.text.bodySmall?.copyWith(color: colors.inkMuted)),
            ],
          ),
          Builder(
            builder: (ctx) => IconButton(
              tooltip: 'Share ${row.label}\'s amount',
              onPressed: () => onShare(ctx),
              icon: const Icon(Icons.ios_share_rounded),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tiny extends StatelessWidget {
  const _Tiny({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 32,
    child: IconButton.filledTonal(padding: EdgeInsets.zero, iconSize: 18, onPressed: onTap, icon: Icon(icon)),
  );
}

class _ToPay extends ConsumerWidget {
  const _ToPay({required this.s, required this.me});
  final SavedSplit s;
  final SplitShareRow me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final settled = me.paidCount > 0;
    final who = s.bill.payerName ?? 'them';
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(settled ? Icons.check_circle_rounded : Icons.schedule_rounded, color: settled ? colors.positive : colors.warning),
              const SizedBox(width: Space.md),
              Expanded(
                child: Text(
                  settled ? 'You\'ve paid $who back' : 'You owe $who ${formatRupees(me.amountEachPaise)}',
                  style: context.text.titleMedium,
                ),
              ),
            ],
          ),
          if (me.basis != null)
            Padding(
              padding: const EdgeInsets.only(left: 36, top: Space.xs),
              child: Text(me.basis!, style: context.text.bodySmall?.copyWith(color: colors.inkMuted)),
            ),
          const SizedBox(height: Space.md),
          if (settled)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => ref.read(splitRepoProvider).setPaidCount(me.id, 0),
                child: const Text('Mark as not paid'),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => ref.read(splitRepoProvider).setPaidCount(me.id, 1),
                    child: const Text('Paid in cash'),
                  ),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: FilledButton(
                    onPressed: () => openPayWithUpi(
                      context,
                      ref,
                      payBack: PayBack(
                        shareId: me.id,
                        amountPaise: me.amountEachPaise,
                        note: 'My share of ${s.bill.title ?? 'the bill'}',
                      ),
                    ),
                    child: const Text('Pay back'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
