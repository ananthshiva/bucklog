/// Google Pay history from Google Takeout ("Google Pay" product): the
/// My Activity file, as HTML (Takeout's default) or JSON.
library;

import 'dart:convert';

import 'parse_util.dart';
import 'statement.dart';
import 'tabular_statement.dart' show statusFrom;

/// "Paid ₹50.00 to Sharma Store using Bank Account XXXXXX1234",
/// "Sent ₹500.00 to Ravi", "Received ₹120.00 from Asha".
final _titleRe = RegExp(
  r'^(?:you\s+)?(paid|sent|transferred|received|requested|bought|topped up|added|declined|refunded|cashback)\s+'
  r'(?:₹|rs\.?|inr)\s*([\d,]+(?:\.\d+)?)'
  r'(?:\s+(?:to|from|for)\s+(.+?))?'
  r'(?:\s+using\s+.+)?$',
  caseSensitive: false,
);

/// Reads one activity. [details] holds the lines under "Details:" (the
/// status), and anything else the entry carries.
StatementEntry? _activity(String title, DateTime at, bool hasTime, List<String> details) {
  final m = _titleRe.firstMatch(squash(title));
  if (m == null) return null;
  final verb = m.group(1)!.toLowerCase();
  final amount = parseAmount(m.group(2));
  if (amount == null || amount.paise <= 0) return null;
  final debit = const {'paid', 'sent', 'transferred', 'bought', 'topped up'}.contains(verb);
  final credit = const {'received', 'refunded', 'cashback', 'added'}.contains(verb);
  if (!debit && !credit) return null; // a request, or a declined request
  final joined = details.join(' ');
  final status = details.isEmpty ? EntryStatus.completed : statusFrom(joined);
  final ref = RegExp(r'\b(\d{12})\b').firstMatch(joined)?.group(1) ??
      RegExp(r'(?:transaction id|ref(?:erence)?)[:\s#]*([A-Za-z0-9]{8,})', caseSensitive: false).firstMatch(joined)?.group(1);
  final who = m.group(3)?.trim();
  final vpa = findVpa(who);
  return StatementEntry(
    payeeName: who == null || who.isEmpty ? (debit ? 'Google Pay payment' : 'Google Pay') : tidyPayee(who),
    payeeVpa: vpa,
    amountPaise: amount.paise,
    at: at,
    hasTime: hasTime,
    direction: debit ? EntryDirection.debit : EntryDirection.credit,
    status: status,
    ref: ref,
  );
}

/// Takeout's `My Activity.html`.
ParsedStatement parseGPayActivityHtml(String html) {
  final entries = <StatementEntry>[];
  final cells = html.split(RegExp(r'<div class="outer-cell'));
  for (final cell in cells.skip(1)) {
    final contents = RegExp(r'<div class="content-cell[^"]*"[^>]*>(.*?)</div>', dotAll: true)
        .allMatches(cell)
        .map((m) => m.group(1)!)
        .toList();
    if (contents.isEmpty) continue;
    final main = _lines(contents.first);
    if (main.length < 2) continue;
    // The date is the last line that parses as one.
    LooseDate? date;
    for (final l in main.reversed) {
      date = parseLooseDate(l);
      if (date != null) break;
    }
    if (date == null) continue;
    final caption = contents.length > 1 ? contents.sublist(1).expand(_lines).toList() : <String>[];
    final details = <String>[];
    var inDetails = false;
    for (final l in caption) {
      if (l.endsWith(':')) {
        inDetails = l.toLowerCase().startsWith('details');
        continue;
      }
      if (inDetails) details.add(l);
    }
    final e = _activity(main.first, date.at, date.hasTime, details);
    if (e != null) entries.add(e);
  }
  if (entries.isEmpty && !html.contains('outer-cell')) {
    throw const StatementFormatException('This doesn\'t look like a Google Pay activity file from Takeout.');
  }
  return ParsedStatement(source: StatementSource.googlePay, entries: entries, format: 'Google Takeout');
}

List<String> _lines(String htmlFragment) => htmlUnescape(
      htmlFragment.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n').replaceAll(RegExp(r'<[^>]+>'), ''),
    ).split('\n').map(squash).where((l) => l.isNotEmpty).toList();

/// Takeout's `My Activity.json`, when JSON was chosen for My Activity.
ParsedStatement parseGPayActivityJson(String json) {
  final Object? data;
  try {
    data = jsonDecode(json);
  } on FormatException {
    throw const StatementFormatException('This JSON file can\'t be read.');
  }
  if (data is! List) {
    throw const StatementFormatException('This doesn\'t look like a Google Pay activity file from Takeout.');
  }
  final entries = <StatementEntry>[];
  for (final item in data) {
    if (item is! Map) continue;
    final title = item['title'];
    final time = item['time'];
    if (title is! String || time is! String) continue;
    final at = DateTime.tryParse(time)?.toLocal();
    if (at == null) continue;
    final details = [
      for (final d in (item['details'] as List?) ?? const [])
        if (d is Map && d['name'] is String) d['name'] as String,
      if (item['description'] is String) item['description'] as String,
    ];
    final e = _activity(title, at, true, details);
    if (e != null) entries.add(e);
  }
  return ParsedStatement(source: StatementSource.googlePay, entries: entries, format: 'Google Takeout');
}
