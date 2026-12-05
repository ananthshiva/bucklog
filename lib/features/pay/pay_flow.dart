import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/domain/models.dart';
import '../../core/theme/tokens.dart';
import '../../services/upi/payment_handoff.dart';
import '../../services/upi/upi_apps.dart';
import 'confirm_sheet.dart';
import 'domain/upi_qr.dart';

/// How a payment attempt ended, from Bucklog's side.
enum PayOutcome { paid, discarded, pending }

/// Runs the handoff for a payment that is already saved as pending:
/// open the UPI app, wait for the person to come back, ask "Did it go
/// through?", and act on the answer. Loops on "Try again".
///
/// The UPI app's own result is never used to decide: the spike showed it is
/// unreliable, and a refusal looks the same as backing out.
Future<PayOutcome> runHandoff(
  BuildContext context,
  WidgetRef ref, {
  required int paymentId,
  required HandoffRequest request,
  required PaymentHandoff handoff,
}) async {
  final repo = ref.read(paymentsRepoProvider);
  var currentHandoff = handoff;
  var currentRequest = request;

  while (true) {
    await repo.markPending(
      paymentId,
      upiApp: currentRequest.app?.package,
      handoffMethod: currentHandoff.method.id,
    );
    if (currentHandoff.method == HandoffMethod.openApp && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(OpenAppHandoff.hint(currentRequest))),
      );
    }
    final result = await currentHandoff.start(currentRequest);
    if (!context.mounted) return PayOutcome.pending;

    if (result is UpiLaunchFailed) {
      final next = await _launchFailed(context, currentRequest, result);
      if (!context.mounted) return PayOutcome.pending;
      switch (next) {
        case _FailNext.openApp:
          currentHandoff = ref.read(handoffPolicyProvider).fallbackFor(currentRequest);
          continue;
        case _FailNext.chooser:
          currentRequest = HandoffRequest(
            payeeVpa: currentRequest.payeeVpa,
            payeeName: currentRequest.payeeName,
            amountPaise: currentRequest.amountPaise,
            qr: currentRequest.qr,
            app: null,
          );
          currentHandoff = ref.read(handoffPolicyProvider).byMethod(HandoffMethod.link);
          continue;
        case _FailNext.keep:
        case null:
          return PayOutcome.pending;
      }
    }

    final payment = await repo.get(paymentId);
    if (payment == null || !context.mounted) return PayOutcome.pending;
    final answer = await askDidItGoThrough(
      context,
      payment: payment,
      appName: currentRequest.app?.shortName,
    );
    switch (answer) {
      case ConfirmAnswer.paid:
        await repo.confirm(paymentId);
        HapticFeedback.mediumImpact();
        return PayOutcome.paid;
      case ConfirmAnswer.discard:
        await discardPayment(ref, paymentId);
        return PayOutcome.discarded;
      case ConfirmAnswer.later:
        return PayOutcome.pending;
      case ConfirmAnswer.tryAgain:
        continue;
    }
  }
}

/// Deletes an unconfirmed payment and its photo.
Future<void> discardPayment(WidgetRef ref, int paymentId) async {
  final photo = await ref.read(paymentsRepoProvider).discard(paymentId);
  await ref.read(photoStoreProvider).delete(photo);
}

/// Answers an unconfirmed payment from Pending or on app start. "Try again"
/// reopens the UPI app when the payment came from a scan.
Future<PayOutcome> resolveUnconfirmed(
  BuildContext context,
  WidgetRef ref,
  Payment payment, {
  bool fromEarlier = false,
}) async {
  final apps = await ref.read(installedUpiAppsProvider.future);
  final app = apps.where((a) => a.package == payment.upiApp).firstOrNull;
  final vpa = payment.payeeVpa;
  final canRetry = vpa != null;
  if (!context.mounted) return PayOutcome.pending;
  final answer = await askDidItGoThrough(
    context,
    payment: payment,
    appName: app?.shortName,
    fromEarlier: fromEarlier,
    canTryAgain: canRetry,
  );
  final repo = ref.read(paymentsRepoProvider);
  switch (answer) {
    case ConfirmAnswer.paid:
      await repo.confirm(payment.id);
      return PayOutcome.paid;
    case ConfirmAnswer.discard:
      await discardPayment(ref, payment.id);
      return PayOutcome.discarded;
    case ConfirmAnswer.later:
      return PayOutcome.pending;
    case ConfirmAnswer.tryAgain:
      UpiQr? qr;
      try {
        qr = payment.rawQr == null ? null : UpiQr.parse(payment.rawQr!);
      } on UpiQrException {
        qr = null;
      }
      final request = HandoffRequest(
        payeeVpa: vpa!,
        payeeName: payment.payeeName,
        amountPaise: payment.amountPaise,
        qr: qr,
        app: app,
      );
      if (!context.mounted) return PayOutcome.pending;
      return runHandoff(
        context,
        ref,
        paymentId: payment.id,
        request: request,
        handoff: ref.read(handoffPolicyProvider).primaryFor(request),
      );
  }
}

enum _FailNext { openApp, chooser, keep }

Future<_FailNext?> _launchFailed(
  BuildContext context,
  HandoffRequest r,
  UpiLaunchFailed f,
) {
  return showModalBottomSheet<_FailNext>(
    context: context,
    useSafeArea: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(Space.xxl, 0, Space.xxl, Space.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.error_outline_rounded, size: 40, color: context.colors.warning),
          const SizedBox(height: Space.md),
          Text(
            '${r.app?.shortName ?? 'The UPI app'} didn\'t open',
            style: context.text.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Space.xs),
          Text(
            f.message,
            style: context.text.bodyMedium?.copyWith(color: context.colors.inkMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Space.xl),
          if (r.app != null) ...[
            FilledButton(
              onPressed: () => Navigator.pop(context, _FailNext.openApp),
              child: Text('Open ${r.app!.shortName} and paste UPI ID'),
            ),
            const SizedBox(height: Space.sm),
          ],
          OutlinedButton(
            onPressed: () => Navigator.pop(context, _FailNext.chooser),
            child: const Text('Pick another UPI app'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _FailNext.keep),
            child: const Text('Keep it in Pending'),
          ),
        ],
      ),
    ),
  );
}
