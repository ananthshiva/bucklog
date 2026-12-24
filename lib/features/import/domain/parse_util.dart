/// Small parsers shared by the statement readers: amounts, dates and times
/// written the many ways Indian payment apps write them.
library;

const _monthNames = [
  'january', 'february', 'march', 'april', 'may', 'june',
  'july', 'august', 'september', 'october', 'november', 'december',
];

/// "Dec", "dec", "December", "Sept" → 12, 12, 12, 9. Anything else is null,
/// so "Mayank" is not May.
int? monthNumber(String name) {
  final n = name.toLowerCase();
  if (n.length < 3) return null;
  for (final (i, full) in _monthNames.indexed) {
    if (full.startsWith(n) && (n.length == 3 || n.length == full.length || n == 'sept')) return i + 1;
  }
  return null;
}

/// An amount and which way it points, when the text says so.
class SignedAmount {
  const SignedAmount(this.paise, this.sign);
  final int paise;

  /// -1 for money out ("-249", "249 Dr"), +1 for money in ("+500",
  /// "500 Cr"), 0 when the text doesn't say.
  final int sign;
}

final _amountRe = RegExp(r'(\d[\d,]*(?:\.\d+)?|\.\d+)');

/// Reads "₹1,249.50", "Rs. 249", "INR 249.00", "- Rs.249", "+₹500",
/// "249.00 Dr", "(249.00)", "249.000000001" (a spreadsheet float).
SignedAmount? parseAmount(String? text) {
  if (text == null) return null;
  var s = text.trim();
  if (s.isEmpty) return null;
  final m = _amountRe.firstMatch(s);
  if (m == null) return null;
  final digits = m.group(1)!.replaceAll(',', '');
  final value = double.tryParse(digits);
  if (value == null) return null;
  final paise = (value * 100).round();
  final before = s.substring(0, m.start).toLowerCase();
  final after = s.substring(m.end).toLowerCase().trim();
  var sign = 0;
  if (before.contains('-') || before.contains('−') || (before.contains('(') && after.startsWith(')'))) {
    sign = -1;
  } else if (before.contains('+')) {
    sign = 1;
  } else if (RegExp(r'^(dr|debit)\b').hasMatch(after) || RegExp(r'\b(dr|debit)\.?\s*$').hasMatch(before)) {
    sign = -1;
  } else if (RegExp(r'^(cr|credit)\b').hasMatch(after) || RegExp(r'\b(cr|credit)\.?\s*$').hasMatch(before)) {
    sign = 1;
  }
  return SignedAmount(paise, sign);
}

/// A date, and whether a time of day came with it.
class LooseDate {
  const LooseDate(this.at, {required this.hasTime});
  final DateTime at;
  final bool hasTime;
}

final _isoRe = RegExp(r'^(\d{4})-(\d{2})-(\d{2})(?:[T ](\d{2}):(\d{2})(?::(\d{2})(?:\.\d+)?)?\s*(Z|[+-]\d{2}:?\d{2})?)?$');
final _numericRe = RegExp(r'\b(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2,4})\b');
// 06 Dec 2026, 6 December, 2026, 06Dec,2026, 06-Dec-2026, 6 Dec'26
// A two-digit year must be joined to the month ("6-Dec-26", "6 Dec'26"), and
// no year is followed by ":", so "30 Nov 10:15 PM" isn't the year 2010.
final _dayMonthRe = RegExp(r"\b(\d{1,2})[\s\-]*([A-Za-z]{3,9})(?:[\s,\-']*(\d{4})|[\-']'?(\d{2}))(?![\d:])");
// Dec 06, 2026, December 6 2026
final _monthDayRe = RegExp(r'\b([A-Za-z]{3,9})\s+(\d{1,2}),?\s+(\d{4})(?![\d:])');
final _timeRe = RegExp(r'\b(\d{1,2}):(\d{2})(?::(\d{2}))?(?:\s*([AaPp])\.?\s*[Mm]\.?)?(?![\d:])');
final _offsetRe = RegExp(r'(?:GMT|UTC)\s*([+-])(\d{1,2}):?(\d{2})?');

