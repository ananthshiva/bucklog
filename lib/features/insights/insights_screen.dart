import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/domain/budget.dart';
import '../../core/domain/models.dart';
import '../../core/format/dates.dart';
import '../../core/money/money.dart';
import '../../core/theme/tag_style.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/amount_text.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/tag_widgets.dart';
import 'insights_data.dart';

/// Spend by tag, by merchant, over time, and on a map. Every number opens
/// the payments behind it.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(insightsPeriodProvider);
    final data = ref.watch(insightsProvider);
    final now = ref.watch(clockProvider)();
    final isCurrent = period.contains(now);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.page, Space.md, Space.sm, 0),
                child: Row(
                  children: [
                    Expanded(child: Text('Insights', style: context.text.headlineMedium)),
                    IconButton(
                      tooltip: 'Previous period',
                      onPressed: ref.read(insightsPeriodProvider.notifier).previous,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Text(
                      formatPeriod(period.start, period.end, now: now),
                      style: context.text.titleSmall,
                    ),
                    IconButton(
                      tooltip: 'Next period',
                      onPressed: isCurrent ? null : ref.read(insightsPeriodProvider.notifier).next,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                labelStyle: context.text.labelLarge,
                dividerColor: context.colors.line,
                tabs: const [
                  Tab(text: 'By tag'),
                  Tab(text: 'Merchants'),
                  Tab(text: 'Over time'),
                  Tab(text: 'Map'),
                ],
              ),
              Expanded(
                child: data.when(
                  skipLoadingOnReload: true,
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => const EmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Could not load insights',
                    message: 'Try again in a moment.',
                  ),
                  data: (d) => TabBarView(
                    children: [
                      _ByTag(data: d),
                      _ByMerchant(data: d),
                      _OverTime(data: d, now: now),
                      _SpendMap(data: d),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.data});
  final InsightsData data;

  @override
  Widget build(BuildContext context) {
    final total = data.current.totalPaise;
    final prev = data.previous.totalPaise;
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.page, Space.xl, Space.page, Space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your spend', style: context.text.labelLarge?.copyWith(color: c.inkMuted)),
          AmountText(total, style: context.text.displaySmall),
          if (prev > 0)
            _Change(
              change: (total - prev) / prev,
              suffix: 'vs ${formatPeriod(data.period.previous.start, data.period.previous.end)}',
            ),
        ],
      ),
    );
  }
}

