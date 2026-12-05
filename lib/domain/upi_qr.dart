/// Parsing and link-building for UPI payment QR codes.
///
/// Plain Dart, no Flutter imports, so it can be unit tested on its own.
/// Follows the Architecture Plan: keep the raw QR text, and only ever append
/// `am` (and `cu=INR`) when the QR carries no amount. Never change other
/// fields, since merchant QRs can be signed and edits trigger risk checks.
library;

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
    final sep = raw.contains('?')
        ? (raw.endsWith('?') || raw.endsWith('&') ? '' : '&')
        : '?';
    final extra = StringBuffer('am=${formatPaise(amountPaise)}');
    if (_nonEmpty(params['cu']) == null) extra.write('&cu=INR');
    return '$raw$sep$extra';
  }

  /// Spike-only comparison variant: a minimal link with just pa, pn, am, cu.
  /// Lets us see whether apps treat a rebuilt link differently from the raw
  /// QR. Not for the real app.
  String buildMinimalLink({int? amountPaise, bool keepMc = false}) {
    final amt = hasAmount ? this.amountPaise! : amountPaise;
    if (amt == null || amt <= 0) throw UpiQrException('Enter an amount');
    final b = StringBuffer(
      'upi://pay?pa=${Uri.encodeQueryComponent(payeeVpa).replaceAll('%40', '@')}',
    );
    if (payeeName != null) {
      b.write('&pn=${Uri.encodeComponent(payeeName!)}');
    }
    final mc = merchantCode;
    if (keepMc &&
        mc != null &&
        RegExp(r'^\d{4}$').hasMatch(mc) &&
        mc != '0000') {
      b.write('&mc=$mc');
    }
    b.write('&am=${formatPaise(amt)}&cu=INR');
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

/// "12", "12.5", "12.50" -> paise. Returns null for anything else.
int? parseRupeesToPaise(String text) {
  final m = RegExp(r'^\s*(\d{1,9})(?:\.(\d{0,2}))?\s*$').firstMatch(text);
  if (m == null) return null;
  final rupees = int.parse(m.group(1)!);
  final frac = (m.group(2) ?? '').padRight(2, '0');
  return rupees * 100 + int.parse(frac);
}

/// 150 -> "1.50"
String formatPaise(int paise) =>
    '${paise ~/ 100}.${(paise % 100).toString().padLeft(2, '0')}';
