import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/domain/models.dart';
import '../../core/format/dates.dart';
import '../../core/money/money.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/amount_text.dart';
import '../../core/widgets/common.dart';

/// The person's answer to "Did it go through?".
enum ConfirmAnswer {
  /// Saved with all its details.
  paid,

  /// Didn't go through; open the UPI app again.
  tryAgain,

  /// Didn't go through; throw the attempt away.
  discard,

  /// No answer yet: it waits in Pending.
  later,
}

/// Asks "Did it go through?" in a bottom sheet. Dismissing the sheet counts
/// as [ConfirmAnswer.later], so the payment stays in Pending.
Future<ConfirmAnswer> askDidItGoThrough(
  BuildContext context, {
  required Payment payment,
  String? appName,
  bool fromEarlier = false,
  bool canTryAgain = true,
}) async {
  final answer = await showModalBottomSheet<ConfirmAnswer>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => DidItGoThroughSheet(
      payment: payment,
      appName: appName,
      fromEarlier: fromEarlier,
      canTryAgain: canTryAgain,
    ),
  );
  return answer ?? ConfirmAnswer.later;
}

class DidItGoThroughSheet extends StatefulWidget {
  const DidItGoThroughSheet({
    super.key,
    required this.payment,
    this.appName,
    this.fromEarlier = false,
    this.canTryAgain = true,
  });

  final Payment payment;
  final String? appName;
  final bool fromEarlier;
  final bool canTryAgain;

  @override
  State<DidItGoThroughSheet> createState() => _DidItGoThroughSheetState();
}

class _DidItGoThroughSheetState extends State<DidItGoThroughSheet> {
  bool _saidNo = false;

  void _answer(ConfirmAnswer a) {
    HapticFeedback.lightImpact();
    Navigator.of(context).pop(a);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.payment;
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.xxl, 0, Space.xxl, Space.xxl),
      child: AnimatedSize(
        duration: Motion.medium,
        curve: Motion.standard,
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.fromEarlier)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: Center(
                  child: StatusPill(
                    label: 'From ${formatDayTime(p.createdAt)}',
                    color: c.warning,
                    background: c.warningSoft,
                    icon: Icons.history_rounded,
                  ),
                ),
              ),
            Center(child: PayeeAvatar(name: p.payeeName, size: 56)),
            const SizedBox(height: Space.md),
            Center(
              child: AmountText(
                p.amountPaise,
                style: context.text.displaySmall,
              ),
            ),
            const SizedBox(height: Space.xs),
            Text(
              'to ${p.payeeName}',
              textAlign: TextAlign.center,
              style: context.text.bodyLarge?.copyWith(color: c.inkMuted),
            ),
            const SizedBox(height: Space.xl),
            Text(
              _saidNo ? 'What would you like to do?' : 'Did it go through?',
              textAlign: TextAlign.center,
              style: context.text.headlineSmall,
            ),
            const SizedBox(height: Space.xs),
            Text(
              _saidNo
                  ? 'Nothing is saved as spent until you say it went through.'
                  : 'Check ${widget.appName ?? 'your UPI app'} if you are not sure. '
                        'Only you can tell; UPI apps don\'t report this reliably.',
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(color: c.inkMuted),
            ),
            const SizedBox(height: Space.xl),
            if (!_saidNo) ...[
              FilledButton.icon(
                onPressed: () => _answer(ConfirmAnswer.paid),
                icon: const Icon(Icons.check_rounded),
                label: const Text('Yes, it went through'),
              ),
              const SizedBox(height: Space.sm),
              OutlinedButton(
                onPressed: () => setState(() => _saidNo = true),
                child: const Text('No, it didn\'t'),
              ),
              const SizedBox(height: Space.xs),
              TextButton(
                onPressed: () => _answer(ConfirmAnswer.later),
                child: const Text('Not sure yet · keep in Pending'),
              ),
            ] else ...[
              if (widget.canTryAgain) ...[
                FilledButton.icon(
                  onPressed: () => _answer(ConfirmAnswer.tryAgain),
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(
                    widget.appName == null
                        ? 'Try again'
                        : 'Try again in ${widget.appName}',
                  ),
                ),
                const SizedBox(height: Space.sm),
              ],
              OutlinedButton.icon(
                onPressed: () => _answer(ConfirmAnswer.discard),
                style: OutlinedButton.styleFrom(foregroundColor: c.danger),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Discard this payment'),
              ),
              const SizedBox(height: Space.xs),
              TextButton(
                onPressed: () => setState(() => _saidNo = false),
                child: const Text('Back'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One-line description for snack bars: "₹340 to Sharma Store".
String paymentShortLabel(Payment p) =>
    '${formatRupees(p.amountPaise)} to ${p.payeeName}';
