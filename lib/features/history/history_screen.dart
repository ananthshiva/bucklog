import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/data/payments_repository.dart';
import '../../core/domain/models.dart';
import '../../core/format/dates.dart';
import '../../core/money/money.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/payment_tile.dart';
import 'history_filters.dart';

class HistoryFilterNotifier extends Notifier<PaymentFilter> {
  @override
  PaymentFilter build() => const PaymentFilter();

  void set(PaymentFilter f) => state = f;
  void clear() => state = PaymentFilter(query: state.query);
}

final historyFilterProvider = NotifierProvider<HistoryFilterNotifier, PaymentFilter>(
  HistoryFilterNotifier.new,
);

final historyProvider = StreamProvider<List<Payment>>((ref) {
  final f = ref.watch(historyFilterProvider);
  return ref.watch(paymentsRepoProvider).watchHistory(f);
});

/// Searchable, filterable list of every payment, grouped by day.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key, this.tagId, this.merchantKey, this.focusSearch = false});

  final int? tagId;
  final String? merchantKey;
  final bool focusSearch;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _search.text = ref.read(historyFilterProvider).query;
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyRoute());
  }

  @override
  void didUpdateWidget(HistoryScreen old) {
    super.didUpdateWidget(old);
    if (old.tagId != widget.tagId ||
        old.merchantKey != widget.merchantKey ||
        old.focusSearch != widget.focusSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _applyRoute());
    }
  }

  void _applyRoute() {
    if (!mounted) return;
    final n = ref.read(historyFilterProvider.notifier);
    if (widget.tagId != null) {
      n.set(PaymentFilter(tagIds: {widget.tagId!}));
      _search.clear();
    } else if (widget.merchantKey != null) {
      n.set(PaymentFilter(payeeKey: widget.merchantKey));
      _search.clear();
    }
    if (widget.focusSearch) _searchFocus.requestFocus();
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _setQuery(String q) {
    final n = ref.read(historyFilterProvider.notifier);
    n.set(ref.read(historyFilterProvider).copyWith(query: q));
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(historyFilterProvider);
    final payments = ref.watch(historyProvider);
    final now = ref.watch(clockProvider)();
    final c = context.colors;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.page, Space.md, Space.page, Space.sm),
              child: Row(
                children: [
                  Expanded(child: Text('History', style: context.text.headlineMedium)),
                  IconButton(
                    tooltip: 'Export CSV',
                    onPressed: () => exportCsv(context, ref),
                    icon: const Icon(Icons.ios_share_rounded),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.lg),
              child: TextField(
                controller: _search,
                focusNode: _searchFocus,
                onChanged: _setQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search payee, note, place or UPI ID',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: filter.query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _search.clear();
                            _setQuery('');
                          },
                        ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: Space.sm),
            const HistoryFilterBar(),
            Expanded(
              child: payments.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => const EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Could not load payments',
                  message: 'Try closing and reopening Bucklog.',
                ),
                data: (list) {
                  if (list.isEmpty) {
                    final filtered = !filter.isEmpty;
                    return EmptyState(
                      icon: filtered ? Icons.search_off_rounded : Icons.receipt_long_rounded,
                      title: filtered ? 'Nothing matches' : 'No payments yet',
                      message: filtered
                          ? 'Try a different search or clear the filters.'
                          : 'Payments you make or record show up here.',
                      action: filtered
                          ? OutlinedButton(
                              onPressed: () {
                                _search.clear();
                                ref.read(historyFilterProvider.notifier).set(const PaymentFilter());
                              },
                              child: const Text('Clear filters'),
                            )
                          : null,
                    );
                  }
                  final groups = groupBy(list, (Payment p) => dateOnly(p.paidAt));
                  final days = groups.keys.toList();
                  final total = list
                      .where((p) => p.isConfirmed && !p.isRefund && p.settlesShareId == null)
                      .fold<int>(0, (s, p) => s + p.mySharePaise);
                  return CustomScrollView(
                    slivers: [
                      if (!filter.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(Space.page, Space.sm, Space.page, 0),
                            child: Text(
                              '${list.length} ${list.length == 1 ? 'payment' : 'payments'} · ${formatRupees(total)}',
                              style: context.text.labelLarge?.copyWith(color: c.inkMuted),
                            ),
                          ),
                        ),
                      for (final day in days) ...[
                        SliverToBoxAdapter(
                          child: _DayHeader(day: day, payments: groups[day]!, now: now),
                        ),
                        SliverList.builder(
                          itemCount: groups[day]!.length,
                          itemBuilder: (context, i) {
                            final p = groups[day]![i];
                            return PaymentTile(
                              payment: p,
                              now: now,
                              onTap: () => context.push(Routes.payment(p.id)),
                            );
                          },
                        ),
                      ],
                      const SliverToBoxAdapter(child: SizedBox(height: Space.xxxl)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.payments, required this.now});
  final DateTime day;
  final List<Payment> payments;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final spent = payments
        .where((p) => p.isConfirmed && !p.isRefund && p.settlesShareId == null)
        .fold<int>(0, (s, p) => s + p.mySharePaise);
    return Container(
      color: c.paper,
      padding: const EdgeInsets.fromLTRB(Space.page, Space.lg, Space.page, Space.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              formatDay(day, now: now),
              style: context.text.labelLarge?.copyWith(color: c.inkMuted),
            ),
          ),
          if (spent > 0)
            Text(
              formatRupees(spent),
              style: context.text.labelLarge?.copyWith(color: c.inkMuted),
            ),
        ],
      ),
    );
  }
}
