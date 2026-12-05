import 'package:material_ui/material_ui.dart';

import '../money/money.dart';
import '../theme/app_theme.dart';

/// An amount with a smaller rupee sign and paise, so the rupees read first.
///
/// `₹1,23,456` / `₹340.50` (".50" set smaller).
class AmountText extends StatelessWidget {
  const AmountText(
    this.paise, {
    super.key,
    this.style,
    this.color,
    this.sign = false,
    this.strike = false,
    this.semanticsPrefix,
  });

  final int paise;
  final TextStyle? style;
  final Color? color;

  /// Show "+" for positive amounts (refunds, money to collect).
  final bool sign;
  final bool strike;
  final String? semanticsPrefix;

  @override
  Widget build(BuildContext context) {
    final base = (style ?? Theme.of(context).textTheme.titleMedium!).copyWith(
      color: color,
      fontFeatures: tabular,
      decoration: strike ? TextDecoration.lineThrough : null,
    );
    final full = formatRupees(paise, sign: sign);
    final rupeeIdx = full.indexOf('₹');
    final lead = full.substring(0, rupeeIdx);
    final rest = full.substring(rupeeIdx + 1);
    final dot = rest.indexOf('.');
    final whole = dot < 0 ? rest : rest.substring(0, dot);
    final frac = dot < 0 ? '' : rest.substring(dot);
    final small = base.copyWith(
      fontSize: (base.fontSize ?? 16) * 0.62,
      fontWeight: FontWeight.w700,
    );
    final symbol = base.copyWith(
      fontSize: (base.fontSize ?? 16) * 0.72,
      fontWeight: FontWeight.w700,
    );
    return Semantics(
      label: '${semanticsPrefix ?? ''}$full',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            if (lead.isNotEmpty) TextSpan(text: lead, style: base),
            TextSpan(text: '₹', style: symbol),
            TextSpan(text: whole, style: base),
            if (frac.isNotEmpty) TextSpan(text: frac, style: small),
          ],
        ),
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.fade,
      ),
    );
  }
}
