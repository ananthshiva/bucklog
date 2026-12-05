import 'dart:io';
import 'dart:typed_data';

import 'package:bucklog/core/data/payments_repository.dart';
import 'package:bucklog/core/db/database.dart';
import 'package:bucklog/core/domain/models.dart';
import 'package:bucklog/services/backup/backup_codec.dart';
import 'package:bucklog/services/backup/backup_service.dart';
import 'package:bucklog/services/storage/photo_store.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const codec = BackupCodec(memoryKiB: 256, iterations: 1);

  test('codec round trip, wrong password, tampering', () async {
    final clear = Uint8List.fromList(List.generate(1000, (i) => i % 256));
    final enc = await codec.encrypt(clear, 'correct horse');
    expect(await BackupCodec.decrypt(enc, 'correct horse'), clear);
    expect(() => BackupCodec.decrypt(enc, 'nope'), throwsA(isA<WrongPasswordException>()));
    final bad = Uint8List.fromList(enc)..[enc.length - 20] ^= 1;
    expect(() => BackupCodec.decrypt(bad, 'correct horse'), throwsA(isA<WrongPasswordException>()));
    expect(() => BackupCodec.decrypt(Uint8List(80), 'x'), throwsA(isA<BackupFormatException>()));
  });

  test('backup, wipe, restore: same records and photos', () async {
    final dirA = Directory.systemTemp.createTempSync('a');
    final dirB = Directory.systemTemp.createTempSync('b');
    final a = AppDatabase.memory();
    final photo = File('${dirA.path}/p1.jpg')..writeAsBytesSync([1, 2, 3, 4]);
    final repoA = PaymentsRepository(a);
    final id = await repoA.create(PaymentDraft(
      payeeName: 'Shop',
      payeeVpa: 'shop@ybl',
      amountPaise: 1000,
      method: PaymentMethod.upi,
      status: PaymentStatus.confirmed,
      paidAt: DateTime(2026, 12, 1, 10),
      tagIds: const [1],
      photoPath: photo.path,
    ));
    await repoA.addRefund(originalId: id, amountPaise: 200, at: DateTime(2026, 12, 2));
    final file = await BackupService(a, PhotoStore(dirA), codec: codec).create('pw');

    final b = AppDatabase.memory();
    final serviceB = BackupService(b, PhotoStore(dirB), codec: codec);
    final opened = await serviceB.open(file, 'pw');
    expect(opened.summary.payments, 2);
    expect(opened.summary.photos, 1);
    await serviceB.restore(opened);

    final restored = await PaymentsRepository(b).get(id);
    expect(restored!.payeeName, 'Shop');
    expect(restored.refundedPaise, 200);
    expect(restored.tags.single.name, 'Food');
    expect(restored.paidAt, DateTime(2026, 12, 1, 10));
    expect(restored.photoPath, '${dirB.path}/p1.jpg');
    expect(File(restored.photoPath!).readAsBytesSync(), [1, 2, 3, 4]);
    await a.close();
    await b.close();
  });
}
