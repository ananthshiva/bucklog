import 'dart:io';
import 'dart:typed_data';

import 'package:bucklog/features/import/domain/pdf_statement.dart';
import 'package:bucklog/features/import/domain/statement.dart';
import 'package:bucklog/services/pdf/pdf_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart';

/// The PDFs are made by fixtures/make_pdfs.py. This runs the real PDF text
/// reader (PDFium), so the order it returns text in is tested too.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Pdfrx.cacheDirectoryPath = Directory.systemTemp.path;
  Uint8List fixture(String name) => File('test/import/fixtures/$name').readAsBytesSync();

  test('PhonePe-style PDF', () async {
    final text = await readPdfText(fixture('phonepe.pdf'));
    final s = parsePdfStatementText(text);
    expect(s.source, StatementSource.phonePe);
    expect(s.entries.map((e) => (e.amountPaise, e.direction, e.payeeName)), [
      (24900, EntryDirection.debit, 'SWIGGY LIMITED'),
      (50000, EntryDirection.credit, 'Asha Rao'),
      (120050, EntryDirection.debit, 'Ravi Kumar'),
    ]);
    expect(s.entries.first.at, DateTime(2026, 12, 6, 22, 15));
    expect(s.entries.first.ref, '633412345678');
  });

  test('Google Pay-style PDF', () async {
    final s = parsePdfStatementText(await readPdfText(fixture('gpay.pdf')));
    expect(s.source, StatementSource.googlePay);
    expect(s.expenses.single.payeeName, 'Sharma Store');
    expect(s.expenses.single.at, DateTime(2026, 12, 6, 14, 5));
  });

  test('a locked PDF asks for its password', () async {
    final bytes = fixture('phonepe-locked.pdf');
    await expectLater(readPdfText(bytes), throwsA(isA<StatementPasswordException>().having((e) => e.wrong, 'wrong', false)));
    await expectLater(readPdfText(bytes, password: 'nope'), throwsA(isA<StatementPasswordException>().having((e) => e.wrong, 'wrong', true)));
    expect(parsePdfStatementText(await readPdfText(bytes, password: '9876')).entries, hasLength(3));
  });

  test('a 245-page Paytm-style PDF: every row is read', () async {
    final text = await readPdfText(fixture('paytm-long.pdf'));
    final s = parsePdfStatementText(text);
    expect(s.source, StatementSource.paytm);
    expect(s.entries, hasLength(245 * 6));
    expect(s.unreadable, 0);
    expect(s.entries.where((e) => e.at.year != 2026), isEmpty);
    expect(s.entries[1].at.hour, 10);
    expect(s.entries[1].payeeName, 'Shop 1');
    expect(s.entries[1].ref, '600000000001');
    expect(s.expenses, hasLength(245 * 6 - 294));
  });
}
