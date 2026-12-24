/// Statements that are tables (Paytm's Excel statement, CSV exports): finds
/// the header row, works out which column is which, and reads each row.
library;

import 'parse_util.dart';
import 'statement.dart';
import 'table_readers.dart';

enum _Col { date, time, payee, counterparty, amount, debit, credit, type, status, ref, txnId, note, refundOf }

/// Header text → column role. Checked in order; the first match wins, and
/// each role is taken by the first column that has it.
final _roles = <(RegExp, _Col)>[
  (RegExp(r'^(transaction |txn |value |posting )?date( ?(&|and) ?time)?$|^date/time$|^datetime$'), _Col.date),
  (RegExp(r'^(transaction |txn )?time( ?stamp)?$'), _Col.time),
  (RegExp(r'^other transaction details|upi id|^vpa$|^payee (upi|vpa)|^upi id$|^counterparty|a/c no'), _Col.counterparty),
  (RegExp(r'^(transaction details|description|narration|details|particulars|payee|paid to|merchant( name)?|name|beneficiary|to)$'), _Col.payee),
  (RegExp(r'^(withdrawal|debit)( amt\.?| amount| \(inr\)| \(₹\))?$|^dr( amount)?$|^amount debited$'), _Col.debit),
  (RegExp(r'^(deposit|credit)( amt\.?| amount| \(inr\)| \(₹\))?$|^cr( amount)?$|^amount credited$'), _Col.credit),
  (RegExp(r'^(transaction |txn )?amount( \(inr\)| \(₹\)| \(rs\.?\)|\(₹\)|\(inr\))?$|^amt$|^value$'), _Col.amount),
  (RegExp(r'^(transaction |txn )?type$|^dr ?/ ?cr$|^cr ?/ ?dr$|^debit ?/ ?credit$'), _Col.type),
  (RegExp(r'^(transaction |txn )?status$'), _Col.status),
  (RegExp(r'^(upi )?ref(erence)?\.? ?(no\.?|number|id)?$|^utr( no\.?| number)?$|^rrn$|^upi (ref|transaction id|txn id)'), _Col.ref),
  (RegExp(r'^(transaction|txn|order) ?id$|^order id$'), _Col.txnId),
  (RegExp(r'^(remarks?|comments?|notes?|note & tags|tags)$'), _Col.note),
  (RegExp(r'^refund of$'), _Col.refundOf),
];

String _norm(String h) => squash(h.toLowerCase().replaceAll('_', ' ').replaceAll('\n', ' '));

Map<_Col, int> _rolesFor(List<String> header) {
  final map = <_Col, int>{};
  for (final (i, raw) in header.indexed) {
    final h = _norm(raw);
    if (h.isEmpty) continue;
    for (final (re, role) in _roles) {
      if (re.hasMatch(h)) {
        map.putIfAbsent(role, () => i);
        break;
      }
    }
  }
  // A lone "Time" column holding the full date and time (Google's CSV).
  if (!map.containsKey(_Col.date) && map.containsKey(_Col.time)) {
    map[_Col.date] = map.remove(_Col.time)!;
  }
  return map;
}

bool _usable(Map<_Col, int> r) =>
    r.containsKey(_Col.date) &&
    (r.containsKey(_Col.amount) || r.containsKey(_Col.debit));

/// Reads every sheet and returns the entries of the sheets that look like
/// statements. Throws [StatementFormatException] if none does.
ParsedStatement parseTabularStatement(
  List<Sheet> sheets, {
  String fileName = '',
  required String format,
}) {
  final entries = <StatementEntry>[];
  var source = StatementSource.other;
  var found = false;
  var unreadable = 0;
  for (final sheet in sheets) {
    // The header is within the first rows; Paytm puts an account summary above.
    var headerAt = -1;
    Map<_Col, int> roles = const {};
    for (var i = 0; i < sheet.length && i < 40; i++) {
      final r = _rolesFor(sheet[i]);
      if (_usable(r) && r.length > roles.length) {
        roles = r;
        headerAt = i;
      }
    }
    if (headerAt < 0) continue;
    found = true;
    final header = sheet[headerAt].map(_norm).toList();
    final above = sheet.take(headerAt).expand((r) => r).join(' ').toLowerCase();
    final s = _detectSource(header, above, fileName);
    if (source == StatementSource.other) source = s;
    for (final row in sheet.skip(headerAt + 1)) {
      final e = _entry(row, roles);
      if (e != null) {
        entries.add(e);
      } else if (_cell(row, roles[_Col.date]).isNotEmpty &&
          [_Col.amount, _Col.debit, _Col.credit].any((c) => (parseAmount(_cell(row, roles[c]))?.paise ?? 0) > 0)) {
        // A row with a date and an amount that still didn't read.
        unreadable++;
      }
    }
  }
  if (!found) {
    throw const StatementFormatException(
      'Bucklog couldn\'t find a Date and an Amount column in this file.',
    );
  }
  return ParsedStatement(source: source, entries: entries, format: format, unreadable: unreadable);
}

StatementSource _detectSource(List<String> header, String above, String fileName) {
  final f = fileName.toLowerCase();
  final all = '${header.join('|')} $above $f';
  if (header.contains('my share') && header.contains('refund of')) return StatementSource.bucklog;
  if (all.contains('paytm') || header.any((h) => h.startsWith('other transaction details')) || header.contains('your account')) {
    return StatementSource.paytm;
  }
  if (all.contains('phonepe')) return StatementSource.phonePe;
  if (all.contains('google pay') || f.contains('gpay') || f.startsWith('transactions_') ||
      (header.contains('product') && header.contains('payment method'))) {
    return StatementSource.googlePay;
  }
  return StatementSource.other;
}