/// "▲ 12% vs November". Up means more spend; shown in text ink with an arrow,
/// not as good/bad colour.
class _Change extends StatelessWidget {
  const _Change({required this.change, this.suffix});
  final double change;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final pct = (change * 100).round();
    final c = context.colors;
    if (pct == 0) {
      return Text(
        'Same as ${suffix?.replaceFirst('vs ', '') ?? 'before'}',
        style: context.text.bodySmall?.copyWith(color: c.inkMuted),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          pct > 0 ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
          size: 14,
          color: c.inkMuted,
        ),
        Text(
          '${pct.abs()}%${suffix == null ? '' : ' $suffix'}',
          style: context.text.bodySmall?.copyWith(color: c.inkMuted),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- by tag

class _ByTag extends StatelessWidget {
  const _ByTag({required this.data});
  final InsightsData data;

  @override
  Widget build(BuildContext context) {
    final rows = data.byTag;
    if (rows.isEmpty) return const _NoSpend();
    final max = rows.first.spentPaise;
    final c = context.colors;
    return ListView(
      padding: const EdgeInsets.only(bottom: Space.xxxl),
      children: [
        _Total(data: data),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: SurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: Space.sm),
            child: Column(
              children: [
                for (final r in rows)
                  InkWell(
                    onTap: r.tag == null ? null : () => context.go(Routes.historyForTag(r.tag!.id)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
                      child: Row(
                        children: [
                          TagAvatar(tag: r.tag, size: 36),
                          const SizedBox(width: Space.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(r.tag?.name ?? 'No tag', style: context.text.titleSmall),
                                    ),
                                    AmountText(r.spentPaise, style: context.text.titleSmall),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                _Bar(
                                  fraction: r.spentPaise / max,
                                  color: r.tag == null ? c.inkFaint : tagColor(context, r.tag!.color),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      '${r.count} ${r.count == 1 ? 'payment' : 'payments'}'
                                      '${r.tag?.hasBudget ?? false ? ' · ${(100 * r.spentPaise / r.tag!.monthlyLimitPaise!).round()}% of budget' : ''}',
                                      style: context.text.bodySmall?.copyWith(
                                        color: switch (budgetLevel(
                                          spentPaise: r.spentPaise,
                                          limitPaise: r.tag?.monthlyLimitPaise,
                                        )) {
                                          BudgetLevel.over => c.danger,
                                          BudgetLevel.warning => c.warning,
                                          BudgetLevel.ok => c.inkMuted,
                                        },
                                      ),
                                    ),
                                    const Spacer(),
                                    if (r.change != null) _Change(change: r.change!),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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

class _Bar extends StatelessWidget {
  const _Bar({required this.fraction, required this.color});
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: SizedBox(
      height: 6,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: context.colors.sunken),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: fraction.clamp(0.02, 1.0),
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
            ),
          ),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------- merchants

class _ByMerchant extends StatefulWidget {
  const _ByMerchant({required this.data});
  final InsightsData data;

  @override
  State<_ByMerchant> createState() => _ByMerchantState();
}

class _ByMerchantState extends State<_ByMerchant> {
  bool _byVisits = false;

  @override
  Widget build(BuildContext context) {
    final rows = [...widget.data.byMerchant]
      ..sort(
        (a, b) => _byVisits
            ? (b.visits.compareTo(a.visits) != 0 ? b.visits.compareTo(a.visits) : b.spentPaise.compareTo(a.spentPaise))
            : b.spentPaise.compareTo(a.spentPaise),
      );
    if (rows.isEmpty) return const _NoSpend();
    final c = context.colors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, Space.lg, 0, Space.xxxl),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('By spend')),
              ButtonSegment(value: true, label: Text('By visits')),
            ],
            selected: {_byVisits},
            onSelectionChanged: (v) => setState(() => _byVisits = v.first),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, Space.md, Space.page, Space.sm),
          child: Text(
            'Grouped by UPI ID, so name variants count as one shop.',
            style: context.text.bodySmall?.copyWith(color: c.inkMuted),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: SurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: Space.xs),
            child: Column(
              children: [
                for (final (i, m) in rows.take(30).indexed)
                  ListTile(
                    onTap: () => context.go(Routes.historyForMerchant(m.key)),
                    leading: SizedBox(
                      width: 28,
                      child: Text(
                        '${i + 1}',
                        style: context.text.titleSmall?.copyWith(color: c.inkFaint),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    title: Text(m.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      '${m.visits} ${m.visits == 1 ? 'visit' : 'visits'}${m.primaryTag == null ? '' : ' · ${m.primaryTag!.name}'}',
                    ),
                    trailing: AmountText(m.spentPaise, style: context.text.titleSmall),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- over time

class _OverTime extends StatefulWidget {
  const _OverTime({required this.data, required this.now});
  final InsightsData data;
  final DateTime now;

  @override
  State<_OverTime> createState() => _OverTimeState();
}

class _OverTimeState extends State<_OverTime> {
  late int _selected = widget.data.history.length - 1;
  DateTime? _day;

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final c = context.colors;
    final sel = d.history[_selected];
    final dayValue = _day == null ? null : d.byDay[_day] ?? 0;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, Space.xxxl),
      children: [
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Monthly spend', style: context.text.titleSmall),
              const SizedBox(height: 2),
              Text(
                '${formatPeriod(sel.$1.start, sel.$1.end, now: widget.now)}: ${formatRupees(sel.$2)}',
                style: context.text.bodySmall?.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: Space.lg),
              _MonthBars(
                history: d.history,
                selected: _selected,
                onSelect: (i) => setState(() => _selected = i),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.md),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Day by day', style: context.text.titleSmall),
              const SizedBox(height: 2),
              Text(
                _day == null
                    ? 'Tap a day to see its spend'
                    : '${formatDay(_day!, now: widget.now)}: ${formatRupees(dayValue!)}',
                style: context.text.bodySmall?.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: Space.md),
              _Calendar(
                period: d.period,
                byDay: d.byDay,
                selected: _day,
                now: widget.now,
                onSelect: (day) => setState(() => _day = day),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MonthBars extends StatelessWidget {
  const _MonthBars({required this.history, required this.selected, required this.onSelect});
  final List<(BudgetPeriod, int)> history;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final max = history.map((e) => e.$2).fold<int>(1, (a, b) => b > a ? b : a);
    final s = context.scheme;
    final c = context.colors;
    final label = DateFormat('MMM', 'en_IN');
    return SizedBox(
      height: 170,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, (p, v)) in history.indexed)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == selected,
                label: '${label.format(p.start)} ${formatRupees(v)}',
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (i == selected)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              formatRupeesCompact(v),
                              style: context.text.labelSmall?.copyWith(color: c.ink, letterSpacing: 0),
                            ),
                          ),
                        AnimatedContainer(
                          duration: Motion.medium,
                          curve: Motion.standard,
                          height: v == 0 ? 2 : 4 + 110 * v / max,
                          decoration: BoxDecoration(
                            color: i == selected ? s.primary : s.primary.withValues(alpha: 0.28),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          label.format(p.start),
                          style: context.text.labelSmall?.copyWith(
                            color: i == selected ? c.ink : c.inkMuted,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Calendar extends StatelessWidget {
  const _Calendar({
    required this.period,
    required this.byDay,
    required this.selected,
    required this.now,
    required this.onSelect,
  });

  final BudgetPeriod period;
  final Map<DateTime, int> byDay;
  final DateTime? selected;
  final DateTime now;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final s = context.scheme;
    final c = context.colors;
    final days = [
      for (var d = period.start; d.isBefore(period.end); d = DateTime(d.year, d.month, d.day + 1)) d,
    ];
    final max = byDay.values.fold<int>(1, (a, b) => b > a ? b : a);
    final lead = (period.start.weekday - 1) % 7; // Monday first
    const weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Column(
      children: [
        Row(
          children: [
            for (final w in weekdays)
              Expanded(
                child: Center(
                  child: Text(w, style: context.text.labelSmall?.copyWith(color: c.inkFaint)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          children: [
            for (var i = 0; i < lead; i++) const SizedBox.shrink(),
            for (final d in days)
              _DayCell(
                day: d,
                value: byDay[d] ?? 0,
                max: max,
                future: d.isAfter(now),
                selected: d == selected,
                primary: s.primary,
                onTap: () => onSelect(d),
              ),
          ],
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.value,
    required this.max,
    required this.future,
    required this.selected,
    required this.primary,
    required this.onTap,
  });

  final DateTime day;
  final int value, max;
  final bool future, selected;
  final Color primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Sequential: one hue, light → dark by spend.
    final t = value == 0 ? 0.0 : 0.18 + 0.82 * (value / max);
    final bg = value == 0 ? c.sunken : primary.withValues(alpha: t);
    final fg = t > 0.55 ? context.scheme.onPrimary : (future ? c.inkFaint : c.ink);
    return Semantics(
      button: true,
      label: '${formatShortDate(day)} ${formatRupees(value)}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: future ? Colors.transparent : bg,
            borderRadius: BorderRadius.circular(8),
            border: selected ? Border.all(color: c.ink, width: 2) : null,
          ),
          alignment: Alignment.center,
          child: Text('${day.day}', style: context.text.labelMedium?.copyWith(color: fg)),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- map

class _SpendMap extends StatelessWidget {
  const _SpendMap({required this.data});
  final InsightsData data;

  @override
  Widget build(BuildContext context) {
    final pts = data.located;
    if (pts.isEmpty) {
      return const EmptyState(
        icon: Icons.map_outlined,
        title: 'No places yet',
        message: 'Payments you make with Bucklog save where you were, and show up here as pins.',
      );
    }
    final latLngs = [for (final p in pts) LatLng(p.location!.lat, p.location!.lng)];
    final fit = latLngs.length == 1
        ? null
        : CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(latLngs),
            padding: const EdgeInsets.all(48),
            maxZoom: 16,
          );
    return FlutterMap(
      options: MapOptions(
        initialCenter: latLngs.first,
        initialZoom: 15,
        initialCameraFit: fit,
        interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'app.bucklog',
          maxZoom: 19,
        ),
        MarkerLayer(
          markers: [
            for (final p in pts)
              Marker(
                point: LatLng(p.location!.lat, p.location!.lng),
                width: 44,
                height: 44,
                child: _Pin(payment: p),
              ),
          ],
        ),
        SimpleAttributionLayer.singleLink(text: '© OpenStreetMap contributors'),
      ],
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.payment});
  final Payment payment;

  @override
  Widget build(BuildContext context) {
    final t = payment.primaryTag;
    final color = t == null ? context.colors.inkMuted : tagColor(context, t.color);
    return Tooltip(
      message: '${payment.payeeName} · ${formatRupees(payment.mySharePaise)}',
      child: GestureDetector(
        onTap: () => context.push(Routes.payment(payment.id)),
        child: Container(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: const [BoxShadow(blurRadius: 6, color: Colors.black26)],
          ),
          child: Icon(t == null ? Icons.place_rounded : tagIcon(t.icon), color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _NoSpend extends StatelessWidget {
  const _NoSpend();

  @override
  Widget build(BuildContext context) => const EmptyState(
    icon: Icons.insights_rounded,
    title: 'Nothing spent in this period',
    message: 'Confirmed payments show up here, split by tag and merchant.',
  );
}
