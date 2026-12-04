import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../format/dates.dart';
import '../money/money.dart';
import '../theme/tokens.dart';
import 'amount_text.dart';
import 'common.dart';
import 'tag_widgets.dart';

/// One payment in a list: photo or tag icon, payee, tags · time, amount.
class PaymentTile extends StatelessWidget {
  const PaymentTile({
    super.key,
    required this.payment,
    this.onTap,
    this.showDate = false,
    this.now,
  });

  final Payment payment;
  final VoidCallback? onTap;

  /// Show the day as well as the time (lists not grouped by day).
  final bool showDate;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final p = payment;
    final c = context.colors;
    final when = showDate
        ? formatDayTime(p.paidAt, now: now)
        : formatTime(p.paidAt);
    final subtitle = <Widget>[
      if (p.primaryTag != null)
        TagLabel(tag: p.primaryTag!)
      else if (p.isConfirmed && !p.isRefund)
        Text(
          'No tag',
          style: context.text.bodySmall?.copyWith(color: c.inkFaint),
        ),
      if (p.tags.length > 1)
        Text(
          '+${p.tags.length - 1}',
          style: context.text.bodySmall?.copyWith(color: c.inkMuted),
        ),
      Text(when, style: context.text.bodySmall?.copyWith(color: c.inkMuted)),
      if (p.method == PaymentMethod.cash)
        Text('Cash', style: context.text.bodySmall?.copyWith(color: c.inkMuted)),
    ];

    final Widget leading = p.photoPath != null
        ? PhotoThumb(path: p.photoPath!, size: 44)
        : TagAvatar(tag: p.primaryTag);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.page,
          vertical: Space.md,
        ),
        child: Row(
          children: [
            leading,
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.isRefund ? 'Refund · ${p.payeeName}' : p.payeeName,
                    style: context.text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: _separated(context, subtitle),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AmountText(
                  p.isRefund ? p.amountPaise : p.mySharePaise,
                  sign: p.isRefund,
                  color: p.isRefund
                      ? c.positive
                      : (p.status == PaymentStatus.failed ? c.inkFaint : null),
                  strike: p.status == PaymentStatus.failed,
                  style: context.text.titleMedium,
                ),
                if (p.isPending)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: StatusPill(
                      label: 'Unconfirmed',
                      color: c.warning,
                      background: c.warningSoft,
                    ),
                  )
                else if (p.isSplit)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      'of ${formatRupees(p.amountPaise)}',
                      style: context.text.bodySmall?.copyWith(
                        color: c.inkMuted,
                      ),
                    ),
                  )
                else if (p.refundedPaise > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      'Refunded',
                      style: context.text.bodySmall?.copyWith(
                        color: c.positive,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _separated(BuildContext context, List<Widget> items) {
    final dot = Text(
      '·',
      style: context.text.bodySmall?.copyWith(color: context.colors.inkFaint),
    );
    return [
      for (var i = 0; i < items.length; i++) ...[if (i > 0) dot, items[i]],
    ];
  }
}
