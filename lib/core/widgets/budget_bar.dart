import 'package:material_ui/material_ui.dart';

import '../domain/budget.dart';
import '../theme/tokens.dart';

/// Colour for a budget level.
Color budgetColor(BuildContext context, BudgetLevel level, {Color? ok}) =>
    switch (level) {
      BudgetLevel.ok => ok ?? context.colors.positive,
      BudgetLevel.warning => context.colors.warning,
      BudgetLevel.over => context.colors.danger,
    };

/// A rounded progress bar for spend against a limit. Turns amber at 80% and
/// red past 100%. When [pendingPaise] is given, that extra spend is shown as
/// a lighter segment (the payment about to be made).
class BudgetBar extends StatelessWidget {
  const BudgetBar({
    super.key,
    required this.spentPaise,
    required this.limitPaise,
    this.pendingPaise = 0,
    this.height = 8,
    this.color,
    this.trackColor,
  });

  final int spentPaise;
  final int limitPaise;
  final int pendingPaise;
  final double height;

  /// Overrides the "ok" colour (e.g. the tag colour).
  final Color? color;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final level = budgetLevel(
      spentPaise: spentPaise + pendingPaise,
      limitPaise: limitPaise,
    );
    final fg = budgetColor(context, level, ok: color);
    final limit = limitPaise <= 0 ? 1 : limitPaise;
    final spentF = (spentPaise / limit).clamp(0.0, 1.0);
    final totalF = ((spentPaise + pendingPaise) / limit).clamp(0.0, 1.0);
    return Semantics(
      value: '${(100 * (spentPaise + pendingPaise) / limit).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (context, box) => Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(color: trackColor ?? context.colors.sunken),
                ),
                if (pendingPaise > 0)
                  AnimatedPositioned(
                    duration: Motion.medium,
                    curve: Motion.standard,
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: box.maxWidth * totalF,
                    child: ColoredBox(color: fg.withValues(alpha: 0.35)),
                  ),
                AnimatedPositioned(
                  duration: Motion.medium,
                  curve: Motion.standard,
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: box.maxWidth * spentF,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: fg,
                      borderRadius: BorderRadius.circular(height),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
