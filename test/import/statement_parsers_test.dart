import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:bucklog/features/import/domain/parse_util.dart';
import 'package:bucklog/features/import/domain/pdf_statement.dart';
import 'package:bucklog/features/import/domain/statement.dart';
import 'package:bucklog/features/import/domain/statement_reader.dart';
import 'package:bucklog/features/import/domain/table_readers.dart';
import 'package:bucklog/features/import/domain/tabular_statement.dart';
import 'package:bucklog/features/import/domain/takeout_statement.dart';
import 'package:flutter_test/flutter_test.dart';

Future<String> _noPdf(Uint8List b, {String? password}) async => throw UnimplementedError();

void main() {
  group('amounts and dates', () {
    test('amounts carry their sign', () {
      expect(parseAmount('₹1,249.50')!.paise, 124950);
      expect(parseAmount('- Rs.249')!.sign, -1);
      expect(parseAmount('+₹500')!.sign, 1);
      expect(parseAmount('249.00 Dr')!.sign, -1);
      expect(parseAmount('INR 99')!.paise, 9900);
      expect(parseAmount('249.0000000001')!.paise, 24900);
      expect(parseAmount('—'), isNull);
    });

    test('dates in the ways apps write them', () {
      expect(parseLooseDate('06/12/2026')!.at, DateTime(2026, 12, 6));
      expect(parseLooseDate('06/12/2026')!.hasTime, isFalse);
      expect(parseLooseDate('Dec 06, 2026 10:15 pm')!.at, DateTime(2026, 12, 6, 22, 15));
      expect(parseLooseDate('6 Dec 2026, 14:05:23 IST')!.at, DateTime(2026, 12, 6, 14, 5, 23));
      expect(parseLooseDate('Dec 6, 2026, 2:05:23 PM IST')!.at, DateTime(2026, 12, 6, 14, 5, 23));
      expect(parseLooseDate('06Dec,2026')!.at, DateTime(2026, 12, 6));
      expect(parseLooseDate('2026-12-06 22:15:30')!.at, DateTime(2026, 12, 6, 22, 15, 30));
      expect(parseLooseDate('6 Mayank 2026'), isNull);
      expect(parseLooseDate('30 Nov 10:15 PM'), isNull); // no year, not 2010
      expect(parseLooseDate("6-Dec-26")!.at, DateTime(2026, 12, 6));
      expect(parseLooseDate("1 DEC'26")!.at, DateTime(2026, 12, 1));
      expect(parseLooseDate('2026-12-06T16:45:00Z')!.at, DateTime.utc(2026, 12, 6, 16, 45).toLocal());
    });

    test('UPI IDs, not e-mail addresses', () {
      expect(findVpa('UPI ID: swiggy.stores@icici on HDFC'), 'swiggy.stores@icici');
      expect(findVpa('ravi@gmail.com'), isNull);
    });
  });

  group('Paytm Excel statement', () {
    // The layout of Paytm's "Download Statement" Excel file: a summary at the
    // top, then one row per payment with a signed amount.
    final sheet = <List<String>>[
      ['Paytm UPI Statement'],
      ['Test User', '', '1 Nov 2026 - 30 Nov 2026'],
      [],
      ['Date', 'Time', 'Transaction Details', 'Other Transaction Details (UPI ID or A/c No)', 'Your Account', 'Amount', 'UPI Ref No.', 'Order ID', 'Remarks', 'Tags', 'Comment'],
      ['30/11/2026', '21:14:05', 'Paid to Swiggy', 'swiggy.stores@icici', 'HDFC Bank - 34', '-249.00', '633412345678', '', '', '#🍕 Food', ''],
      ['30/11/2026', '09:02:11', 'Received from Asha Rao', 'asha@okaxis', 'HDFC Bank - 34', '+500.00', '633412345679', '', '', '', ''],
      ['29/11/2026', '18:40:00', 'Money sent to Ravi Kumar', 'ravi.k@ybl', 'HDFC Bank - 34', '-1,200.50', '633412345680', '', 'rent share', '', ''],
      ['', '', '', '', '', '', '', '', '', '', ''],
    ];

    test('reads debits and credits', () {
      final s = parseTabularStatement([sheet], fileName: 'Paytm_UPI_Statement.xlsx', format: 'Excel');
      expect(s.source, StatementSource.paytm);
      expect(s.entries, hasLength(3));
      final swiggy = s.entries[0];
      expect(swiggy.payeeName, 'Swiggy');
      expect(swiggy.payeeVpa, 'swiggy.stores@icici');
      expect(swiggy.amountPaise, 24900);
      expect(swiggy.at, DateTime(2026, 11, 30, 21, 14, 5));
      expect(swiggy.isExpense, isTrue);
      expect(swiggy.importKey, 'upi:633412345678');
      expect(s.entries[1].direction, EntryDirection.credit);
      expect(s.entries[2].payeeName, 'Ravi Kumar');
      expect(s.entries[2].amountPaise, 120050);
      expect(s.entries[2].note, 'rent share');
      expect(s.expenses, hasLength(2));
    });

    test('reads the same rows from a real .xlsx file', () async {
      final bytes = _xlsx(sheet);
      final s = await readStatement(bytes, 'statement.xlsx', pdfText: _noPdf);
      expect(s.format, 'Excel');
      expect(s.entries.map((e) => e.amountPaise), [24900, 50000, 120050]);
      expect(s.entries.first.at, DateTime(2026, 11, 30, 21, 14, 5));
    });

    test('dates stored as spreadsheet numbers', () {
      final s = parseTabularStatement([
        [
          ['Date', 'Time', 'Transaction Details', 'Amount'],
          ['46356', '0.5', 'Paid to Tea Stall', '-20'],
        ],
      ], format: 'Excel');
      expect(s.entries.single.at, DateTime(2026, 11, 30, 12));
    });
  });

  test('a bank-style CSV with Debit and Credit columns', () async {
    const csv = 'Txn Date,Narration,Debit,Credit,Status\r\n'
        '"05-12-2026","UPI/633400000001/Paid to Chai Point",45.00,,SUCCESS\r\n'
        '05-12-2026,Refund from Amazon,,300,SUCCESS\r\n'
        '04-12-2026,"Paid to Metro, Card",60,,FAILED\r\n';
    final s = await readStatement(Uint8List.fromList(utf8.encode(csv)), 'x.csv', pdfText: _noPdf);
    expect(s.entries, hasLength(3));
    expect(s.entries[0].isExpense, isTrue);
    expect(s.entries[0].hasTime, isFalse);
    expect(s.entries[1].direction, EntryDirection.credit);
    expect(s.entries[2].status, EntryStatus.failed);
    expect(s.entries[2].payeeName, 'Metro, Card');
  });

  test('a file without a date and amount column is refused', () {
    expect(
      () => parseTabularStatement([readCsv('a,b\n1,2\n')], format: 'CSV'),
      throwsA(isA<StatementFormatException>()),
    );
  });

  group('Google Takeout', () {
    const html = '''<!DOCTYPE html><html><body><div class="mdl-grid">
<div class="outer-cell mdl-cell mdl-cell--12-col mdl-shadow--2dp"><div class="mdl-grid"><div class="header-cell mdl-cell mdl-cell--12-col"><p class="mdl-typography--title">Google Pay<br></p></div><div class="content-cell mdl-cell mdl-cell--6-col mdl-typography--body-1">Paid &#8377;340.00 to Sharma Store using Bank Account XXXXXX1234<br>6 Dec 2026, 14:05:23 IST<br></div><div class="content-cell mdl-cell mdl-cell--6-col mdl-typography--body-1 mdl-typography--text-right"></div><div class="content-cell mdl-cell mdl-cell--12-col mdl-typography--caption"><b>Products:</b><br>&emsp;Google Pay<br><b>Details:</b><br>&emsp;Completed<br></div></div></div>
<div class="outer-cell mdl-cell mdl-cell--12-col mdl-shadow--2dp"><div class="mdl-grid"><div class="header-cell mdl-cell mdl-cell--12-col"><p class="mdl-typography--title">Google Pay<br></p></div><div class="content-cell mdl-cell mdl-cell--6-col mdl-typography--body-1">Sent ₹1,000.00 to Ravi using Bank Account XXXXXX1234<br>5 Dec 2026, 20:00:00 IST<br></div><div class="content-cell mdl-cell mdl-cell--12-col mdl-typography--caption"><b>Products:</b><br>&emsp;Google Pay<br><b>Details:</b><br>&emsp;Failed<br></div></div></div>
<div class="outer-cell mdl-cell mdl-cell--12-col mdl-shadow--2dp"><div class="mdl-grid"><div class="header-cell mdl-cell mdl-cell--12-col"><p class="mdl-typography--title">Google Pay<br></p></div><div class="content-cell mdl-cell mdl-cell--6-col mdl-typography--body-1">Received ₹250.00<br>4 Dec 2026, 08:00:00 IST<br></div><div class="content-cell mdl-cell mdl-cell--12-col mdl-typography--caption"><b>Products:</b><br>&emsp;Google Pay<br><b>Details:</b><br>&emsp;Completed<br></div></div></div>
<div class="outer-cell mdl-cell mdl-cell--12-col mdl-shadow--2dp"><div class="mdl-grid"><div class="header-cell mdl-cell mdl-cell--12-col"><p class="mdl-typography--title">Google Pay<br></p></div><div class="content-cell mdl-cell mdl-cell--6-col mdl-typography--body-1">Requested ₹100.00 from Asha<br>3 Dec 2026, 08:00:00 IST<br></div></div></div>
</div></body></html>''';

    test('My Activity.html', () {
      final s = parseGPayActivityHtml(html);
      expect(s.source, StatementSource.googlePay);
      expect(s.entries, hasLength(3));
      final first = s.entries.first;
      expect(first.payeeName, 'Sharma Store');
      expect(first.amountPaise, 34000);
      expect(first.at, DateTime(2026, 12, 6, 14, 5, 23));
      expect(first.isExpense, isTrue);
      expect(s.entries[1].status, EntryStatus.failed);
      expect(s.entries[2].direction, EntryDirection.credit);
      expect(s.expenses, hasLength(1));
    });

    test('My Activity.json', () {
      final json = jsonEncode([
        {
          'header': 'Google Pay',
          'title': 'Paid ₹120.00 to Chai Point using Bank Account XXXXXX1234',
          'time': '2026-12-06T08:35:23.123Z',
          'products': ['Google Pay'],
          'details': [{'name': 'Completed'}],
        },
        {'header': 'Google Pay', 'title': 'Received ₹50.00 from Ravi', 'time': '2026-12-05T08:35:23Z'},
      ]);
      final s = parseGPayActivityJson(json);
      expect(s.entries, hasLength(2));
      expect(s.entries.first.at, DateTime.utc(2026, 12, 6, 8, 35, 23, 123).toLocal());
      expect(s.expenses.single.payeeName, 'Chai Point');
    });

    test('a Takeout .zip', () async {
      final a = Archive()
        ..add(ArchiveFile.string('Takeout/archive_browser.html', '<html></html>'))
        ..add(ArchiveFile.string('Takeout/Google Pay/My Activity/My Activity.html', html));
      final bytes = Uint8List.fromList(ZipEncoder().encodeBytes(a));
      final s = await readStatement(bytes, 'takeout-20261206.zip', pdfText: _noPdf);
      expect(s.format, 'Google Takeout');
      expect(s.expenses.single.payeeName, 'Sharma Store');
    });
  });

  group('PDF statements (their text)', () {
    test('PhonePe', () {
      // Text as a PDF reader gets it from PhonePe's statement.
      const text = '''Transaction Statement for 98XXXXXX10
Dec 01, 2026 - Dec 06, 2026
Date Transaction Details Type Amount
Dec 06, 2026
10:15 pm
Paid to SWIGGY LIMITED DEBIT ₹249
Transaction ID T2612062215123456789
UTR No. 633412345678
Paid by XXXXXX1234
Dec 05, 2026
08:02 am
Received from Asha Rao CREDIT ₹500
Transaction ID T2612050802123456789
UTR No. 633412345600
Credited to XXXXXX1234
Dec 04, 2026
07:30 pm
Paid to Ravi Kumar DEBIT ₹1,200.50
Transaction ID T2612041930123456789
UTR No. 633412345601
Paid by XXXXXX1234
Page 1 of 1
This is a system generated statement. For any queries, contact PhonePe support.''';
      final s = parsePdfStatementText(text);
      expect(s.source, StatementSource.phonePe);
      expect(s.entries, hasLength(3));
      final e = s.entries.first;
      expect(e.payeeName, 'SWIGGY LIMITED');
      expect(e.amountPaise, 24900);
      expect(e.at, DateTime(2026, 12, 6, 22, 15));
      expect(e.ref, '633412345678');
      expect(e.isExpense, isTrue);
      expect(s.entries[1].direction, EntryDirection.credit);
      expect(s.entries[2].amountPaise, 120050);
      expect(s.entries[2].payeeName, 'Ravi Kumar');
    });

    test('PhonePe, fields in another order', () {
      const text = '''Date Transaction Details Type Amount
Dec 06, 2026 Paid to Chai Point DEBIT INR 45.00
10:15 AM Transaction ID : T2612061015 UTR No : 633400000009 Debited from XX1234''';
      final e = parsePdfStatementText(text).entries.single;
      expect(e.payeeName, 'Chai Point');
      expect(e.amountPaise, 4500);
      expect(e.at, DateTime(2026, 12, 6, 10, 15));
      expect(e.ref, '633400000009');
    });

    test('Google Pay app statement, words run together', () {
      const text = '''Google Pay
Transaction statement period 01 November 2026 - 30 November 2026
06Dec,2026Paidto SharmaStore ₹340 02:05PM UPITransactionID: 633499999999 Paidby HDFCBank 1234
05Dec,2026Receivedfrom AshaRao ₹100 09:00AM UPITransactionID: 633499999998 Paidto HDFCBank 1234''';
      final s = parsePdfStatementText(text);
      expect(s.source, StatementSource.googlePay);
      expect(s.entries, hasLength(2));
      final e = s.entries.first;
      expect(e.payeeName, 'SharmaStore');
      expect(e.amountPaise, 34000);
      expect(e.at, DateTime(2026, 12, 6, 14, 5));
      expect(e.ref, '633499999999');
      expect(s.entries[1].direction, EntryDirection.credit);
    });

    test('Paytm PDF, rows without a year', () {
      const text = '''Paytm Statement for 1 NOV'26 - 30 NOV'26
Date & Time Transaction Details Notes & Tags Your Account Amount
30 Nov
9:14 PM
Paid to Swiggy
UPI ID: swiggy.stores@icici on HDFC Bank
UPI Ref No: 633412345678
#Food HDFC Bank - 34 - Rs.249
29 Nov
6:40 PM
Received from Asha
UPI Ref No: 633412345679
HDFC Bank - 34 + Rs.500''';
      final s = parsePdfStatementText(text);
      expect(s.source, StatementSource.paytm);
      expect(s.entries, hasLength(2));
      expect(s.entries.first.at, DateTime(2026, 11, 30, 21, 14));
      expect(s.entries.first.payeeName, 'Swiggy');
      expect(s.entries.first.payeeVpa, 'swiggy.stores@icici');
      expect(s.entries.first.amountPaise, 24900);
      expect(s.entries.first.isExpense, isTrue);
      expect(s.entries[1].direction, EntryDirection.credit);
    });

    test('a PDF without text', () {
      expect(() => parsePdfStatementText('  '), throwsA(isA<StatementFormatException>()));
    });
  });

  test('old .xls files get a clear message', () {
    expect(
      readStatement(Uint8List.fromList([0xD0, 0xCF, 0x11, 0xE0, 0, 0]), 'a.xls', pdfText: _noPdf),
      throwsA(isA<StatementFormatException>()),
    );
  });
}

