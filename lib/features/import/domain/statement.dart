/// What an imported statement holds, whichever app it came from. Plain Dart:
/// no Flutter, no database types, so the parsers run in tests and isolates.
library;

/// The app a statement came from.
enum StatementSource {
  paytm('Paytm', 'net.one97.paytm'),
  phonePe('PhonePe', 'com.phonepe.app'),
  googlePay('Google Pay', 'com.google.android.apps.nbu.paisa.user'),
  bucklog('Bucklog', null),
  other('Statement', null);

  const StatementSource(this.label, this.package);
  final String label;

  /// The UPI app's Android package, stored on imported payments like the
  /// app a Pay with UPI payment was handed to.
  final String? package;
}

enum EntryDirection { debit, credit }

enum EntryStatus { completed, failed, pending }

/// One line of a statement.
class StatementEntry {
  const StatementEntry({
    required this.payeeName,
    required this.amountPaise,
    required this.at,
    required this.direction,
    this.status = EntryStatus.completed,
    this.payeeVpa,
    this.ref,
    this.hasTime = true,
    this.note,
  });

  /// "Swiggy", "Ramesh Kumar". Never empty.
  final String payeeName;
  final String? payeeVpa;

  /// Always positive; [direction] says which way the money went.
  final int amountPaise;
  final DateTime at;

  /// False when the statement gives only a date: matching then compares
  /// days, not minutes.
  final bool hasTime;
  final EntryDirection direction;
  final EntryStatus status;

  /// The UPI reference (UTR/RRN) when the statement has one, otherwise the
  /// app's own transaction ID. Used to skip lines imported before.
  final String? ref;
  final String? note;

  bool get isExpense =>
      direction == EntryDirection.debit && status == EntryStatus.completed;

  /// The key stored on an imported payment. The 12-digit UPI reference is the
  /// same in every app, so a payment is recognised across statements.
  String get importKey {
    final r = ref?.trim();
    if (r != null && r.isNotEmpty) {
      return RegExp(r'^\d{12}$').hasMatch(r) ? 'upi:$r' : 'ref:${r.toUpperCase()}';
    }
    final t = at.toIso8601String();
    return 'line:$t|$amountPaise|${payeeName.toLowerCase()}';
  }

  @override
  String toString() =>
      'StatementEntry(${direction.name} ${status.name} $amountPaise $payeeName ${payeeVpa ?? ''} $at ref=$ref)';
}

/// A statement read from a file.
class ParsedStatement {
  const ParsedStatement({required this.source, required this.entries, this.format = '', this.unreadable = 0});

  final StatementSource source;
  final List<StatementEntry> entries;

  /// "Excel", "PDF", "Google Takeout": shown on the review screen.
  final String format;

  /// Lines that look like payments but couldn't be read. Shown on the review
  /// screen so a missed part of a statement doesn't go unnoticed.
  final int unreadable;

  Iterable<StatementEntry> get expenses => entries.where((e) => e.isExpense);
}

/// The file isn't a statement Bucklog can read. [message] is shown as is.
class StatementFormatException implements Exception {
  const StatementFormatException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// The PDF is locked. Thrown by the PDF text reader so the screen can ask.
class StatementPasswordException implements Exception {
  const StatementPasswordException({this.wrong = false});
  final bool wrong;
}
