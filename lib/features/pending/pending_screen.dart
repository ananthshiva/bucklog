import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/domain/models.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/common.dart';
import '../home/widgets/pending_card.dart';

/// Everything unresolved, grouped: payments to confirm, then details to add.
class PendingScreen extends ConsumerWidget {
  const PendingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(pendingProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Needs you')),
      body: items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => const EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Could not load Pending',
          message: 'Try closing and reopening Bucklog.',
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.task_alt_rounded,
              title: 'All explained',
              message: 'Every payment is confirmed and tagged. Nice.',
            );
          }
          final unconfirmed = items.whereType<UnconfirmedPayment>().toList();
          final untagged = items.whereType<PaymentWithoutTag>().toList();
          final bills = items.whereType<BillMismatch>().toList();
          return ListView(
            padding: const EdgeInsets.only(bottom: Space.xxxl),
            children: [
              if (unconfirmed.isNotEmpty) ...[
                SectionHeader(
                  title: 'Did these go through?',
                  trailing: CountBadge(count: unconfirmed.length),
                  padding: const EdgeInsets.fromLTRB(Space.page, Space.sm, Space.sm, Space.sm),
                ),
                _Group(items: unconfirmed),
              ],
              if (untagged.isNotEmpty) ...[
                SectionHeader(
                  title: 'Add details',
                  trailing: CountBadge(
                    count: untagged.length,
                    color: context.colors.infoSoft,
                  ),
                ),
                _Group(items: untagged),
              ],
              if (bills.isNotEmpty) ...[
                SectionHeader(
                  title: 'Bills that don\'t add up',
                  trailing: CountBadge(count: bills.length),
                ),
                _Group(items: bills),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.items});
  final List<PendingItem> items;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Space.lg),
    child: SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, item) in items.indexed) ...[
            if (i > 0) const Divider(indent: Space.lg, endIndent: Space.lg),
            PendingItemTile(item: item),
          ],
        ],
      ),
    ),
  );
}
