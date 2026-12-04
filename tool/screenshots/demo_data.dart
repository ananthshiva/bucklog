import 'dart:io';
import 'dart:ui' as ui;

import 'package:bucklog/core/data/payments_repository.dart';
import 'package:bucklog/core/data/split_repository.dart';
import 'package:bucklog/features/split/domain/split_math.dart';
import 'package:bucklog/core/data/settings_repository.dart';
import 'package:bucklog/core/data/tags_repository.dart';
import 'package:bucklog/core/db/database.dart';
import 'package:bucklog/core/domain/models.dart';
import 'package:material_ui/material_ui.dart';

/// "Now" for every screenshot: a Friday evening mid-month.
final demoNow = DateTime(2026, 12, 18, 19, 42);

/// Paints a soft photo-like image (gradient + shapes) and saves it as PNG.
Future<String> fakePhoto(Directory dir, String name, List<Color> colors) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  const size = Size(480, 360);
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = ui.Gradient.linear(Offset.zero, Offset(size.width, size.height), colors),
  );
  final p = Paint()..color = Colors.white.withValues(alpha: 0.18);
  canvas
    ..drawCircle(const Offset(360, 90), 70, p)
    ..drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(80, 140, 220, 160), const Radius.circular(18)),
      Paint()..color = Colors.white.withValues(alpha: 0.32),
    );
  final img = await rec.endRecording().toImage(size.width.toInt(), size.height.toInt());
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  final f = File('${dir.path}/$name.png');
  await f.writeAsBytes(bytes!.buffer.asUint8List());
  return f.path;
}

