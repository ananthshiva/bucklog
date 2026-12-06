/// Statements that are PDFs (PhonePe, the Google Pay app's statement, Paytm's
/// PDF): works on the text the PDF holds. Rows are found by their dates and
/// read field by field, so the order the PDF stores text in matters little.
library;

import 'parse_util.dart';
import 'statement.dart';
import 'tabular_statement.dart' show splitLead, statusFrom;

// "Dec 06, 2026" (PhonePe)
final _monthDayYear = RegExp(r'\b([A-Z][a-z]{2,8})\s+(\d{1,2}),\s*(\d{4})\b');
// "06 Dec, 2026", "06Dec,2026" (Google Pay), "06 Dec 2026"
final _dayMonthYear = RegExp(r"\b(\d{1,2})\s*([A-Z][a-z]{2,8})[,']?\s*'?(\d{4}|\d{2})\b");
// "06 Dec" at the start of a line (Paytm: the year is in the period at the top)
final _dayMonthLine = RegExp(r'(?:^|\n)\s*(\d{1,2})\s+([A-Z][a-z]{2,8})\b(?![,\s]*\d{2,4})', multiLine: true);

final _stop = RegExp(
  r'\s+(?:Transaction\s*ID|UPI\s*Transaction|UPI\s*Ref|UPI\s*ID|UTR|Debited\s*from|Credited\s*to|Paid\s*by|Paid\s*via|'
  r'DEBIT\b|CREDIT\b|Debit\b|Credit\b|₹|INR\b|Rs\.?\s*\d|[+\-]\s*Rs|\d{1,2}:\d{2}|Ref\s*No|Order\s*ID|Tag:|#|Note:)',
);

/// Inserts the spaces some PDFs drop: "Paidto" → "Paid to".
String _unglue(String t) => t
    .replaceAll(RegExp(r'(?<![A-Za-z])Paid ?to(?=[A-Z ])'), ' Paid to ')
    .replaceAll(RegExp(r'(?<![A-Za-z])Received ?from(?=[A-Z ])'), ' Received from ')
    .replaceAll(RegExp(r'(?<![A-Za-z])Paid ?by(?=[A-Z ])'), ' Paid by ')
    .replaceAll(RegExp(r'UPI ?Transaction ?ID'), ' UPI Transaction ID');

/// Parses the text of a PDF statement. [text] is every page's text, in order.
ParsedStatement parsePdfStatementText(String text, {String fileName = ''}) {
  final t = _unglue(text.replaceAll('\r', '\n').replaceAll(' ', ' '));
  final lower = t.toLowerCase();
  final source = lower.contains('phonepe')
      ? StatementSource.phonePe
      : (lower.contains('google pay') || lower.contains('upi transaction id') || fileName.toLowerCase().contains('gpay'))
          ? StatementSource.googlePay
          : lower.contains('paytm')
              ? StatementSource.paytm
              : StatementSource.other;

  // Row starts: every date with a year. Paytm leaves the year out of rows.
  final starts = <(int, DateTime)>[];
  for (final m in _monthDayYear.allMatches(t)) {
    final mo = monthNumber(m[1]!);
    final d = int.parse(m[2]!);
    if (mo != null && d >= 1 && d <= 31) starts.add((m.start, DateTime(int.parse(m[3]!), mo, d)));
  }
  for (final m in _dayMonthYear.allMatches(t)) {
    final mo = monthNumber(m[2]!);
    if (mo == null) continue;
    var y = int.parse(m[3]!);
    if (y < 100) y += 2000;
    final d = int.parse(m[1]!);
    if (d < 1 || d > 31) continue;
    if (starts.any((s) => s.$1 >= m.start && s.$1 < m.end)) continue;
    starts.add((m.start, DateTime(y, mo, d)));
  }
  var entries = _readBlocks(t, starts);
  if (entries.isEmpty) {
    // Year-less rows: take the year from the statement period, stepping back
    // a year for months after the period's end (a Dec–Jan statement).
    final periodEnd = starts.isEmpty ? DateTime.now() : starts.map((s) => s.$2).reduce((a, b) => a.isAfter(b) ? a : b);
    final noYear = <(int, DateTime)>[];
    for (final m in _dayMonthLine.allMatches(t)) {
      final mo = monthNumber(m[2]!);
      final d = int.parse(m[1]!);
      if (mo == null || d < 1 || d > 31) continue;
      final y = mo > periodEnd.month ? periodEnd.year - 1 : periodEnd.year;
      noYear.add((m.start, DateTime(y, mo, d)));
    }
    entries = _readBlocks(t, noYear);
  }
  if (entries.isEmpty) {
    throw StatementFormatException(
      text.trim().isEmpty
          ? 'This PDF has no text in it (it may be a scan), so Bucklog can\'t read it.'
          : 'Bucklog couldn\'t find any payments in this PDF.',
    );
  }
  return ParsedStatement(source: source, entries: entries, format: 'PDF');
}

