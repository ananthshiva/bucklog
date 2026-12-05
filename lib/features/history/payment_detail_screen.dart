import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/domain/models.dart';
import '../../core/format/dates.dart';
import '../../core/money/money.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/amount_text.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/tag_widgets.dart';
import '../../services/upi/upi_apps.dart';
import '../pay/pay_flow.dart';

/// One payment: photo, amount, details, refunds, and actions.
class PaymentDetailScreen extends ConsumerWidget {
  const PaymentDetailScreen({super.key, required this.paymentId});
  final int paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(paymentProvider(paymentId));
    return async.when(
      loading: () => Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Could not load this payment',
          message: 'Try again in a moment.',
        ),
      ),
      data: (p) {
        if (p == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: Icons.delete_outline_rounded,
              title: 'Payment not found',
              message: 'It may have been deleted.',
            ),
          );
        }
        return _Detail(payment: p);
      },
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.payment});
  final Payment payment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = payment;
    final c = context.colors;
    final refunds = ref.watch(refundsProvider(p.id)).value ?? const [];
    final apps = ref.watch(installedUpiAppsProvider).value ?? const [];
    final appName = p.upiApp == null
        ? null
        : (apps.where((a) => a.package == p.upiApp).firstOrNull?.shortName ??
              knownUpiApps[p.upiApp] ??
              p.upiApp);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: p.photoPath != null ? 300 : null,
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.push(Routes.paymentEdit(p.id)),
              ),
              _MoreMenu(payment: p),
            ],
            flexibleSpace: p.photoPath == null
                ? null
                : FlexibleSpaceBar(
                    background: GestureDetector(
                      onTap: () => _showPhoto(context, p.photoPath!),
                      child: Hero(
                        tag: 'photo-${p.id}',
                        child: Image.file(
                          File(p.photoPath!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => ColoredBox(color: c.sunken),
                        ),
                      ),
                    ),
                  ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Space.page, Space.lg, Space.page, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (p.isPending) _UnconfirmedBanner(payment: p),
                  Row(
                    children: [
                      PayeeAvatar(name: p.payeeName, size: 44),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.isRefund ? 'Refund from ${p.payeeName}' : p.payeeName,
                              style: context.text.titleLarge,
                            ),
                            if (p.payeeVpa != null)
                              Text(
                                p.payeeVpa!,
                                style: context.text.bodySmall?.copyWith(color: c.inkMuted),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.lg),
                  AmountText(
                    p.amountPaise,
                    style: context.text.displayMedium,
                    color: p.isRefund ? c.positive : null,
                    sign: p.isRefund,
                  ),
                  if (p.isSplit)
                    Text(
                      p.method == PaymentMethod.otherPaid
                          ? 'Your share ${formatRupees(p.mySharePaise)} of a bill someone else paid'
                          : 'Your share ${formatRupees(p.mySharePaise)}',
                      style: context.text.titleSmall?.copyWith(color: context.scheme.primary),
                    ),
                  if (p.refundedPaise > 0)
                    Text(
                      '${formatRupees(p.refundedPaise)} refunded',
                      style: context.text.titleSmall?.copyWith(color: c.positive),
                    ),
                  if (p.tags.isNotEmpty) ...[
                    const SizedBox(height: Space.md),
                    Wrap(
                      spacing: Space.sm,
                      runSpacing: Space.sm,
                      children: [for (final t in p.tags) _TagPill(tag: t)],
                    ),
                  ],
                  if (p.note != null) ...[
                    const SizedBox(height: Space.lg),
                    Text(p.note!, style: context.text.bodyLarge),
                  ],
                  const SizedBox(height: Space.xl),
                  SurfaceCard(
                    padding: const EdgeInsets.symmetric(vertical: Space.xs),
                    child: Column(
                      children: [
                        _InfoRow(icon: Icons.event_rounded, label: 'When', value: formatDayTime(p.paidAt)),
                        _InfoRow(
                          icon: Icons.account_balance_wallet_outlined,
                          label: 'Paid by',
                          value: p.method == PaymentMethod.cash
                              ? 'Cash'
                              : appName == null
                              ? 'UPI'
                              : 'UPI · $appName',
                        ),
                        if (p.location != null || p.placeLabel != null)
                          _InfoRow(
                            icon: Icons.place_outlined,
                            label: 'Where',
                            value: p.placeLabel ??
                                '${p.location!.lat.toStringAsFixed(4)}, ${p.location!.lng.toStringAsFixed(4)}',
                          ),
                        if (p.payeeVpa != null)
                          _InfoRow(
                            icon: Icons.alternate_email_rounded,
                            label: 'UPI ID',
                            value: p.payeeVpa!,
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: p.payeeVpa!));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('UPI ID copied')),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                  if (refunds.isNotEmpty) ...[
                    const SizedBox(height: Space.xl),
                    Text('Refunds', style: context.text.titleMedium),
                    const SizedBox(height: Space.sm),
                    SurfaceCard(
                      padding: const EdgeInsets.symmetric(vertical: Space.xs),
                      child: Column(
                        children: [
                          for (final r in refunds)
                            ListTile(
                              leading: Icon(Icons.undo_rounded, color: c.positive),
                              title: AmountText(r.amountPaise, sign: true, color: c.positive),
                              subtitle: Text([formatDayTime(r.paidAt), ?r.note].join(' · ')),
                              trailing: IconButton(
                                tooltip: 'Delete refund',
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () => deleteWithUndo(context, ref, r, popAfter: false),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: Space.xl),
                  if (!p.isRefund && p.isConfirmed)
                    Row(
                      children: [
                        Expanded(
                          child: switch (ref.watch(billIdForPaymentProvider(p.id)).value) {
                            final int billId => FilledButton.tonalIcon(
                              onPressed: () => context.push(Routes.splitBill(billId)),
                              icon: const Icon(Icons.call_split_rounded),
                              label: const Text('View split'),
                            ),
                            _ when p.method == PaymentMethod.otherPaid => const SizedBox.shrink(),
                            _ => OutlinedButton.icon(
                              onPressed: () => context.push(Routes.splitPayment(p.id)),
                              icon: const Icon(Icons.call_split_rounded),
                              label: const Text('Split bill'),
                            ),
                          },
                        ),
                        const SizedBox(width: Space.sm),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: p.refundedPaise >= p.amountPaise || p.method == PaymentMethod.otherPaid
                                ? null
                                : () => showRefundSheet(context, ref, p),
                            icon: const Icon(Icons.undo_rounded),
                            label: const Text('Refund'),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: Space.xxxl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPhoto(BuildContext context, String path) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black,
        pageBuilder: (context, _, _) => GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Hero(
                tag: 'photo-${payment.id}',
                child: InteractiveViewer(child: Image.file(File(path))),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({required this.tag});
  final Tag tag;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(8, 5, 12, 5),
    decoration: BoxDecoration(
      color: Theme.of(context).brightness == Brightness.dark
          ? Color(tag.color).withValues(alpha: 0.22)
          : Color(tag.color).withValues(alpha: 0.13),
      borderRadius: Radii.pill,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TagAvatar(tag: tag, size: 20),
        const SizedBox(width: 4),
        Text(tag.name, style: context.text.labelLarge),
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value, this.onTap});
  final IconData icon;
  final String label, value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(value),
    subtitle: Text(label),
    onTap: onTap,
    trailing: onTap == null ? null : Icon(Icons.copy_rounded, size: 18, color: context.colors.inkFaint),
  );
}

class _UnconfirmedBanner extends ConsumerWidget {
  const _UnconfirmedBanner({required this.payment});
  final Payment payment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return Container(
      margin: const EdgeInsets.only(bottom: Space.lg),
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(color: c.warningSoft, borderRadius: Radii.field),
      child: Row(
        children: [
          Icon(Icons.help_outline_rounded, color: c.warning),
          const SizedBox(width: Space.md),
          Expanded(
            child: Text(
              'Not confirmed yet. It doesn\'t count as spent until you say it went through.',
              style: context.text.bodySmall?.copyWith(color: c.ink),
            ),
          ),
          TextButton(
            onPressed: () => resolveUnconfirmed(context, ref, payment),
            child: const Text('Answer'),
          ),
        ],
      ),
    );
  }
}

class _MoreMenu extends ConsumerWidget {
  const _MoreMenu({required this.payment});
  final Payment payment;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopupMenuButton<String>(
    tooltip: 'More',
    icon: const Icon(Icons.more_vert_rounded),
    onSelected: (v) {
      if (v == 'delete') deleteWithUndo(context, ref, payment, popAfter: true);
    },
    itemBuilder: (context) => [
      PopupMenuItem(
        value: 'delete',
        child: Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: context.colors.danger),
            const SizedBox(width: Space.md),
            Text('Delete', style: TextStyle(color: context.colors.danger)),
          ],
        ),
      ),
    ],
  );
}

/// Deletes with an Undo snack bar. The row is purged later (see bootstrap).
Future<void> deleteWithUndo(
  BuildContext context,
  WidgetRef ref,
  Payment p, {
  required bool popAfter,
}) async {
  final repo = ref.read(paymentsRepoProvider);
  final messenger = ScaffoldMessenger.of(context);
  await repo.softDelete(p.id);
  if (popAfter && context.mounted) context.pop();
  messenger.showSnackBar(
    SnackBar(
      content: Text(p.isRefund ? 'Refund deleted' : 'Payment deleted'),
      duration: const Duration(seconds: 6),
      action: SnackBarAction(label: 'Undo', onPressed: () => repo.undoDelete(p.id)),
    ),
  );
}

/// Records a refund against [p].
Future<void> showRefundSheet(BuildContext context, WidgetRef ref, Payment p) async {
  final left = p.amountPaise - p.refundedPaise;
  final amount = TextEditingController(text: paiseToEditable(left));
  final note = TextEditingController();
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final paise = parseRupeesToPaise(amount.text) ?? 0;
        final valid = paise > 0 && paise <= left;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            Space.xxl,
            0,
            Space.xxl,
            Space.xxl + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Record a refund', style: context.text.headlineSmall),
              const SizedBox(height: Space.xs),
              Text(
                'It comes off ${p.primaryTag?.name ?? 'this payment'}\'s spend for '
                '${formatMonth(p.paidAt)}, when the payment was made.',
                style: context.text.bodyMedium?.copyWith(color: context.colors.inkMuted),
              ),
              const SizedBox(height: Space.lg),
              TextField(
                controller: amount,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Amount refunded',
                  prefixText: '₹',
                  helperText: 'Up to ${formatRupees(left)}',
                  errorText: paise > left ? 'More than what\'s left to refund' : null,
                ),
              ),
              const SizedBox(height: Space.md),
              TextField(
                controller: note,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
              const SizedBox(height: Space.xl),
              FilledButton(
                onPressed: valid ? () => Navigator.pop(context, true) : null,
                child: const Text('Save refund'),
              ),
            ],
          ),
        );
      },
    ),
  );
  if (ok == true) {
    await ref.read(paymentsRepoProvider).addRefund(
      originalId: p.id,
      amountPaise: parseRupeesToPaise(amount.text)!,
      at: ref.read(clockProvider)(),
      note: note.text,
    );
  }
  amount.dispose();
  note.dispose();
}
