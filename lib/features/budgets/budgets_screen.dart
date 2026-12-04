import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/domain/budget.dart';
import '../../core/domain/models.dart';
import '../../core/format/dates.dart';
import '../../core/money/money.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/amount_text.dart';
import '../../core/widgets/budget_bar.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/tag_widgets.dart';
import 'tag_editor_sheet.dart';

/// Tags and their monthly budgets: spend this period, limit, and editing.
class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tags = ref.watch(allTagsProvider).value;
    final period = ref.watch(currentPeriodProvider);
    final ledger = ref.watch(ledgerProvider(period)).value;
    final now = ref.watch(clockProvider)();
    final byTag = ledger?.byTag() ?? const <int?, int>{};
    final c = context.colors;

    final active = tags?.where((t) => !t.archived).toList() ?? const <Tag>[];
    final archived = tags?.where((t) => t.archived).toList() ?? const <Tag>[];
    final budgeted = active.where((t) => t.hasBudget).fold<int>(0, (s, t) => s + t.monthlyLimitPaise!);

    return Scaffold(
      appBar: AppBar(title: const Text('Tags & budgets')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTagEditor(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New tag'),
      ),
      body: tags == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.sm),
                  child: Text(
                    budgeted > 0
                        ? '${formatRupees(budgeted)} a month across ${active.where((t) => t.hasBudget).length} tags · '
                              '${formatPeriod(period.start, period.end, now: now)}'
                        : 'Give a tag a monthly limit to get a warning before a payment takes it over.',
                    style: context.text.bodyMedium?.copyWith(color: c.inkMuted),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                  child: SurfaceCard(
                    padding: const EdgeInsets.symmetric(vertical: Space.xs),
                    child: ReorderableListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      buildDefaultDragHandles: false,
                      onReorderItem: (from, to) {
                        final ids = active.map((t) => t.id).toList();
                        ids.insert(to, ids.removeAt(from));
                        ref.read(tagsRepoProvider).reorder([...ids, ...archived.map((t) => t.id)]);
                      },
                      children: [
                        for (final (i, t) in active.indexed)
                          _TagBudgetRow(
                            key: ValueKey(t.id),
                            index: i,
                            tag: t,
                            spentPaise: byTag[t.id] ?? 0,
                            onTap: () => showTagEditor(context, ref, tag: t),
                          ),
                      ],
                    ),
                  ),
                ),
                if (archived.isNotEmpty) ...[
                  const SectionHeader(title: 'Archived'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                    child: SurfaceCard(
                      padding: const EdgeInsets.symmetric(vertical: Space.xs),
                      child: Column(
                        children: [
                          for (final t in archived)
                            ListTile(
                              leading: TagAvatar(tag: t, size: 36),
                              title: Text(t.name),
                              subtitle: const Text('Hidden from new payments'),
                              trailing: TextButton(
                                onPressed: () => ref.read(tagsRepoProvider).setArchived(t.id, false),
                                child: const Text('Restore'),
                              ),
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

class _TagBudgetRow extends StatelessWidget {
  const _TagBudgetRow({
    super.key,
    required this.index,
    required this.tag,
    required this.spentPaise,
    required this.onTap,
  });

  final int index;
  final Tag tag;
  final int spentPaise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final limit = tag.monthlyLimitPaise;
    final level = budgetLevel(spentPaise: spentPaise, limitPaise: limit);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.xs, Space.md),
          child: Row(
            children: [
              TagAvatar(tag: tag, size: 40),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(tag.name, style: context.text.titleSmall)),
                        if (limit != null)
                          AmountText(limit, style: context.text.titleSmall)
                        else
                          Text(
                            'No limit',
                            style: context.text.labelMedium?.copyWith(color: c.inkFaint),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (limit != null) ...[
                      BudgetBar(spentPaise: spentPaise, limitPaise: limit, height: 6),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      limit == null
                          ? '${formatRupees(spentPaise)} spent this period'
                          : level == BudgetLevel.over
                          ? '${formatRupees(spentPaise)} spent · ${formatRupees(spentPaise - limit)} over'
                          : '${formatRupees(spentPaise)} spent · ${formatRupees(limit - spentPaise)} left',
                      style: context.text.bodySmall?.copyWith(
                        color: switch (level) {
                          BudgetLevel.over => c.danger,
                          BudgetLevel.warning => c.warning,
                          BudgetLevel.ok => c.inkMuted,
                        },
                      ),
                    ),
                  ],
                ),
              ),
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.all(Space.md),
                  child: Icon(Icons.drag_indicator_rounded, color: c.inkFaint),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
