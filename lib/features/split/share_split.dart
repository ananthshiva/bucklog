import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../core/data/split_repository.dart';
import '../../core/db/database.dart';
import '../../core/format/dates.dart';
import '../../core/money/money.dart';

/// A UPI ID the way UPI apps accept it.
final vpaPattern = RegExp(r'^[a-zA-Z0-9.\-_]{2,256}@[a-zA-Z][a-zA-Z0-9.\-]{1,64}$');

/// What one row owes, as a message the person sends themselves.
String shareText(SavedSplit s, SplitShareRow row, {String? myUpiId}) {
  final b = StringBuffer();
  final title = s.bill.title ?? 'Shared bill';
  final date = s.payment == null ? '' : ' · ${formatShortDate(s.payment!.paidAt)}';
  b.writeln('$title$date');
  final who = row.count > 1 ? '${row.label} (each)' : row.label;
  b.writeln('$who: ${formatRupees(row.amountEachPaise, alwaysPaise: true)}');
  if (row.basis != null && row.basis!.isNotEmpty) b.writeln(row.basis);
  if (s.iPaid && myUpiId != null) b.writeln('Pay to $myUpiId');
  b.write('Bill total ${formatRupees(s.bill.totalPaise, alwaysPaise: true)}, split ${s.bill.headcount} ways.');
  return b.toString();
}

/// The whole breakdown.
String summaryText(SavedSplit s, {String? myUpiId}) {
  final b = StringBuffer();
  final title = s.bill.title ?? 'Shared bill';
  final date = s.payment == null ? '' : ' · ${formatShortDate(s.payment!.paidAt)}';
  b
    ..writeln('$title$date')
    ..writeln('Total ${formatRupees(s.bill.totalPaise, alwaysPaise: true)} for ${s.bill.headcount} people')
    ..writeln();
  for (final r in s.shares) {
    final label = r.isMe ? 'Me' : r.label;
    final amount = formatRupees(r.amountEachPaise, alwaysPaise: true);
    b.writeln(r.count > 1 ? '$label (×${r.count}): $amount each' : '$label: $amount');
    if (r.basis != null && r.basis!.isNotEmpty) b.writeln('  ${r.basis}');
  }
  if (s.iPaid && myUpiId != null) {
    b
      ..writeln()
      ..write('Pay to $myUpiId');
  }
  return b.toString().trimRight();
}

/// A pay-me QR for [amountPaise], drawn on the phone.
Future<XFile?> payMeQr({required String upiId, required int amountPaise, required String note}) async {
  if (!vpaPattern.hasMatch(upiId)) return null;
  final link = Uri(
    scheme: 'upi',
    host: 'pay',
    queryParameters: {'pa': upiId, 'am': paiseToDecimal(amountPaise), 'cu': 'INR', 'tn': note},
  ).toString().replaceAll('%40', '@');
  final painter = QrPainter(
    data: link,
    version: QrVersions.auto,
    errorCorrectionLevel: QrErrorCorrectLevel.M,
    gapless: true,
    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF0B3D31)),
    dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Color(0xFF0B3D31)),
  );
  // White margin so scanners find the code on dark chat backgrounds.
  const size = 640.0;
  const margin = 48.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..drawRect(const Rect.fromLTWH(0, 0, size + margin * 2, size + margin * 2), Paint()..color = const Color(0xFFFFFFFF));
  canvas.translate(margin, margin);
  painter.paint(canvas, const Size(size, size));
  final image = await recorder.endRecording().toImage((size + margin * 2).toInt(), (size + margin * 2).toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (bytes == null) return null;
  return XFile.fromData(bytes.buffer.asUint8List(), mimeType: 'image/png', name: 'pay-${paiseToDecimal(amountPaise)}.png');
}

Future<void> shareRow(BuildContext context, SavedSplit s, SplitShareRow row, {String? myUpiId}) async {
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  final qr = s.iPaid && myUpiId != null
      ? await payMeQr(upiId: myUpiId, amountPaise: row.amountEachPaise, note: s.bill.title ?? 'Split')
      : null;
  await SharePlus.instance.share(
    ShareParams(
      text: shareText(s, row, myUpiId: myUpiId),
      files: qr == null ? null : [qr],
      sharePositionOrigin: origin,
    ),
  );
}

Future<void> shareSummary(BuildContext context, SavedSplit s, {String? myUpiId}) async {
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  await SharePlus.instance.share(ShareParams(text: summaryText(s, myUpiId: myUpiId), sharePositionOrigin: origin));
}

/// Asks for the person's own UPI ID, used for pay-me QRs in shared splits.
Future<void> editMyUpiId(BuildContext context, WidgetRef ref) async {
    final current = ref.read(settingsProvider).value?.myUpiId;
    final field = TextEditingController(text: current ?? '');
    final value = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final ok = field.text.trim().isEmpty || vpaPattern.hasMatch(field.text.trim());
          return AlertDialog(
            title: const Text('Your UPI ID'),
            content: TextField(
              controller: field,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'name@okaxis',
                helperText: 'Shared messages include a QR to pay you this amount.',
                helperMaxLines: 2,
                errorText: ok ? null : 'That doesn\'t look like a UPI ID',
              ),
              onChanged: (_) => setState(() {}),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              FilledButton(onPressed: ok ? () => Navigator.pop(context, field.text.trim()) : null, child: const Text('Save')),
            ],
          );
        },
      ),
    );
    if (value != null) await ref.read(settingsRepoProvider).setMyUpiId(value);
  }