String _cell(List<String> row, int? i) => i == null || i >= row.length ? '' : row[i].trim();

/// Opening words that say which way the money went, and are not part of the
/// payee's name.
final _debitLead = RegExp(
  r'^(paid to|paid for|payment to|payment for|money sent to|sent to|transfer(red)? to|bill paid( to| for)?|recharge(d)? (of|for)|mobile recharged?|paid)\b[\s:\-]*',
  caseSensitive: false,
);
final _creditLead = RegExp(
  r'^(received from|money received from|refund (from|of|for)|refund|cashback( from| received)?|added to|reversal|credited|money added|received)\b[\s:\-]*',
  caseSensitive: false,
);

/// Splits "Paid to Swiggy" into (debit, "Swiggy"). Direction is null when
/// the words don't say.
(EntryDirection?, String) splitLead(String description) {
  final d = squash(description);
  final c = _creditLead.firstMatch(d);
  if (c != null) return (EntryDirection.credit, d.substring(c.end));
  final m = _debitLead.firstMatch(d);
  if (m != null) return (EntryDirection.debit, d.substring(m.end));
  return (null, d);
}

EntryStatus statusFrom(String s) {
  final t = s.toLowerCase();
  if (RegExp(r'fail|declin|cancel|reject|revers|unsuccess|expired|timed? ?out').hasMatch(t)) return EntryStatus.failed;
  if (RegExp(r'pending|process|initiat|in progress|awaiting|deemed').hasMatch(t)) return EntryStatus.pending;
  return EntryStatus.completed;
}

StatementEntry? _entry(List<String> row, Map<_Col, int> roles) {
  final dateText = _cell(row, roles[_Col.date]);
  final timeText = _cell(row, roles[_Col.time]);
  DateTime? at;
  var hasTime = false;
  final serial = excelSerialDate(dateText);
  if (serial != null) {
    at = serial;
    hasTime = serial.hour + serial.minute + serial.second > 0;
  } else {
    final d = parseLooseDate(dateText);
    if (d == null) return null;
    at = d.at;
    hasTime = d.hasTime;
  }
  if (timeText.isNotEmpty) {
    final frac = double.tryParse(timeText);
    if (frac != null && frac >= 0 && frac < 1) {
      final secs = (frac * 86400).round();
      at = DateTime(at.year, at.month, at.day, secs ~/ 3600, secs % 3600 ~/ 60, secs % 60);
      hasTime = true;
    } else {
      final t = parseTimeOfDay(timeText);
      if (t != null) {
        at = DateTime(at.year, at.month, at.day, t.$1, t.$2, t.$3);
        hasTime = true;
      }
    }
  }

  EntryDirection? dir;
  int? paise;
  final debit = parseAmount(_cell(row, roles[_Col.debit]));
  final credit = parseAmount(_cell(row, roles[_Col.credit]));
  if (debit != null && debit.paise > 0) {
    dir = EntryDirection.debit;
    paise = debit.paise;
  } else if (credit != null && credit.paise > 0) {
    dir = EntryDirection.credit;
    paise = credit.paise;
  } else {
    final a = parseAmount(_cell(row, roles[_Col.amount]));
    if (a == null) return null;
    paise = a.paise;
    if (a.sign < 0) dir = EntryDirection.debit;
    if (a.sign > 0) dir = EntryDirection.credit;
  }
  if (paise <= 0) return null;

  final type = _cell(row, roles[_Col.type]).toLowerCase();
  if (type.isNotEmpty) {
    if (RegExp(r'^(cr|credit|credited|received|refund|deposit|in)\b').hasMatch(type)) dir = EntryDirection.credit;
    if (RegExp(r'^(dr|debit|debited|paid|sent|payment|withdrawal|out)\b').hasMatch(type)) dir = EntryDirection.debit;
  }

  final rawPayee = _cell(row, roles[_Col.payee]);
  final counterparty = _cell(row, roles[_Col.counterparty]);
  final (leadDir, rest) = splitLead(rawPayee);
  dir ??= leadDir;
  if (_cell(row, roles[_Col.refundOf]).isNotEmpty) dir = EntryDirection.credit;

  final vpa = findVpa(counterparty) ?? findVpa(rawPayee);
  var name = tidyPayee(rest);
  if (name.isEmpty) name = vpa ?? (counterparty.isNotEmpty ? squash(counterparty) : 'Unknown');

  final refText = _cell(row, roles[_Col.ref]);
  final txnText = _cell(row, roles[_Col.txnId]);
  final upi = RegExp(r'\d{12}').firstMatch(refText.replaceAll(RegExp(r"[\s']"), ''))?.group(0);
  final ref = upi ?? (refText.isNotEmpty ? refText.replaceAll("'", '') : (txnText.isNotEmpty ? txnText : null));

  final note = _cell(row, roles[_Col.note]);
  return StatementEntry(
    payeeName: name,
    payeeVpa: vpa,
    amountPaise: paise,
    at: at,
    hasTime: hasTime,
    direction: dir ?? EntryDirection.debit,
    status: statusFrom(_cell(row, roles[_Col.status])),
    ref: ref,
    note: note.isEmpty || note.startsWith('#') && !note.contains(' ') ? null : note,
  );
}
