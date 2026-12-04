import 'package:bucklog/core/money/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Indian grouping, paise only when present', () {
    expect(formatRupees(12345600), '₹1,23,456');
    expect(formatRupees(34050), '₹340.50');
    expect(formatRupees(5), '₹0.05');
    expect(formatRupees(-21000), '−₹210');
    expect(formatRupees(21000, sign: true), '+₹210');
  });

  test('compact', () {
    expect(formatRupeesCompact(95000), '₹950');
    expect(formatRupeesCompact(1240000), '₹12.4K');
    expect(formatRupeesCompact(12000000), '₹1.2L');
  });

  test('parsing', () {
    expect(parseRupeesToPaise('1'), 100);
    expect(parseRupeesToPaise('1.5'), 150);
    expect(parseRupeesToPaise('1,250.05'), 125005);
    expect(parseRupeesToPaise('1.'), 100);
    expect(parseRupeesToPaise('abc'), isNull);
    expect(parseRupeesToPaise('1.234'), isNull);
    expect(parseRupeesToPaise('-5'), isNull);
    expect(paiseToDecimal(5), '0.05');
    expect(paiseToEditable(34000), '340');
  });
}
