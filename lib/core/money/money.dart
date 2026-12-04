/// Money helpers. All money in Bucklog is whole paise (int), so totals never
/// drift. Rupees appear only at the edges: parsing user input and display.
library;

import 'package:intl/intl.dart';

final _whole = NumberFormat.decimalPattern('en_IN');
final _twoDp = NumberFormat('#,##,##0.00', 'en_IN');

/// Formats paise as Indian rupees with Indian digit grouping.
///
/// `formatRupees(12345600)` → `₹1,23,456`; paise are shown only when non-zero
/// (`₹12.50`), unless [alwaysPaise] is set.
String formatRupees(int paise, {bool alwaysPaise = false, bool sign = false}) {
  final negative = paise < 0;
  final abs = paise.abs();
  final body = (alwaysPaise || abs % 100 != 0)
      ? _twoDp.format(abs / 100)
      : _whole.format(abs ~/ 100);
  final prefix = negative ? '−' : (sign && paise > 0 ? '+' : '');
  return '$prefix₹$body';
}

/// Short form for tight spaces: ₹950, ₹12.4K, ₹1.2L, ₹3.4Cr.
String formatRupeesCompact(int paise) {
  final negative = paise < 0;
  final rupees = paise.abs() / 100;
  String body;
  if (rupees < 1000) {
    body = rupees.toStringAsFixed(rupees == rupees.roundToDouble() ? 0 : 2);
  } else if (rupees < 100000) {
    body = '${_trim(rupees / 1000)}K';
  } else if (rupees < 10000000) {
    body = '${_trim(rupees / 100000)}L';
  } else {
    body = '${_trim(rupees / 10000000)}Cr';
  }
  return '${negative ? '−' : ''}₹$body';
}

String _trim(double v) {
  final s = v.toStringAsFixed(v >= 100 ? 0 : 1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

/// Parses what a person types into an amount field: "12", "12.5", "1,250.50".
/// Returns null for anything that is not a valid non-negative amount with at
/// most two decimals.
int? parseRupeesToPaise(String text) {
  final cleaned = text.replaceAll(',', '').replaceAll('₹', '').trim();
  final m = RegExp(r'^(\d{1,9})(?:\.(\d{0,2}))?$').firstMatch(cleaned);
  if (m == null) return null;
  final rupees = int.parse(m.group(1)!);
  final frac = (m.group(2) ?? '').padRight(2, '0');
  return rupees * 100 + int.parse(frac);
}

/// 150 → "1.50". The form UPI links expect for `am`.
String paiseToDecimal(int paise) =>
    '${paise ~/ 100}.${(paise % 100).toString().padLeft(2, '0')}';

/// Plain rupees for editable fields: 34000 → "340", 34050 → "340.50".
String paiseToEditable(int paise) =>
    paise % 100 == 0 ? '${paise ~/ 100}' : paiseToDecimal(paise);