/// Reads the dates statements use. Day comes before month in numeric dates,
/// as in India. A time zone named as an offset ("GMT+05:30", "Z") is turned
/// into this phone's time; anything else is taken as local time.
LooseDate? parseLooseDate(String? text) {
  if (text == null) return null;
  final s = text.trim().replaceAll(' ', ' ').replaceAll(' ', ' ');
  if (s.isEmpty) return null;

  final iso = _isoRe.firstMatch(s);
  if (iso != null) {
    final hasTime = iso.group(4) != null;
    if (iso.group(7) != null) {
      final d = DateTime.tryParse(s.replaceFirst(' ', 'T'));
      if (d != null) return LooseDate(d.toLocal(), hasTime: true);
    }
    return LooseDate(
      DateTime(
        int.parse(iso.group(1)!),
        int.parse(iso.group(2)!),
        int.parse(iso.group(3)!),
        int.parse(iso.group(4) ?? '0'),
        int.parse(iso.group(5) ?? '0'),
        int.parse(iso.group(6) ?? '0'),
      ),
      hasTime: hasTime,
    );
  }

  int? y, mo, d;
  var rest = s;
  final dm = _dayMonthRe.allMatches(s).where((m) => monthNumber(m.group(2)!) != null).firstOrNull;
  final md = _monthDayRe.allMatches(s).where((m) => monthNumber(m.group(1)!) != null).firstOrNull;
  final num = _numericRe.firstMatch(s);
  if (dm != null) {
    d = int.parse(dm.group(1)!);
    mo = monthNumber(dm.group(2)!);
    y = int.parse(dm.group(3) ?? dm.group(4)!);
    rest = s.replaceRange(dm.start, dm.end, ' ');
  } else if (md != null) {
    mo = monthNumber(md.group(1)!);
    d = int.parse(md.group(2)!);
    y = int.parse(md.group(3)!);
    rest = s.replaceRange(md.start, md.end, ' ');
  } else if (num != null) {
    d = int.parse(num.group(1)!);
    mo = int.parse(num.group(2)!);
    y = int.parse(num.group(3)!);
    if (mo > 12 && d <= 12) (d, mo) = (mo, d); // 12/25/2026 written US-style
    rest = s.replaceRange(num.start, num.end, ' ');
  }
  if (y == null || mo == null || d == null) return null;
  if (y < 100) y += 2000;
  if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;

  final t = parseTimeOfDay(rest);
  var at = DateTime(y, mo, d, t?.$1 ?? 0, t?.$2 ?? 0, t?.$3 ?? 0);
  final off = _offsetRe.firstMatch(rest);
  if (t != null && off != null) {
    final mins = (int.parse(off.group(2)!) * 60 + int.parse(off.group(3) ?? '0')) * (off.group(1) == '-' ? -1 : 1);
    at = DateTime.utc(y, mo, d, t.$1, t.$2, t.$3).subtract(Duration(minutes: mins)).toLocal();
  }
  return LooseDate(at, hasTime: t != null);
}

/// "22:15", "10:15 pm", "2:05:23 PM" → (hour, minute, second).
(int, int, int)? parseTimeOfDay(String? text) {
  if (text == null) return null;
  final m = _timeRe.firstMatch(text);
  if (m == null) return null;
  var h = int.parse(m.group(1)!);
  final min = int.parse(m.group(2)!);
  final sec = int.parse(m.group(3) ?? '0');
  final ap = m.group(4)?.toLowerCase();
  if (ap == 'p' && h < 12) h += 12;
  if (ap == 'a' && h == 12) h = 0;
  if (h > 23 || min > 59 || sec > 59) return null;
  return (h, min, sec);
}

/// A spreadsheet date serial (days since 1899-12-30) as local time.
DateTime? excelSerialDate(String text) {
  final v = double.tryParse(text.trim());
  if (v == null || v < 20000 || v > 80000) return null;
  final ms = (v * 86400000).round();
  final base = DateTime(1899, 12, 30);
  final days = ms ~/ 86400000;
  final rest = Duration(milliseconds: ms % 86400000);
  return DateTime(base.year, base.month, base.day + days).add(rest);
}

/// Collapses runs of whitespace and trims.
String squash(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

final _vpaRe = RegExp(r'\b[a-zA-Z0-9][a-zA-Z0-9._\-]{1,}@[a-zA-Z][a-zA-Z0-9.]{1,}\b');

/// The first UPI ID in [text], lower-cased.
String? findVpa(String? text) {
  if (text == null) return null;
  final m = _vpaRe.firstMatch(text);
  final v = m?.group(0)?.toLowerCase();
  // An e-mail address isn't a UPI ID: UPI handles have no dot.
  if (v == null || v.split('@').last.contains('.')) return null;
  return v;
}

/// Names as statements write them, tidied: "SWIGGY  LIMITED" → "SWIGGY LIMITED",
/// trailing reference junk removed.
String tidyPayee(String raw) {
  var s = squash(raw);
  s = s.replaceAll(RegExp(r'\s*(?:UPI\s*(?:ID|Ref(?:erence)?)|Transaction\s*ID|UTR|Order\s*ID|Ref\s*No)\b.*$', caseSensitive: false), '');
  s = s.replaceAll(RegExp(r'^[\s:,\-]+|[\s:,\-]+$'), '');
  return s;
}

/// Decodes the HTML entities statements use.
String htmlUnescape(String s) => s
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&emsp;', ' ')
    .replaceAll('&ensp;', ' ')
    .replaceAll('&#8377;', '₹')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&#x27;', "'")
    .replaceAllMapped(RegExp(r'&#(\d+);'), (m) => String.fromCharCode(int.parse(m.group(1)!)))
    .replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'), (m) => String.fromCharCode(int.parse(m.group(1)!, radix: 16)))
    .replaceAll('&amp;', '&');
