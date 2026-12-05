import 'dart:developer' as dev;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/money/money.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/amount_text.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/tag_widgets.dart';
import 'domain/split_math.dart';
import 'split_controller.dart';
import 'widgets/split_sheets.dart';

/// Step 4: who paid, how many people, each person's amount, who had what.
class SplitReview extends ConsumerStatefulWidget {
  const SplitReview({super.key, required this.c, required this.onSaved});
  final SplitController c;
  final VoidCallback onSaved;

  @override
  ConsumerState<SplitReview> createState() => _SplitReviewState();
}

class _SplitReviewState extends ConsumerState<SplitReview> {
  bool _saving = false;
  late final _payerName = TextEditingController(text: widget.c.payerName);

  @override
  void dispose() {
    _payerName.dispose();
    super.dispose();
  }

  Future<void> _save(SplitResult result) async {
    setState(() => _saving = true);
    try {
      final id = await ref.read(splitRepoProvider).save(widget.c.draft(result));
      widget.onSaved();
      HapticFeedback.mediumImpact();
      if (mounted) context.pushReplacement(Routes.splitBill(id));
    } catch (e, st) {
      dev.log('Saving the split failed', error: e, stackTrace: st, name: 'bucklog.split');
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('The split couldn\'t be saved. Try again.')));
      }
    }
  }

  Future<void> _personMenu(SplitPerson p) async {
    final c = widget.c;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.edit_outlined), title: Text('Rename ${p.label}'), onTap: () => Navigator.pop(context, 'rename')),
            ListTile(
              leading: const Icon(Icons.group_remove_outlined),
              title: Text('Move ${p.label} to everyone else'),
              onTap: () => Navigator.pop(context, 'remove'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'rename':
        final name = await showNameSheet(context, title: 'Rename', initial: p.label, validate: (s) => _check(s, except: p.key));
        if (name != null) c.renamePerson(p.key, name);
      case 'remove':
        c.removePerson(p.key);
    }
  }

  String? _check(String s, {String? except}) {
    final l = s.trim();
    if (l.isEmpty) return 'Type a name';
    if (l.toLowerCase() == 'you' || l.toLowerCase() == 'me') return 'That\'s you';
    if (widget.c.people.any((p) => p.key != except && p.label.toLowerCase() == l.toLowerCase())) return '$l is already here';
    return null;
  }

  Future<void> _addPerson() async {
    final name = await showNameSheet(context, title: 'Someone who had something different', validate: _check);
    if (name != null) widget.c.addPerson(name);
  }

  Future<void> _eaters(int index) async {
    final c = widget.c;
    final e = c.eatersOf(index);
    final r = await showEatersSheet(
      context,
      item: c.lines.items[index],
      people: c.people,
      restCount: c.restCount,
      named: e.named,
      rest: e.rest,
    );
    if (r != null) c.setEaters(index, named: r.named, rest: r.rest);
  }

  String _eatersLabel(int index) {
    final c = widget.c;
    final e = c.eatersOf(index);
    final names = [for (final p in c.people) if (e.named.contains(p.key)) p.label];
    final missing = [for (final p in c.people) if (!e.named.contains(p.key)) p.label];
    if (e.rest) {
      if (missing.isEmpty) return 'Everyone';
      return 'Everyone except ${missing.join(', ')}';
    }
    return names.isEmpty ? 'Nobody' : 'Only ${names.join(', ')}';
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final colors = context.colors;
    final preview = c.preview;
    final result = preview.result;
    final payerLabel = c.payerName.trim().isEmpty ? 'them' : c.payerName.trim();
    final tags = ref.watch(activeTagsProvider).value ?? const [];

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.xxl),
            children: [
              // ------------------------------------------------ summary
              SurfaceCard(
                color: colors.hero,
                borderColor: Colors.transparent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Your share', style: context.text.labelLarge?.copyWith(color: colors.onHeroMuted)),
                    const SizedBox(height: Space.xs),
                    result == null
                        ? Text('—', style: context.text.headlineMedium?.copyWith(color: colors.onHero))
                        : AmountText(result.mySharePaise, style: context.text.headlineMedium, color: colors.onHero),
                    const SizedBox(height: Space.xs),
                    Text(
                      result == null
                          ? preview.problem ?? ''
                          : c.iPaid
                          ? 'of ${formatRupees(c.totalPaise)} · ${formatRupees(result.othersPaise)} to collect'
                          : 'of ${formatRupees(c.totalPaise)} · you owe $payerLabel ${formatRupees(result.mySharePaise)}',
                      style: context.text.bodyMedium?.copyWith(color: colors.onHeroMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.lg),

              // ------------------------------------------------ who paid
              if (!c.fromPayment) ...[
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Who paid the bill?', style: context.text.titleSmall),
                      const SizedBox(height: Space.md),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: true, label: Text('Me')),
                          ButtonSegment(value: false, label: Text('Someone else')),
                        ],
                        selected: {c.iPaid},
                        onSelectionChanged: (s) => c.setPaidByMe(s.first),
                      ),
                      if (!c.iPaid) ...[
                        const SizedBox(height: Space.md),
                        TextField(
                          controller: _payerName,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(labelText: 'Their name (optional)'),
                          onChanged: (s) {
                            final match = c.others.where((p) => p.label.toLowerCase() == s.trim().toLowerCase()).firstOrNull;
                            c.setPayer(name: s, key: match?.key);
                          },
                        ),
                        if (c.others.isNotEmpty) ...[
                          const SizedBox(height: Space.sm),
                          Wrap(
                            spacing: Space.sm,
                            children: [
                              for (final p in c.others)
                                ChoiceChip(
                                  label: Text(p.label),
                                  selected: c.payerKey == p.key,
                                  onSelected: (_) {
                                    _payerName.text = p.label;
                                    c.setPayer(name: p.label, key: p.key);
                                  },
                                ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: Space.lg),
              ],

              // ------------------------------------------------ people
              SurfaceCard(
                padding: const EdgeInsets.symmetric(vertical: Space.xs),
                borderColor: c.headcountKnown ? null : colors.warning,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.sm, Space.sm),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.headcountKnown ? 'People' : 'How many of you?', style: context.text.titleSmall),
                                Text('Including you', style: context.text.bodySmall?.copyWith(color: colors.inkMuted)),
                              ],
                            ),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'One fewer',
                            onPressed: c.headcount > c.minHeadcount ? () => c.setHeadcount(c.headcount - 1) : null,
                            icon: const Icon(Icons.remove_rounded),
                          ),
                          SizedBox(
                            width: 44,
                            child: Text('${c.headcount}', textAlign: TextAlign.center, style: context.text.titleLarge),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'One more',
                            onPressed: c.headcount < 200 ? () => c.setHeadcount(c.headcount + 1) : null,
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ],
                      ),
                    ),
                    const Divider(indent: Space.lg, endIndent: Space.lg),
                    if (result != null)
                      for (final r in result.rows)
                        ListTile(
                          title: Text(r.count > 1 ? '${r.label} (×${r.count})' : r.label, style: context.text.titleSmall),
                          subtitle: Text(r.basis, maxLines: 2, overflow: TextOverflow.ellipsis),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              AmountText(r.amountEachPaise, style: context.text.titleMedium),
                              if (r.count > 1) Text('each', style: context.text.bodySmall?.copyWith(color: colors.inkMuted)),
                            ],
                          ),
                          onTap: r.isMe || r.key == SplitRow.restKey
                              ? null
                              : () => _personMenu(c.people.firstWhere((p) => p.key == r.key)),
                        )
                    else
                      Padding(
                        padding: const EdgeInsets.all(Space.lg),
                        child: Text(preview.problem ?? '', style: context.text.bodyMedium?.copyWith(color: colors.danger)),
                      ),
                    ListTile(
                      leading: Icon(Icons.person_add_alt_1_outlined, color: context.scheme.primary),
                      title: Text('Someone had something different', style: TextStyle(color: context.scheme.primary)),
                      onTap: _addPerson,
                    ),
                  ],
                ),
              ),

              // ------------------------------------------------ items
              if (c.lines.items.isNotEmpty) ...[
                const SectionHeader(title: 'Who had what', padding: EdgeInsets.fromLTRB(Space.xs, Space.xl, Space.xs, Space.sm)),
                SurfaceCard(
                  padding: const EdgeInsets.symmetric(vertical: Space.xs),
                  child: Column(
                    children: [
                      for (var i = 0; i < c.lines.items.length; i++)
                        ListTile(
                          title: Text(c.lines.items[i].name),
                          subtitle: Text(_eatersLabel(i)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AmountText(c.lines.items[i].pricePaise, style: context.text.bodyLarge),
                              const SizedBox(width: Space.xs),
                              Icon(Icons.chevron_right_rounded, color: colors.inkFaint),
                            ],
                          ),
                          onTap: () => _eaters(i),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.xs, Space.sm, Space.xs, 0),
                  child: Text(
                    'Tax and charges are shared in proportion to what each person had.',
                    style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
                  ),
                ),
              ],

              // ------------------------------------------------ tag
              if (!c.fromPayment) ...[
                const SectionHeader(title: 'Tag', padding: EdgeInsets.fromLTRB(Space.xs, Space.xl, Space.xs, Space.sm)),
                Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.sm,
                  children: [
                    for (final t in tags) TagChip(tag: t, selected: c.tagIds.contains(t.id), onTap: () => c.toggleTag(t.id)),
                  ],
                ),
              ],
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(color: colors.paper, border: Border(top: BorderSide(color: colors.line))),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.md),
              child: FilledButton(
                onPressed: result == null || _saving ? null : () => _save(result),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                child: _saving
                    ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : const Text('Save split'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
