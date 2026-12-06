/// Opens a statement file of any supported kind and parses it.
library;

import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'pdf_statement.dart';
import 'statement.dart';
import 'table_readers.dart';
import 'tabular_statement.dart';
import 'takeout_statement.dart';

/// Gets the text of a PDF, page by page joined with newlines. Throws
/// [StatementPasswordException] when the PDF needs a password.
typedef PdfTextReader = Future<String> Function(Uint8List bytes, {String? password});

/// The file types the picker offers.
const statementExtensions = ['pdf', 'xlsx', 'xls', 'csv', 'zip', 'html', 'htm', 'json'];

Future<ParsedStatement> readStatement(
  Uint8List bytes,
  String fileName, {
  required PdfTextReader pdfText,
  String? password,
}) async {
  final name = fileName.toLowerCase();
  final ext = name.contains('.') ? name.substring(name.lastIndexOf('.') + 1) : '';
  bool starts(List<int> magic) =>
      bytes.length >= magic.length && List.generate(magic.length, (i) => bytes[i] == magic[i]).every((b) => b);

  if (starts('%PDF'.codeUnits) || ext == 'pdf') {
    final text = await pdfText(bytes, password: password);
    return parsePdfStatementText(text, fileName: fileName);
  }
  if (starts(const [0xD0, 0xCF, 0x11, 0xE0]) || ext == 'xls') {
    throw const StatementFormatException(
      'This is an old-style .xls file. Open it in a spreadsheet app, save it as .xlsx or CSV, and import that.',
    );
  }
  if (starts(const [0x50, 0x4B])) {
    final Archive zip;
    try {
      zip = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const StatementFormatException('This file is damaged and can\'t be opened.');
    }
    if (zip.findFile('xl/workbook.xml') != null) {
      return parseTabularStatement(readXlsx(bytes), fileName: fileName, format: 'Excel');
    }
    return _readTakeout(zip);
  }
  final text = decodeText(bytes);
  final head = text.trimLeft().substring(0, text.trimLeft().length.clamp(0, 400)).toLowerCase();
  if (ext == 'html' || ext == 'htm' || head.startsWith('<!doctype html') || head.startsWith('<html')) {
    return parseGPayActivityHtml(text);
  }
  if (ext == 'json' || head.startsWith('[')) return parseGPayActivityJson(text);
  return parseTabularStatement([readCsv(text)], fileName: fileName, format: 'CSV');
}

/// A Google Takeout archive: the Google Pay activity file inside it, else
/// its Google transactions CSV.
ParsedStatement _readTakeout(Archive zip) {
  ArchiveFile? find(bool Function(String path) test) =>
      zip.files.where((f) => f.isFile && test(f.name.toLowerCase())).firstOrNull;
  final activity = find((p) => p.contains('google pay') && RegExp(r'my activity\.(html|json)$').hasMatch(p)) ??
      find((p) => p.contains('pay') && RegExp(r'my activity\.(html|json)$').hasMatch(p));
  if (activity != null) {
    final text = decodeText(activity.readBytes()!);
    return activity.name.toLowerCase().endsWith('.json') ? parseGPayActivityJson(text) : parseGPayActivityHtml(text);
  }
  final csvs = zip.files.where((f) => f.isFile && f.name.toLowerCase().contains('google pay') && f.name.toLowerCase().endsWith('.csv'));
  final sheets = [for (final f in csvs) readCsv(decodeText(f.readBytes()!))];
  if (sheets.isNotEmpty) {
    final s = parseTabularStatement(sheets, fileName: 'gpay', format: 'Google Takeout');
    return ParsedStatement(source: StatementSource.googlePay, entries: s.entries, format: s.format);
  }
  throw const StatementFormatException(
    'There\'s no Google Pay history in this .zip. In Google Takeout, choose "Google Pay" and export again.',
  );
}
