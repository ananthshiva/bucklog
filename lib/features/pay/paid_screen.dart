import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/format/dates.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/amount_text.dart';
import '../../core/widgets/tag_widgets.dart';

/// After "Yes, it went through": a calm confirmation with the next useful
/// step (split the bill) and Done.
class PaidScreen extends ConsumerStatefulWidget {
  const PaidScreen({super.key, required this.paymentId});
  final int paymentId;

  @override
  ConsumerState<PaidScreen> createState() => _PaidScreenState();
}

class _PaidScreenState extends ConsumerState<PaidScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..forward();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(paymentProvider(widget.paymentId)).value;
    final c = context.colors;
    final scale = CurvedAnimation(parent: _anim, curve: Curves.elasticOut);
    final fade = CurvedAnimation(parent: _anim, curve: const Interval(0.3, 1, curve: Curves.easeOut));
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Space.xxl),
          child: Column(
            children: [
              const Spacer(flex: 2),
              ScaleTransition(
                scale: scale,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: context.scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check_rounded, color: context.scheme.onPrimary, size: 56),
                ),
              ),
              const SizedBox(height: Space.xxl),
              FadeTransition(
                opacity: fade,
                child: Column(
                  children: [
                    Text('Saved', style: context.text.titleMedium?.copyWith(color: c.inkMuted)),
                    const SizedBox(height: Space.xs),
                    if (p != null) ...[
                      AmountText(p.amountPaise, style: context.text.displayMedium),
                      const SizedBox(height: Space.xs),
                      Text(
                        'to ${p.payeeName}',
                        style: context.text.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: Space.xs),
                      Text(
                        formatDayTime(p.paidAt),
                        style: context.text.bodyMedium?.copyWith(color: c.inkMuted),
                      ),
                      if (p.tags.isNotEmpty) ...[
                        const SizedBox(height: Space.md),
                        Wrap(
                          spacing: Space.md,
                          alignment: WrapAlignment.center,
                          children: [for (final t in p.tags) TagLabel(tag: t)],
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              const Spacer(flex: 3),
              if (p != null)
                OutlinedButton.icon(
                  onPressed: () => context.pushReplacement(Routes.splitPayment(p.id)),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  icon: const Icon(Icons.call_split_rounded),
                  label: const Text('Split this bill'),
                ),
              const SizedBox(height: Space.sm),
              FilledButton(
                onPressed: () => context.go(Routes.home),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