Future<void> seedDemo(AppDatabase db, Directory photos) async {
  final tags = TagsRepository(db);
  final pays = PaymentsRepository(db, clock: () => demoNow);
  final settings = SettingsRepository(db);
  await settings.setPreferredUpiApp('com.google.android.apps.nbu.paisa.user');

  final all = await tags.active();
  int id(String n) => all.firstWhere((t) => t.name == n).id;
  await tags.setLimit(id('Food'), 600000);
  await tags.setLimit(id('Groceries'), 800000);
  await tags.setLimit(id('Transport'), 250000);
  await tags.setLimit(id('Shopping'), 500000);
  await tags.setLimit(id('Entertainment'), 200000);

  final dosa = await fakePhoto(photos, 'dosa', [const Color(0xFFE9B872), const Color(0xFF9C4F1C)]);
  final mart = await fakePhoto(photos, 'mart', [const Color(0xFF7FB7A4), const Color(0xFF2E5E4E)]);
  final movie = await fakePhoto(photos, 'movie', [const Color(0xFF5B4B8A), const Color(0xFF1F1646)]);
  final shoes = await fakePhoto(photos, 'shoes', [const Color(0xFF8FB3E8), const Color(0xFF2B4C86)]);

  DateTime at(int day, int h, int m) => DateTime(2026, 12, day, h, m);

  Future<int> add(
    String name,
    String? vpa,
    int rupees,
    String? tag,
    DateTime when, {
    String? note,
    String? photo,
    String? place,
    int? share,
    PaymentMethod method = PaymentMethod.upi,
    PaymentStatus status = PaymentStatus.confirmed,
    String? mc,
  }) => pays.create(
    PaymentDraft(
      payeeName: name,
      payeeVpa: vpa,
      merchantCode: mc,
      amountPaise: rupees * 100,
      mySharePaise: share == null ? null : share * 100,
      method: method,
      status: status,
      paidAt: when,
      tagIds: [if (tag != null) id(tag)],
      note: note,
      photoPath: photo,
      placeLabel: place,
      location: place == null ? null : const GeoPoint(12.9716, 77.6412),
      upiApp: method == PaymentMethod.upi ? 'com.google.android.apps.nbu.paisa.user' : null,
    ),
  );

  // Earlier in the month
  await add('DMart Indiranagar', 'dmart.indiranagar@hdfcbank', 2140, 'Groceries', at(1, 18, 20), photo: mart, place: 'DMart, 100 Ft Road', mc: '5411');
  await add('Namma Metro', 'bmrcl@axisbank', 1000, 'Transport', at(2, 9, 2), note: 'Card top-up');
  await add('Meghana Foods', 'meghanafoods@ybl', 1840, 'Food', at(5, 21, 10), share: 460, note: 'Team dinner, split 4 ways', place: 'Meghana Foods, Koramangala', mc: '5812');
  await add('Decathlon', 'decathlon.blr@icici', 1899, 'Shopping', at(7, 17, 45), photo: shoes, note: 'Running shoes', mc: '5941');
  await add('Uber', 'uber.india@axisbank', 612, 'Transport', at(9, 23, 30));
  await add('Ratnadeep Supermarket', 'ratnadeep@kotak', 1360, 'Groceries', at(11, 19, 5), mc: '5411');
  await add('Third Wave Coffee', 'thirdwave@icici', 540, 'Food', at(12, 10, 15), mc: '5814');
  await add('PVR Forum Mall', 'pvr.forum@hdfcbank', 650, 'Entertainment', at(13, 20, 0), photo: movie, note: 'Movie night', mc: '7832');
  await add('Apollo Pharmacy', 'apollo.pharmacy@ybl', 412, 'Health', at(14, 12, 40), mc: '5912');
  await add('Rapido', 'rapido@ybl', 74, 'Transport', at(15, 8, 50));
  await add('Swiggy', 'swiggy@icici', 486, 'Food', at(15, 21, 30), note: 'Biryani');
  await add('Uber', 'uber.india@axisbank', 289, 'Transport', at(16, 18, 10));
  await add('Ola', 'olacabs@okaxis', 735, 'Transport', at(17, 7, 55), note: 'Airport drop');
  await add('Sharma General Store', 'sharmagen@ybl', 820, 'Groceries', at(17, 19, 30), mc: '5411');
  // Today
  await add('Rameshwaram Cafe', 'rameshwaramcafe@hdfcbank', 210, 'Food', at(18, 8, 40), photo: dosa, place: 'Rameshwaram Cafe', mc: '5812', note: 'Ghee podi dosa');
  await add('Chai Point', 'chaipoint@icici', 120, 'Food', at(18, 16, 5), mc: '5814');
  // Food so far: 460 + 540 + 486 + 210 + 120 = 1,816 — top it up to near the limit
  final toit = await add('Toit', 'toit.blr@hdfcbank', 3420, 'Food', at(10, 22, 15), note: 'Birthday', mc: '5813');
  final splits = SplitRepository(db, pays, clock: () => demoNow);
  const toitLines = BillLines(
    items: [
      BillItem(name: 'Margherita Pizza', pricePaise: 65000),
      BillItem(name: 'Paneer Tikka', pricePaise: 42000),
      BillItem(name: 'Loaded Nachos', pricePaise: 38000),
      BillItem(name: 'Beer Pitcher', qty: 2, pricePaise: 150000),
      BillItem(name: 'Fresh Lime Soda', qty: 2, pricePaise: 24000),
    ],
    taxPaise: 16000,
    servicePaise: 7000,
    totalPaise: 342000,
  );
  final toitSplit = computeSplit(
    SplitInput(
      items: toitLines.items,
      totalPaise: 342000,
      headcount: 6,
      named: const [SplitPerson('P1', 'Rahul'), SplitPerson('P2', 'Shreya')],
      eaters: const {
        0: ItemEaters.everyone(),
        1: ItemEaters(EaterRule.everyoneExcept, {'P2'}),
        2: ItemEaters(EaterRule.everyoneExcept, {'P2'}),
        3: ItemEaters(EaterRule.everyoneExcept, {'P1', 'P2'}),
        4: ItemEaters(EaterRule.everyoneExcept, {'P1', 'P2'}),
      },
    ),
  );
  final toitBill = await splits.save(
    SplitDraft(
      title: 'Toit',
      lines: toitLines,
      result: toitSplit,
      headcount: 6,
      payer: const PaidByMe(),
      paidAt: at(10, 22, 15),
      paymentId: toit,
      instruction: '6 of us. Rahul didn\'t drink, Shreya only had the pizza.',
    ),
  );
  final toitSaved = await splits.watchBill(toitBill).first;
  final shreya = toitSaved!.shares.firstWhere((r) => r.label == 'Shreya');
  await splits.setPaidCount(shreya.id, 1);
  final rest = toitSaved.shares.firstWhere((r) => r.count > 1);
  await splits.setPaidCount(rest.id, 1);

  const truffles = BillLines(items: [], totalPaise: 248000);
  await splits.save(
    SplitDraft(
      title: 'Truffles',
      lines: truffles,
      result: computeSplit(
        const SplitInput(items: [], totalPaise: 248000, headcount: 4, payer: PaidByOther(name: 'Aditi')),
      ),
      headcount: 4,
      payer: const PaidByOther(name: 'Aditi'),
      paidAt: at(16, 21, 0),
      tagIds: [id('Food')],
    ),
  );
  // Pending: untagged cash, and an unconfirmed scan
  await add('Coconut stall', null, 60, null, at(18, 17, 20), method: PaymentMethod.cash);
  await add('Sri Lakshmi Tiffins', 'lakshmitiffins@okaxis', 340, 'Food', at(18, 19, 35), status: PaymentStatus.pending);
}
