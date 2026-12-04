import 'package:flutter/services.dart';

import '../../core/money/money.dart';
import '../../features/pay/domain/upi_qr.dart';
import 'upi_apps.dart';

/// How Bucklog hands a payment to the UPI app. The spike showed that apps
/// refuse link payments to some payees, so the method is a strategy that can
/// be swapped (per payee type, per app, or globally) without touching the
/// payment screen.
enum HandoffMethod {
  /// The raw QR as a upi://pay link with the amount filled in.
  link('link'),

  /// Copy the UPI ID and open the app's home screen; the person pays there.
  openApp('open_app');

  const HandoffMethod(this.id);

  /// Stored on the payment for later analysis.
  final String id;
}

class HandoffRequest {
  const HandoffRequest({
    required this.payeeVpa,
    required this.amountPaise,
    required this.app,
    this.payeeName,
    this.qr,
  });

  final String payeeVpa;
  final String? payeeName;
  final int amountPaise;

  /// The scanned QR, when there was one. Without it a link is built from the
  /// UPI ID.
  final UpiQr? qr;

  /// Null = let Android ask which app.
  final UpiApp? app;
}

abstract interface class PaymentHandoff {
  HandoffMethod get method;

  /// Opens the UPI app; completes when the person is back in Bucklog.
  Future<UpiLaunchResult> start(HandoffRequest request);
}

/// The spec's primary path: raw QR unchanged, only the amount added.
class LinkHandoff implements PaymentHandoff {
  const LinkHandoff(this._platform);
  final UpiPlatform _platform;

  @override
  HandoffMethod get method => HandoffMethod.link;

  /// The link the UPI app receives.
  static String linkFor(HandoffRequest r) {
    final qr = r.qr ?? UpiQr.parse(_linkFromVpa(r.payeeVpa, r.payeeName));
    return qr.buildLink(amountPaise: r.amountPaise);
  }

  static String _linkFromVpa(String vpa, String? name) {
    final b = StringBuffer('upi://pay?pa=${Uri.encodeQueryComponent(vpa).replaceAll('%40', '@')}');
    if (name != null && name.trim().isNotEmpty) {
      b.write('&pn=${Uri.encodeQueryComponent(name.trim())}');
    }
    return b.toString();
  }

  @override
  Future<UpiLaunchResult> start(HandoffRequest r) =>
      _platform.launchLink(linkFor(r), package: r.app?.package);
}

/// The fallback: copy the UPI ID, open the app, the person pays inside it.
class OpenAppHandoff implements PaymentHandoff {
  const OpenAppHandoff(this._platform, {Future<void> Function(String)? copy})
    : _copy = copy ?? _clipboard;
  final UpiPlatform _platform;
  final Future<void> Function(String) _copy;

  static Future<void> _clipboard(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  @override
  HandoffMethod get method => HandoffMethod.openApp;

  @override
  Future<UpiLaunchResult> start(HandoffRequest r) async {
    final app = r.app;
    if (app == null) {
      return const UpiLaunchFailed('no_app', 'Pick a UPI app to open');
    }
    await _copy(r.payeeVpa);
    return _platform.openApp(app.package);
  }

  /// What to tell the person before the app opens.
  static String hint(HandoffRequest r) =>
      'UPI ID copied. In ${r.app?.shortName ?? 'your UPI app'}, pay '
      '${formatRupees(r.amountPaise)} to ${r.payeeVpa}, then come back.';
}

/// Picks the handoff for a payment. Today: the link, with "Open app" as the
/// person's fallback. Swap the rule here when the handoff tests settle.
class HandoffPolicy {
  const HandoffPolicy(this._platform);
  final UpiPlatform _platform;

  PaymentHandoff primaryFor(HandoffRequest r) => LinkHandoff(_platform);
  PaymentHandoff fallbackFor(HandoffRequest r) => OpenAppHandoff(_platform);

  PaymentHandoff byMethod(HandoffMethod m) => switch (m) {
    HandoffMethod.link => LinkHandoff(_platform),
    HandoffMethod.openApp => OpenAppHandoff(_platform),
  };
}