List<StatementEntry> _readBlocks(String t, List<(int, DateTime)> starts) {
  starts.sort((a, b) => a.$1.compareTo(b.$1));
  final out = <StatementEntry>[];
  for (var i = 0; i < starts.length; i++) {
    final end = i + 1 < starts.length ? starts[i + 1].$1 : t.length;
    final block = t.substring(starts[i].$1, end);
    final e = _readBlock(block, starts[i].$2);
    if (e != null) out.add(e);
  }
  return out;
}

final _leadRe = RegExp(
  r'(Paid to|Received from|Money sent to|Sent to|Payment to|Transfer(?:red)? to|Refund from|Cashback from|Bill paid|Mobile recharged|Recharge of|Paid for|Self transfer to|Money received from|Added to)\s*',
  caseSensitive: false,
);

StatementEntry? _readBlock(String rawBlock, DateTime day) {
  // Rows can't be longer than this; a longer "row" is a page of boilerplate.
  final block = rawBlock.length > 1200 ? rawBlock.substring(0, 1200) : rawBlock;
  final flat = squash(block);

  // Which way: the Type column, else a sign on the amount, else the words.
  EntryDirection? dir;
  final type = RegExp(r'\b(DEBIT|CREDIT|Debit|Credit)\b').firstMatch(flat);
  if (type != null) dir = type[1]!.toLowerCase() == 'debit' ? EntryDirection.debit : EntryDirection.credit;

  final lead = _leadRe.firstMatch(flat);
  if (lead == null && type == null) return null;

  // Amount: a currency-marked figure, else the figure after the type.
  SignedAmount? amount;
  final cur = RegExp(r'([+\-−]\s*)?(?:₹|INR|Rs\.?)\s*([\d,]+(?:\.\d{1,2})?)').firstMatch(flat);
  if (cur != null) {
    amount = parseAmount('${cur[1] ?? ''}${cur[2]}');
  } else if (type != null) {
    final after = RegExp(r'^\s*\S?\s*([\d,]+(?:\.\d{1,2})?)\b').firstMatch(flat.substring(type.end));
    if (after != null) amount = parseAmount(after[1]);
  }
  if (amount == null || amount.paise <= 0) return null;
  if (dir == null && amount.sign != 0) dir = amount.sign < 0 ? EntryDirection.debit : EntryDirection.credit;

  String payee = '';
  if (lead != null) {
    final (leadDir, _) = splitLead(lead[1]!);
    dir ??= leadDir;
    final rest = flat.substring(lead.end);
    final stop = _stop.firstMatch(' $rest');
    payee = tidyPayee(stop == null ? rest : rest.substring(0, (stop.start - 1).clamp(0, rest.length)));
    if (payee.isEmpty && lead[1]!.toLowerCase().contains('recharge')) payee = 'Mobile recharge';
    if (payee.isEmpty && lead[1]!.toLowerCase().contains('bill')) payee = 'Bill payment';
  }
  final vpa = findVpa(flat);
  if (payee.isEmpty) payee = vpa ?? 'Unknown';
  if (payee.length > 60) payee = payee.substring(0, 60).trim();

  final time = parseTimeOfDay(flat);
  final at = time == null ? day : DateTime(day.year, day.month, day.day, time.$1, time.$2, time.$3);

  final ref = RegExp(r'(?:UTR(?:\s*No)?|UPI\s*(?:Ref(?:erence)?|Transaction)\s*(?:No|ID|Id)?|Ref\s*No)\.?\s*[:#]?\s*(\d{10,})', caseSensitive: false)
          .firstMatch(flat)?[1] ??
      RegExp(r'Transaction\s*ID\s*[:#]?\s*([A-Z0-9]{8,})', caseSensitive: false).firstMatch(flat)?[1];

  final failed = RegExp(r'\b(Failed|Declined|Reversed|Pending)\b', caseSensitive: false).firstMatch(flat);
  return StatementEntry(
    payeeName: payee,
    payeeVpa: vpa,
    amountPaise: amount.paise,
    at: at,
    hasTime: time != null,
    direction: dir ?? EntryDirection.debit,
    status: failed == null ? EntryStatus.completed : statusFrom(failed[1]!),
    ref: ref,
  );
}
