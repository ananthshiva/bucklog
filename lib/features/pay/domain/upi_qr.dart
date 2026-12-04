/// Parsing and link-building for UPI payment QR codes.
///
/// Plain Dart, no Flutter imports, so it can be unit tested on its own.
/// Follows the Architecture Plan: keep the raw QR text, and only ever append
/// `am` (and `cu=INR`) when the QR carries no amount. Never change other
/// fields, since merchant QRs can be signed and edits trigger risk checks.
library;

import '../../../core/money/money.dart';

class UpiQrException implements Exception {
  UpiQrException(this.message);
  final String message;
  @override
  String toString() => message;
}

class UpiQr {
  UpiQr._(this.raw, this.params);

  /// The QR text exactly as scanned.
  final String raw;

  /// Query parameters, decoded. Keys are lower-cased.
  final Map<String, String> params;

  String get payeeVpa => params['pa']!;
  String? get payeeName => _nonEmpty(params['pn']);
  String? get merchantCode => _nonEmpty(params['mc']);
  String? get amountText => _nonEmpty(params['am']);
  String? get note => _nonEmpty(params['tn']);
  String? get txnRef => _nonEmpty(params['tr']);

  /// Amount carried by the QR, in paise, or null when the QR has none.
  int? get amountPaise {
    final a = amountText;
    return a == null ? null : parseRupeesToPaise(a);
  }

  bool get hasAmount => amountPaise != null && amountPaise! > 0;

  /// Signed QRs (Bharat QR / merchant static QRs) carry a `sign` parameter.
  bool get isSigned => _nonEmpty(params['sign']) != null;

  /// Merchant if there is a merchant category code other than the
  /// person-to-person code 0000, or the QR is signed.
  bool get isMerchant {
    final mc = merchantCode;
    return isSigned || (mc != null && mc != '0000');
  }

  static UpiQr parse(String text) {
    final raw = text.trim();
    if (!raw.toLowerCase().startsWith('upi://pay')) {
      throw UpiQrException("This isn't a UPI payment QR");
    }
    final q = raw.indexOf('?');
    final params = <String, String>{};
    if (q >= 0) {
      for (final part in raw.substring(q + 1).split('&')) {
        if (part.isEmpty) continue;
        final eq = part.indexOf('=');
        final k = (eq < 0 ? part : part.substring(0, eq)).toLowerCase();
        final v = eq < 0 ? '' : part.substring(eq + 1);
        params[k] = _decode(v);
      }
    }
    if (_nonEmpty(params['pa']) == null) {
      throw UpiQrException('This UPI QR has no payee UPI ID (pa)');
    }
    return UpiQr._(raw, params);
  }

  /// The link to hand to the UPI app (Architecture Plan, handoff step 1):
  /// the raw QR unchanged when it has an amount; otherwise the raw QR with
  /// `am` (and `cu=INR` if missing) appended.
  String buildLink({int? amountPaise}) {
    if (hasAmount) return raw;
    if (amountPaise == null || amountPaise <= 0) {
      throw UpiQrException('Enter an amount');
    }
    final am = 'am=${paiseToDecimal(amountPaise)}';
    // A QR that carries an empty `am=` gets it filled in place, so the link
    // never holds two `am` keys.
    final emptyAm = RegExp(r'([?&])am=(?=&|$)', caseSensitive: false);
    var link = raw;
    if (params.containsKey('am') && emptyAm.hasMatch(raw)) {
      link = raw.replaceFirstMapped(emptyAm, (m) => '${m[1]}$am');
    } else {
      final sep = raw.contains('?')
          ? (raw.endsWith('?') || raw.endsWith('&') ? '' : '&')
          : '?';
      link = '$raw$sep$am';
    }
    if (!params.containsKey('cu')) {
      link = '$link&cu=INR';
    }
    return link;
  }

  /// A rebuilt link with just pa, pn, am and cu. Not used by default (the
  /// spec passes the raw QR); kept as a link style a handoff method can pick.
  String buildMinimalLink({int? amountPaise}) {
    final amt = hasAmount ? this.amountPaise! : amountPaise;
    if (amt == null || amt <= 0) throw UpiQrException('Enter an amount');
    final b = StringBuffer(
      'upi://pay?pa=${Uri.encodeQueryComponent(payeeVpa).replaceAll('%40', '@')}',
    );
    if (payeeName != null) {
      b.write('&pn=${Uri.encodeQueryComponent(payeeName!)}');
    }
    b.write('&am=${paiseToDecimal(amt)}&cu=INR');
    return b.toString();
  }

  static String? _nonEmpty(String? s) =>
      (s == null || s.trim().isEmpty) ? null : s;

  static String _decode(String v) {
    try {
      return Uri.decodeQueryComponent(v);
    } catch (_) {
      return v;
    }
  }
}
