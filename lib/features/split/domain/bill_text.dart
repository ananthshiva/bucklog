/// Turning recognised bill text into lines, and lines into items and
/// charges, on the phone. Used to show the items before any AI call, and as
/// the whole reading when AI isn't available.
library;

import 'split_math.dart';

/// One line of recognised text and where it sits on the page.
class OcrLine {
  const OcrLine(this.text, {required this.left, required this.top, required this.right, required this.bottom});
  final String text;
  final double left, top, right, bottom;

  double get centerY => (top + bottom) / 2;
  double get height => bottom - top;
}

/// Groups text into rows by height on the page, so an item name on the left
/// and its price on the right become one line again.
List<String> rowsFromOcr(List<OcrLine> lines) {
  final sorted = [...lines.where((l) => l.text.trim().isNotEmpty)]
    ..sort((a, b) => a.centerY.compareTo(b.centerY));
  final rows = <List<OcrLine>>[];
  for (final l in sorted) {
    final last = rows.isEmpty ? null : rows.last;
    if (last != null) {
      final ref = last.first;
      final tolerance = (ref.height < l.height ? ref.height : l.height) * 0.55;
      if ((l.centerY - ref.centerY).abs() <= tolerance) {
        last.add(l);
        continue;
      }
    }
    rows.add([l]);
  }
  return [
    for (final r in rows)
      (r..sort((a, b) => a.left.compareTo(b.left))).map((l) => l.text.trim()).join('  '),
  ];
}

final _amountAtEnd = RegExp(r'(-?\d{1,3}(?:,\d{2,3})*(?:\.\d{1,2})?|-?\d+(?:\.\d{1,2})?)\s*$');
final _numberToken = RegExp(r'^(?:₹|rs\.?|inr)?\s*-?\d{1,3}(?:,\d{2,3})*(?:\.\d{1,2})?$|^(?:₹|rs\.?|inr)?\s*-?\d+(?:\.\d{1,2})?$', caseSensitive: false);

final _totalWords = RegExp(r'\b(grand\s*total|net\s*(amount|amt|payable|total)|total\s*(amount|amt|payable|due)?|amount\s*(payable|due)|bill\s*amount|to\s*pay|payable)\b', caseSensitive: false);
final _subtotalWords = RegExp(r'\b(sub\s*-?\s*total|item\s*total|food\s*total|gross)\b', caseSensitive: false);
final _taxWords = RegExp(r'\b(c\s*gst|s\s*gst|i\s*gst|u\s*gst|gst|vat|tax|cess)\b', caseSensitive: false);
final _serviceWords = RegExp(r'\b(service\s*(charge|chg|tax)?|s\.?\s*c\.?|packing|delivery|tip)\b', caseSensitive: false);
final _discountWords = RegExp(r'\b(discount|disc|off|coupon|promo|less)\b', caseSensitive: false);
final _roundWords = RegExp(r'\b(round\s*(off|ing)?|r\s*/\s*o)\b', caseSensitive: false);
final _skipWords = RegExp(
  r'\b(gstin|fssai|invoice|bill\s*no|order\s*no|kot|table|tbl|cover|pax|cashier|steward|waiter|server|date|time|phone|ph|mob|tel|thank|visit|www|http|upi|card|cash|change|tender|balance|qty|rate|amount|amt|item|particulars|description|hsn)\b',
  caseSensitive: false,
);
final _letters = RegExp(r'[A-Za-z]');

int? _toPaise(String s) {
  final cleaned = s.replaceAll(RegExp(r'(₹|rs\.?|inr|,|\s)', caseSensitive: false), '');
  final v = double.tryParse(cleaned);
  if (v == null) return null;
  return (v * 100).round();
}

/// Reads items, tax, service charge and the total out of plain bill lines.
/// Never throws: anything it can't place is left out for the person to add.
BillLines parseBillLines(List<String> lines) {
  final items = <BillItem>[];
  var tax = 0;
  var service = 0;
  var discount = 0;
  var round = 0;
  int? total;
  int? subtotal;

  for (final raw in lines) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final m = _amountAtEnd.firstMatch(line);
    if (m == null) continue;
    final amount = _toPaise(m.group(1)!);
    if (amount == null) continue;
    final label = line.substring(0, m.start).trim();

    if (_subtotalWords.hasMatch(label)) {
      subtotal = amount;
    } else if (_totalWords.hasMatch(label)) {
      // The last total on a bill is the one that counts (grand total after
      // taxes); keep the largest to step over "total qty" style lines.
      if (total == null || amount >= total) total = amount;
    } else if (_roundWords.hasMatch(label)) {
      round += amount;
    } else if (_discountWords.hasMatch(label)) {
      discount += amount.abs();
    } else if (_taxWords.hasMatch(label)) {
      tax += amount;
    } else if (_serviceWords.hasMatch(label)) {
      service += amount;
    } else if (!_skipWords.hasMatch(label)) {
      final item = _item(label, amount);
      if (item != null) items.add(item);
    }
  }

  // Discounts and round-off sit with the charges: they are shared in
  // proportion like tax.
  final otherCharges = round - discount;
  if (otherCharges != 0) service += otherCharges;
  if (subtotal != null && items.isEmpty) {
    items.add(BillItem(name: 'Food and drinks', pricePaise: subtotal));
  }
  return BillLines(items: items, taxPaise: tax, servicePaise: service, totalPaise: total);
}

BillItem? _item(String label, int amount) {
  if (amount <= 0) return null;
  // Peel numbers off the end of the label: "Butter Naan  2  45.00" leaves
  // qty 2 (and a rate) before the line amount.
  final tokens = label.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
  final numbers = <String>[];
  while (tokens.isNotEmpty && _numberToken.hasMatch(tokens.last)) {
    numbers.insert(0, tokens.removeLast());
  }
  // Leading serial numbers ("1." / "01") aren't part of the name.
  while (tokens.isNotEmpty && RegExp(r'^\d{1,3}[.)]?$').hasMatch(tokens.first)) {
    tokens.removeAt(0);
  }
  final name = tokens.join(' ').replaceAll(RegExp(r'[\s.:\-–]+$'), '').trim();
  if (!_letters.hasMatch(name)) return null;
  var qty = 1;
  if (numbers.isNotEmpty) {
    final q = int.tryParse(numbers.first.replaceAll(',', ''));
    if (q != null && q > 0 && q < 100 && !numbers.first.contains('.')) qty = q;
  }
  return BillItem(name: _tidy(name), qty: qty, pricePaise: amount);
}

String _tidy(String name) {
  if (name != name.toUpperCase()) return name;
  // ALL CAPS from thermal printers reads as shouting; title-case it.
  return name
      .toLowerCase()
      .split(' ')
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ');
}
