import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/domain/models.dart';
import '../../core/money/money.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/tag_widgets.dart';

/// "Add details" from Pending: pick a tag in one tap, or say there are none.
Future<void> showTagQuickSheet(
  BuildContext context,
  WidgetRef ref,
  Payment payment,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _TagQuickSheet(payment: payment),
  );
}

class _TagQuickSheet extends ConsumerStatefulWidget {
  const _TagQuickSheet({required this.payment});
  final Payment payment;

  @override
  ConsumerState<_TagQuickSheet> createState() => _TagQuickSheetState();
}

class _TagQuickSheetState extends ConsumerState<_TagQuickSheet> {
  final _selected = <int>[];
  bool _saving = false;

  Future<void> _save() async {
    if (_selected.isEmpty || _saving) return;
    setState(() => _saving = true);
    await ref.read(paymentsRepoProvider).setTags(widget.payment.id, _selected);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _noDetails() async {
    await ref.read(paymentsRepoProvider).dismissDetails(widget.payment.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final tags = ref.watch(activeTagsProvider).value ?? const [];
    final p = widget.payment;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.xxl, 0, Space.xxl, Space.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('What was it for?', style: context.text.headlineSmall),
          const SizedBox(height: Space.xs),
          Text(
            '${formatRupees(p.amountPaise)} at ${p.payeeName}',
            style: context.text.bodyMedium?.copyWith(color: context.colors.inkMuted),
          ),
          const SizedBox(height: Space.lg),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final t in tags)
                TagChip(
                  tag: t,
                  selected: _selected.contains(t.id),
                  onTap: () => setState(() {
                    _selected.contains(t.id) ? _selected.remove(t.id) : _selected.add(t.id);
                  }),
                ),
            ],
          ),
          const SizedBox(height: Space.xl),
          FilledButton(
            onPressed: _selected.isEmpty || _saving ? null : _save,
            child: const Text('Save'),
          ),
          const SizedBox(height: Space.sm),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: _noDetails,
                  child: const Text('No details'),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    context.push(Routes.paymentEdit(p.id));
                  },
                  child: const Text('Edit everything'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
