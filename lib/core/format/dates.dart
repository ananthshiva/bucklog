import 'package:intl/intl.dart';

final _time = DateFormat('h:mm a', 'en_IN');
final _dayMonth = DateFormat('d MMM', 'en_IN');
final _dayMonthYear = DateFormat('d MMM yyyy', 'en_IN');
final _weekdayDayMonth = DateFormat('EEE, d MMM', 'en_IN');
final _monthYear = DateFormat('MMMM yyyy', 'en_IN');
final _month = DateFormat('MMMM', 'en_IN');

DateTime dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);

String formatTime(DateTime t) => _time.format(t);

/// "Today", "Yesterday", "Mon, 2 Dec", or "2 Dec 2025" outside this year.
String formatDay(DateTime t, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final d = dateOnly(t).difference(dateOnly(n)).inDays;
  if (d == 0) return 'Today';
  if (d == -1) return 'Yesterday';
  if (t.year != n.year) return _dayMonthYear.format(t);
  return _weekdayDayMonth.format(t);
}

/// "Today, 2:14 PM" / "Yesterday, 9:03 AM" / "Mon, 2 Dec, 7:40 PM".
String formatDayTime(DateTime t, {DateTime? now}) =>
    '${formatDay(t, now: now)}, ${formatTime(t)}';

String formatShortDate(DateTime t, {DateTime? now}) {
  final n = now ?? DateTime.now();
  return t.year == n.year ? _dayMonth.format(t) : _dayMonthYear.format(t);
}

String formatMonthYear(DateTime t) => _monthYear.format(t);
String formatMonth(DateTime t) => _month.format(t);

/// Label for a budget period: "December" for calendar months, or
/// "5 Dec – 4 Jan" when periods start on another day.
String formatPeriod(DateTime start, DateTime endExclusive, {DateTime? now}) {
  final last = endExclusive.subtract(const Duration(days: 1));
  final n = now ?? DateTime.now();
  if (start.day == 1) {
    return start.year == n.year ? formatMonth(start) : formatMonthYear(start);
  }
  return '${_dayMonth.format(start)} – ${_dayMonth.format(last)}';
}
