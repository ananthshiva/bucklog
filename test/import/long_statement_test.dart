import 'package:bucklog/features/import/domain/pdf_statement.dart';
import 'package:bucklog/features/import/domain/table_readers.dart';
import 'package:bucklog/features/import/domain/tabular_statement.dart';
import 'package:flutter_test/flutter_test.dart';

/// Text of a long Paytm PDF: every page repeats a header holding the
/// statement period (with a year), and rows carry only day and month.
String paytmPages({required int pages, int perPage = 6, bool timeOnDateLine = true}) {
  final b = StringBuffer();
  var n = 0;
  for (var p = 0; p < pages; p++) {
    b.writeln("Paytm Statement for 1 JAN'26 - 31 DEC'26");
    b.writeln('Passbook Payments History');
    b.writeln('Date & Time Transaction Details Notes & Tags Your Account Amount');
    for (var r = 0; r < perPage; r++, n++) {
      final day = 28 - (n ~/ 6) % 28;
      final month = 12 - (n ~/ 168) % 12;
      final mon = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][month - 1];
      final hour = 8 + r * 2; // 8 AM to 6 PM: hours of two digits too
      final time = '${hour > 12 ? hour - 12 : hour}:${(n * 7) % 60}'.padRight(4, '0');
      final ap = hour >= 12 ? 'PM' : 'AM';
      if (timeOnDateLine) {
        b.writeln('$day $mon $time $ap');
      } else {
        b.writeln('$day $mon');
        b.writeln('$time $ap');
      }
      if (n % 5 == 0) {
        b.writeln('Received from Friend $n');
        b.writeln('UPI Ref No: ${600000000000 + n}');
        b.writeln('HDFC Bank - 34 + Rs.${100 + n}');
      } else {
        b.writeln('Paid to Shop $n');
        b.writeln('UPI ID: shop$n@ybl on HDFC Bank');
        b.writeln('UPI Ref No: ${600000000000 + n}');
        b.writeln('#Food HDFC Bank - 34 - Rs.${(10 + n)}.50');
      }
    }
    b.writeln('Page ${p + 1} of $pages');
    b.writeln('For any queries, contact Paytm customer care on 0120-4456456');
  }
  return b.toString();
}

void main() {
  for (final sameLine in [true, false]) {
    test('every row of a 245-page Paytm PDF is read (time ${sameLine ? 'on' : 'below'} the date line)', () {
      final s = parsePdfStatementText(paytmPages(pages: 245, timeOnDateLine: sameLine));
      expect(s.entries, hasLength(245 * 6));
      expect(s.unreadable, 0);
      expect(s.entries.where((e) => e.at.year != 2026), isEmpty);
      final third = s.entries[2];
      expect(third.payeeName, 'Shop 2');
      expect(third.amountPaise, 1250);
      expect(third.at.hour, 12);
      expect(s.expenses, hasLength(245 * 6 - (245 * 6 / 5).ceil()));
    });
  }

  test('rows that can\'t be read are counted', () {
    const text = '''Dec 06, 2026
10:15 pm
Paid to SWIGGY DEBIT ₹249
UTR No. 633412345678
Dec 05, 2026
Paid to Somewhere DEBIT
Dec 04, 2026
08:00 am
Paid to Chai Point DEBIT ₹20''';
    final s = parsePdfStatementText(text);
    expect(s.entries, hasLength(2));
    expect(s.unreadable, 1);
  });

  test('spreadsheet rows with a date and amount that don\'t read are counted', () {
    final s = parseTabularStatement([readCsv('Date,Details,Amount\n06/12/2026,Paid to A,-10\n99/99/2026,Paid to B,-20\n,,\n')], format: 'CSV');
    expect(s.entries, hasLength(1));
    expect(s.unreadable, 1);
  });
}
