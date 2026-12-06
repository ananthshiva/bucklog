import 'dart:io';
import 'dart:ui' as ui;

import 'package:path_provider/path_provider.dart';
import 'package:qr/qr.dart';

/// Renders [data] as a black-on-white QR PNG in the app's cache folder and
/// returns its path. Used to hand a QR *image* to a UPI app, so the UPI app
/// reads it as if it had scanned it.
Future<String> writeQrPng(String data, {int scale = 12, int quiet = 4}) async {
  final code = QrCode(
    payload: QrPayload.fromString(data),
    errorCorrectLevel: QrErrorCorrectLevel.medium,
  );
  final img = QrImage(code);
  final n = code.moduleCount;
  final size = (n + quiet * 2) * scale;
  final rec = ui.PictureRecorder();
  final canvas = ui.Canvas(rec);
  canvas.drawRect(
    ui.Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
    ui.Paint()..color = const ui.Color(0xFFFFFFFF),
  );
  final black = ui.Paint()..color = const ui.Color(0xFF000000);
  for (var r = 0; r < n; r++) {
    for (var c = 0; c < n; c++) {
      if (img.isDark(r, c)) {
        canvas.drawRect(
          ui.Rect.fromLTWH(
            ((c + quiet) * scale).toDouble(),
            ((r + quiet) * scale).toDouble(),
            scale.toDouble(),
            scale.toDouble(),
          ),
          black,
        );
      }
    }
  }
  final picture = rec.endRecording();
  final image = await picture.toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final dir = Directory('${(await getTemporaryDirectory()).path}/qr');
  await dir.create(recursive: true);
  final file = File('${dir.path}/upi_qr.png');
  await file.writeAsBytes(bytes!.buffer.asUint8List(), flush: true);
  return file.path;
}
