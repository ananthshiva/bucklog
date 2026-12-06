import 'package:flutter/services.dart';

import '../../core/money/money.dart';
import '../../features/pay/domain/upi_qr.dart';
import 'upi_apps.dart';

/// How Bucklog hands a payment to the UPI app.
///
/// The UPI spike (docs/upi-spike-results.md) showed GPay and Paytm refuse
/// payments started from another app with a upi:// link for personal and
/// small-shop payees, whatever the link looks like. So Bucklog records the
/// payment and opens the UPI app's home screen ([openApp]); the person pays
/// there with the app's own scanner. [link] is kept for a future rule (e.g.
/// signed business QRs) but is not used today.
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
    this.payeeVpa,
    required this.amountPaise,
    required this.app,
    this.payeeName,
    this.qr,
  });

  /// Known only when the payment came from a QR or a saved payee.
  final String? payeeVpa;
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
    final vpa = r.payeeVpa;
    if (r.qr == null && vpa == null) {
      throw ArgumentError('A link needs a QR or a UPI ID');
    }
    final qr = r.qr ?? UpiQr.parse(_linkFromVpa(vpa!, r.payeeName));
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

/// Bucklog's way to pay: copy the UPI ID (or, without one, the amount), open
/// the app's home screen, and the person scans and pays inside it.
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
    await _copy(r.payeeVpa ?? paiseToEditable(r.amountPaise));
    return _platform.openApp(app.package);
  }

  /// What to tell the person before the app opens.
  static String hint(HandoffRequest r) {
    final app = r.app?.shortName ?? 'your UPI app';
    final amount = formatRupees(r.amountPaise);
    return r.payeeVpa == null
        ? 'Scan and pay $amount in $app (amount copied), then come back.'
        : 'UPI ID copied. In $app, pay $amount to ${r.payeeVpa}, then come back.';
  }
}

/// Picks the handoff for a payment. Every payment opens the UPI app (see
/// [HandoffMethod]); swap the rule here if links start working.
class HandoffPolicy {
  const HandoffPolicy(this._platform);
  final UpiPlatform _platform;

  PaymentHandoff primaryFor(HandoffRequest r) => OpenAppHandoff(_platform);
  PaymentHandoff fallbackFor(HandoffRequest r) => OpenAppHandoff(_platform);

  PaymentHandoff byMethod(HandoffMethod m) => switch (m) {
    HandoffMethod.link => LinkHandoff(_platform),
    HandoffMethod.openApp => OpenAppHandoff(_platform),
  };
}