/// A minimal .xlsx with shared strings, as Excel writes them.
Uint8List _xlsx(List<List<String>> rows) {
  final strings = <String>[];
  String col(int i) => String.fromCharCode(65 + i);
  String esc(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;');
  final sheetRows = StringBuffer();
  for (final (r, row) in rows.indexed) {
    sheetRows.write('<row r="${r + 1}">');
    for (final (c, v) in row.indexed) {
      if (v.isEmpty) continue;
      final ref = '${col(c)}${r + 1}';
      final n = num.tryParse(v);
      if (n != null && !v.startsWith('+')) {
        sheetRows.write('<c r="$ref"><v>$v</v></c>');
      } else {
        strings.add(v);
        sheetRows.write('<c r="$ref" t="s"><v>${strings.length - 1}</v></c>');
      }
    }
    sheetRows.write('</row>');
  }
  final a = Archive()
    ..add(ArchiveFile.string('[Content_Types].xml', '<Types/>'))
    ..add(ArchiveFile.string('xl/workbook.xml',
        '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="Passbook" sheetId="1" r:id="rId1"/></sheets></workbook>'))
    ..add(ArchiveFile.string('xl/_rels/workbook.xml.rels',
        '<Relationships><Relationship Id="rId1" Target="worksheets/sheet1.xml"/></Relationships>'))
    ..add(ArchiveFile.string('xl/sharedStrings.xml',
        '<sst>${strings.map((s) => '<si><t>${esc(s)}</t></si>').join()}</sst>'))
    ..add(ArchiveFile.string('xl/worksheets/sheet1.xml', '<worksheet><sheetData>$sheetRows</sheetData></worksheet>'));
  return Uint8List.fromList(ZipEncoder().encodeBytes(a));
}
