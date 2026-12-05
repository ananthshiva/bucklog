import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/data/split_repository.dart';
import '../../../core/format/dates.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/common.dart';

/// Home's To collect / To pay: split money that hasn't moved yet. Hidden
/// when everything is settled.
class SplitsCard extends ConsumerWidget {
  const SplitsCard({super.key, this.maxItems = 3});
  final int maxItems;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = ref.watch(openSplitsProvider).value ?? const <OpenSplit>[];
    if (open.isEmpty) return const SizedBox.shrink();
    final collect = open.where((o) => o.iPaid).fold<int>(0, (s, o) => s + o.outstandingPaise);
    final pay = open.where((o) => !o.iPaid).fold<int>(0, (s, o) => s + o.outstandingPaise);
    final now = ref.watch(clockProvider)();
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: collect > 0 && pay > 0 ? 'To collect and pay' : collect > 0 ? 'To collect' : 'To pay'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: SurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: Space.xs),
            child: Column(
              children: [
                if (collect > 0 && pay > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.sm),
                    child: Row(
                      children: [
                        Expanded(child: _Total(label: 'To collect', paise: collect, color: c.positive)),
                        Expanded(child: _Total(label: 'To pay', paise: pay, color: c.warning)),
                      ],
                    ),
                  ),
                for (final o in open.take(maxItems))
                  ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: o.iPaid ? c.positiveSoft : c.warningSoft, shape: BoxShape.circle),
                      child: Icon(
                        o.iPaid ? Icons.call_received_rounded : Icons.call_made_rounded,
                        size: 20,
                        color: o.iPaid ? c.positive : c.warning,
                      ),
                    ),
                    title: Text(o.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      o.iPaid
                          ? '${o.peopleLeft} ${o.peopleLeft == 1 ? 'person' : 'people'} to pay you · ${formatShortDate(o.at, now: now)}'
                          : 'You owe ${o.payerName ?? 'them'} · ${formatShortDate(o.at, now: now)}',
                    ),
                    trailing: AmountText(o.outstandingPaise, style: context.text.titleMedium, color: o.iPaid ? c.positive : null),
                    onTap: () => context.push(Routes.splitBill(o.billId)),
                  ),
                if (open.length > maxItems)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.sm),
                    child: Text(
                      '${open.length - maxItems} more: ${formatRupees(open.skip(maxItems).fold<int>(0, (s, o) => s + o.outstandingPaise))}',
                      style: context.text.bodySmall?.copyWith(color: c.inkMuted),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.paise, required this.color});
  final String label;
  final int paise;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: context.text.labelMedium?.copyWith(color: context.colors.inkMuted)),
      AmountText(paise, style: context.text.titleLarge, color: color),
    ],
  );
}
