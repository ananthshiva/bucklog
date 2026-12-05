import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../core/data/payments_repository.dart';
import '../../core/domain/models.dart';
import '../../core/format/dates.dart';
import '../../core/money/money.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/tag_widgets.dart';
import 'csv_export.dart';
import 'history_screen.dart';

/// The row of filter chips under the search field.
class HistoryFilterBar extends ConsumerWidget {
  const HistoryFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(historyFilterProvider);
    final tags = ref.watch(allTagsProvider).value ?? const <Tag>[];
    final n = ref.read(historyFilterProvider.notifier);

    String tagLabel() {
      if (f.tagIds.isEmpty) return 'Tags';
      final names = tags.where((t) => f.tagIds.contains(t.id)).map((t) => t.name).toList();
      if (names.length == 1) return names.first;
      return '${names.length} tags';
    }

    String dateLabel() {
      if (f.from == null && f.to == null) return 'Date';
      final from = f.from == null ? '…' : formatShortDate(f.from!);
      final to = f.to == null ? '…' : formatShortDate(f.to!.subtract(const Duration(days: 1)));
      return '$from – $to';
    }

    String amountLabel() {
      if (f.minPaise == null && f.maxPaise == null) return 'Amount';
      if (f.maxPaise == null) return '≥ ${formatRupees(f.minPaise!)}';
      if (f.minPaise == null) return '≤ ${formatRupees(f.maxPaise!)}';
      return '${formatRupees(f.minPaise!)}–${formatRupees(f.maxPaise!)}';
    }

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Space.lg),
        children: [
          if (f.payeeKey != null) ...[
            _FilterChip(
              label: f.payeeKey!.split(':').skip(1).join(':'),
              icon: Icons.storefront_rounded,
              active: true,
              onTap: () => n.set(f.copyWith(payeeKey: () => null)),
              onClear: () => n.set(f.copyWith(payeeKey: () => null)),
            ),
            const SizedBox(width: Space.sm),
          ],
          _FilterChip(
            label: tagLabel(),
            icon: Icons.sell_outlined,
            active: f.tagIds.isNotEmpty,
            onTap: () => _pickTags(context, ref, tags, f),
            onClear: () => n.set(f.copyWith(tagIds: {})),
          ),
          const SizedBox(width: Space.sm),
          _FilterChip(
            label: dateLabel(),
            icon: Icons.event_outlined,
            active: f.from != null || f.to != null,
            onTap: () => _pickDates(context, ref, f),
            onClear: () => n.set(f.copyWith(from: () => null, to: () => null)),
          ),
          const SizedBox(width: Space.sm),
          _FilterChip(
            label: switch (f.method) {
              null => 'How paid',
              PaymentMethod.otherPaid => 'Paid by others',
              final m => m.label,
            },
            icon: Icons.account_balance_wallet_outlined,
            active: f.method != null,
            onTap: () => n.set(
              f.copyWith(
                method: () => switch (f.method) {
                  null => PaymentMethod.upi,
                  PaymentMethod.upi => PaymentMethod.cash,
                  PaymentMethod.cash => PaymentMethod.otherPaid,
                  PaymentMethod.otherPaid => null,
                },
              ),
            ),
            onClear: () => n.set(f.copyWith(method: () => null)),
          ),
          const SizedBox(width: Space.sm),
          _FilterChip(
            label: amountLabel(),
            icon: Icons.currency_rupee_rounded,
            active: f.minPaise != null || f.maxPaise != null,
            onTap: () => _pickAmount(context, ref, f),
            onClear: () => n.set(f.copyWith(minPaise: () => null, maxPaise: () => null)),
          ),
          if (f.activeCount > 1) ...[
            const SizedBox(width: Space.sm),
            TextButton(onPressed: n.clear, child: const Text('Clear all')),
          ],
        ],
      ),
    );
  }

  Future<void> _pickTags(BuildContext context, WidgetRef ref, List<Tag> tags, PaymentFilter f) async {
    final selected = {...f.tagIds};
    final result = await showModalBottomSheet<Set<int>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: const EdgeInsets.fromLTRB(Space.xxl, 0, Space.xxl, Space.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Show tags', style: context.text.headlineSmall),
              const SizedBox(height: Space.lg),
              Wrap(
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [
                  for (final t in tags)
                    TagChip(
                      tag: t,
                      selected: selected.contains(t.id),
                      onTap: () => setState(() {
                        selected.contains(t.id) ? selected.remove(t.id) : selected.add(t.id);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: Space.xl),
              FilledButton(
                onPressed: () => Navigator.pop(context, selected),
                child: const Text('Apply'),
              ),
            ],
          ),
        ),
      ),
    );
    if (result != null) {
      ref.read(historyFilterProvider.notifier).set(
        ref.read(historyFilterProvider).copyWith(tagIds: result),
      );
    }
  }

  Future<void> _pickDates(BuildContext context, WidgetRef ref, PaymentFilter f) async {
    final now = ref.read(clockProvider)();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2016),
      lastDate: now,
      initialDateRange: f.from != null && f.to != null
          ? DateTimeRange(start: f.from!, end: f.to!.subtract(const Duration(days: 1)))
          : null,
    );
    if (range == null) return;
    ref.read(historyFilterProvider.notifier).set(
      ref.read(historyFilterProvider).copyWith(
        from: () => dateOnly(range.start),
        to: () => dateOnly(range.end).add(const Duration(days: 1)),
      ),
    );
  }

  Future<void> _pickAmount(BuildContext context, WidgetRef ref, PaymentFilter f) async {
    final min = TextEditingController(text: f.minPaise == null ? '' : paiseToEditable(f.minPaise!));
    final max = TextEditingController(text: f.maxPaise == null ? '' : paiseToEditable(f.maxPaise!));
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Amount'),
        content: Row(
          children: [
            Expanded(
              child: TextField(
                controller: min,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'From', prefixText: '₹'),
              ),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: TextField(
                controller: max,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'To', prefixText: '₹'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Apply')),
        ],
      ),
    );
    if (ok == true) {
      ref.read(historyFilterProvider.notifier).set(
        ref.read(historyFilterProvider).copyWith(
          minPaise: () => parseRupeesToPaise(min.text),
          maxPaise: () => parseRupeesToPaise(max.text),
        ),
      );
    }
    min.dispose();
    max.dispose();
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    required this.onClear,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap, onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = context.scheme;
    return Material(
      color: active ? s.primaryContainer : c.card,
      shape: StadiumBorder(side: BorderSide(color: active ? Colors.transparent : c.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 0, active ? 4 : 14, 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: active ? s.onPrimaryContainer : c.inkMuted),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.text.labelLarge?.copyWith(
                  color: active ? s.onPrimaryContainer : c.ink,
                ),
              ),
              if (active)
                IconButton(
                  tooltip: 'Remove filter',
                  visualDensity: VisualDensity.compact,
                  iconSize: 16,
                  onPressed: onClear,
                  icon: Icon(Icons.close_rounded, color: s.onPrimaryContainer),
                )
              else
                Icon(Icons.expand_more_rounded, size: 18, color: c.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shares every payment as a CSV file through the share sheet.
Future<void> exportCsv(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final payments = await ref.read(paymentsRepoProvider).all();
    if (payments.isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('No payments to export yet')));
      return;
    }
    final dir = await getTemporaryDirectory();
    final stamp = DateFormat('yyyy-MM-dd').format(ref.read(clockProvider)());
    final file = File(p.join(dir.path, 'bucklog-payments-$stamp.csv'));
    await file.writeAsString(paymentsToCsv(payments), flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Bucklog payments',
      ),
    );
  } catch (e) {
    messenger.showSnackBar(const SnackBar(content: Text('Export failed. Try again.')));
  }
}
