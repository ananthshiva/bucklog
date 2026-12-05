import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../features/split/domain/bill_text.dart';

/// Getting a bill photo and its text, on the phone.
abstract interface class BillReader {
  /// Opens the document scanner (crop and straighten). Null if cancelled.
  Future<String?> scan();

  /// Bill text as rows, left to right.
  Future<List<String>> readText(String imagePath);
}

class MlKitBillReader implements BillReader {
  const MlKitBillReader();

  @override
  Future<String?> scan() async {
    final scanner = DocumentScanner(
      options: DocumentScannerOptions(
        documentFormats: const {DocumentFormat.jpeg},
        pageLimit: 1,
        mode: ScannerMode.full,
        isGalleryImport: true,
      ),
    );
    try {
      final result = await scanner.scanDocument();
      final images = result.images;
      return images == null || images.isEmpty ? null : images.first;
    } on Exception catch (e) {
      // The scanner reports a cancel as an error.
      if ('$e'.toLowerCase().contains('cancel')) return null;
      rethrow;
    } finally {
      await scanner.close();
    }
  }

  @override
  Future<List<String>> readText(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final text = await recognizer.processImage(InputImage.fromFilePath(imagePath));
      return rowsFromOcr([
        for (final b in text.blocks)
          for (final l in b.lines)
            OcrLine(
              l.text,
              left: l.boundingBox.left,
              top: l.boundingBox.top,
              right: l.boundingBox.right,
              bottom: l.boundingBox.bottom,
            ),
      ]);
    } finally {
      await recognizer.close();
    }
  }
}
