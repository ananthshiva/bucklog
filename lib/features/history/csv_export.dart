import '../../core/domain/models.dart';
import '../../core/money/money.dart';

/// All payments as CSV (RFC 4180), one row per payment. Amounts in rupees
/// with two decimals so spreadsheets read them as numbers.
String paymentsToCsv(List<Payment> payments) {
  const header = [
    'id',
    'date',
    'time',
    'payee',
    'upi_id',
    'amount',
    'my_share',
    'method',
    'status',
    'tags',
    'note',
    'place',
    'latitude',
    'longitude',
    'refund_of',
  ];
  final b = StringBuffer()..writeln(header.join(','));
  for (final p in payments) {
    final t = p.paidAt;
    final row = [
      '${p.id}',
      '${t.year}-${_pad2(t.month)}-${_pad2(t.day)}',
      '${_pad2(t.hour)}:${_pad2(t.minute)}',
      p.payeeName,
      p.payeeVpa ?? '',
      paiseToDecimal(p.isRefund ? -p.amountPaise : p.amountPaise),
      paiseToDecimal(p.isRefund ? -p.mySharePaise : p.mySharePaise),
      p.method.name,
      p.status.name,
      p.tags.map((t) => t.name).join('; '),
      p.note ?? '',
      p.placeLabel ?? '',
      p.location?.lat.toStringAsFixed(6) ?? '',
      p.location?.lng.toStringAsFixed(6) ?? '',
      p.refundOfId?.toString() ?? '',
    ];
    b.writeln(row.map(_cell).join(','));
  }
  return b.toString();
}

String _pad2(int n) => n.toString().padLeft(2, '0');

String _cell(String v) {
  // Neutralise spreadsheet formulas (CSV injection).
  var s = v;
  if (s.isNotEmpty && '=+-@\t\r'.contains(s[0]) && double.tryParse(s) == null) {
    s = "'$s";
  }
  if (s.contains(RegExp(r'[",\n\r]'))) {
    return '"${s.replaceAll('"', '""')}"';
  }
  return s;
}
