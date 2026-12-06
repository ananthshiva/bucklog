import 'dart:typed_data';

import 'package:pdfrx/pdfrx.dart';

import '../../features/import/domain/statement.dart';

/// The text of every page of a PDF, read on the phone with PDFium.
/// Throws [StatementPasswordException] when the PDF is locked and [password]
/// is missing or wrong.
Future<String> readPdfText(Uint8List bytes, {String? password}) async {
  await pdfrxFlutterInitialize();
  var asked = false;
  final PdfDocument doc;
  try {
    doc = await PdfDocument.openData(
      bytes,
      passwordProvider: () {
        if (asked || password == null) return null;
        asked = true;
        return password;
      },
    );
  } on PdfPasswordException {
    throw StatementPasswordException(wrong: password != null);
  } on PdfException {
    throw const StatementFormatException('This PDF can\'t be opened.');
  }
  try {
    final b = StringBuffer();
    for (final page in doc.pages) {
      b.writeln((await page.loadStructuredText()).fullText);
    }
    return b.toString();
  } finally {
    await doc.dispose();
  }
}
