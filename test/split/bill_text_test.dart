import 'package:bucklog/features/split/domain/bill_text.dart';
import 'package:bucklog/features/split/domain/split_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rows rebuilt from OCR blocks by height', () {
    final rows = rowsFromOcr(const [
      OcrLine('280.00', left: 300, top: 101, right: 340, bottom: 119),
      OcrLine('Paneer Tikka', left: 10, top: 100, right: 120, bottom: 120),
      OcrLine('Butter Naan  2', left: 10, top: 130, right: 140, bottom: 150),
      OcrLine('90.00', left: 300, top: 131, right: 340, bottom: 149),
    ]);
    expect(rows, ['Paneer Tikka  280.00', 'Butter Naan  2  90.00']);
  });

  test('a typical restaurant bill', () {
    final b = parseBillLines(const [
      'THE GOOD TABLE',
      'GSTIN 29ABCDE1234F1Z5',
      'Bill No 1043   Table 7',
      'Date 18/12/2026',
      'Item  Qty  Rate  Amount',
      'PANEER TIKKA  1  280.00  280.00',
      'Butter Naan  4  45.00  180.00',
      'Fresh Lime Soda  3  90.00  270.00',
      'Sub Total  730.00',
      'CGST 2.5%  18.25',
      'SGST 2.5%  18.25',
      'Service Charge 5%  36.50',
      'Round Off  0.00',
      'Grand Total  803.00',
      'Paid by UPI  803.00',
      'Thank you, visit again',
    ]);
    expect(b.items, const [
      BillItem(name: 'Paneer Tikka', pricePaise: 28000),
      BillItem(name: 'Butter Naan', qty: 4, pricePaise: 18000),
      BillItem(name: 'Fresh Lime Soda', qty: 3, pricePaise: 27000),
    ]);
    expect(b.taxPaise, 3650);
    expect(b.servicePaise, 3650);
    expect(b.totalPaise, 80300);
    expect(b.hasMismatch, isFalse);
  });

  test('a misread line shows as a mismatch', () {
    final b = parseBillLines(const ['Dosa  120', 'Coffee  6O', 'Total  180']);
    expect(b.items.map((i) => i.name), ['Dosa']);
    expect(b.mismatchPaise, -6000);
    expect(b.hasMismatch, isTrue);
  });

  test('indian grouping and rupee signs', () {
    final b = parseBillLines(const ['Whisky bottle  ₹1,250.00', 'Net Amount  Rs. 1,250']);
    expect(b.items.single.pricePaise, 125000);
    expect(b.totalPaise, 125000);
  });
}
