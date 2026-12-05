import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../core/db/database.dart';
import '../storage/photo_store.dart';
import 'backup_codec.dart';

/// What a backup holds, for the restore confirmation.
class BackupSummary {
  const BackupSummary({required this.createdAt, required this.payments, required this.photos});
  final DateTime createdAt;
  final int payments;
  final int photos;
}

/// A decrypted backup waiting to be applied.
class OpenedBackup {
  OpenedBackup._(this._archive, this.summary, this._data);
  final Archive _archive;
  final Map<String, Object?> _data;
  final BackupSummary summary;
}

/// One encrypted file holding the whole database and every photo.
///
/// Inside the encryption: a zip with `data.json` (every table's rows, with
/// photo paths reduced to file names) and `photos/<name>`.
class BackupService {
  BackupService(this._db, this._photos, {BackupCodec codec = const BackupCodec()}) : _codec = codec; // ignore: prefer_initializing_formals

  final AppDatabase _db;
  final PhotoStore _photos;
  final BackupCodec _codec;

  static const _format = 1;

  /// Tables in an order that satisfies foreign keys on insert (checks are
  /// off during restore anyway, because payments ↔ split shares is a cycle).
  static const _tables = [
    'tags',
    'payees',
    'payments',
    'payment_tags',
    'bills',
    'bill_items',
    'split_shares',
    'settings',
  ];

  /// Columns that hold a photo path.
  static const _photoColumns = {'payments': 'photo_path', 'bills': 'photo_path'};

  /// Settings that belong to this phone, not the backup.
  static const _deviceSettings = {'app_lock'};

  Future<Uint8List> create(String password, {DateTime? now}) async {
    final tables = <String, List<Map<String, Object?>>>{};
    final photoFiles = <String>{};
    for (final t in _tables) {
      final rows = await _db.customSelect('SELECT * FROM $t').get();
      tables[t] = [
        for (final r in rows)
          {
            for (final e in r.data.entries)
              e.key: (_photoColumns[t] == e.key && e.value is String)
                  ? () {
                      final path = e.value! as String;
                      photoFiles.add(path);
                      return p.basename(path);
                    }()
                  : e.value,
          },
      ];
    }
    final count = (tables['payments'] ?? const []).where((r) => r['deleted_at'] == null).length;
    final archive = Archive();
    final data = {
      'format': _format,
      'schema': _db.schemaVersion,
      'created_at': (now ?? DateTime.now()).toIso8601String(),
      'payments': count,
      'tables': tables,
    };
    archive.add(ArchiveFile.string('data.json', jsonEncode(data)));
    var photos = 0;
    for (final path in photoFiles) {
      final f = File(path);
      if (!await f.exists()) continue;
      // Photos are already JPEG-compressed: store, don't deflate.
      archive.add(ArchiveFile.bytes('photos/${p.basename(path)}', await f.readAsBytes())..compression = CompressionType.none);
      photos++;
    }
    archive.add(ArchiveFile.string('manifest.json', jsonEncode({'photos': photos})));
    final zip = ZipEncoder().encodeBytes(archive);
    // Key derivation and encryption are slow in Dart: keep them off the UI.
    final codec = _codec;
    return Isolate.run(() => codec.encrypt(zip, password));
  }

  /// Decrypts and checks a backup. Throws [WrongPasswordException] or
  /// [BackupFormatException].
  Future<OpenedBackup> open(Uint8List file, String password) async {
    final zip = await Isolate.run(() => BackupCodec.decrypt(file, password));
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(zip);
    } catch (_) {
      throw const BackupFormatException('This backup file is damaged');
    }
    final dataFile = archive.findFile('data.json');
    if (dataFile == null) throw const BackupFormatException('This backup file is damaged');
    final data = jsonDecode(utf8.decode(dataFile.readBytes()!)) as Map<String, Object?>;
    if ((data['format'] as int? ?? 0) > _format || (data['schema'] as int? ?? 0) > _db.schemaVersion) {
      throw const BackupFormatException('This backup was made by a newer Bucklog. Update the app first.');
    }
    final photos = archive.files.where((f) => f.isFile && f.name.startsWith('photos/')).length;
    return OpenedBackup._(
      archive,
      BackupSummary(
        createdAt: DateTime.tryParse(data['created_at'] as String? ?? '') ?? DateTime(2000),
        payments: data['payments'] as int? ?? 0,
        photos: photos,
      ),
      data,
    );
  }

  /// Replaces everything on this phone with the backup. Photos that are no
  /// longer referenced are deleted afterwards.
  Future<void> restore(OpenedBackup backup) async {
    final dir = await _photos.root.create(recursive: true);
    final written = <String>[];
    // Photos first: if this fails, the database is untouched.
    for (final f in backup._archive.files) {
      if (!f.isFile || !f.name.startsWith('photos/')) continue;
      final name = p.basename(f.name);
      if (name.isEmpty || name.startsWith('.')) continue;
      final target = File(p.join(dir.path, name));
      await target.writeAsBytes(f.readBytes()!, flush: true);
      written.add(target.path);
    }

    final oldPhotos = await _referencedPhotos();
    final tables = (backup._data['tables']! as Map).cast<String, Object?>();
    await _db.customStatement('PRAGMA foreign_keys = OFF');
    try {
      await _db.transaction(() async {
        final keepSettings = await _db
            .customSelect(
              'SELECT key, value FROM settings WHERE key IN (${_deviceSettings.map((_) => '?').join(',')})',
              variables: [for (final k in _deviceSettings) Variable.withString(k)],
            )
            .get();
        for (final t in _tables.reversed) {
          await _db.customStatement('DELETE FROM $t');
        }
        for (final t in _tables) {
          final rows = (tables[t] as List?)?.cast<Map<String, Object?>>() ?? const [];
          for (final row in rows) {
            if (t == 'settings' && _deviceSettings.contains(row['key'])) continue;
            final cols = row.keys.toList();
            final values = [
              for (final c in cols)
                (_photoColumns[t] == c && row[c] is String)
                    ? p.join(dir.path, p.basename(row[c]! as String))
                    : row[c],
            ];
            await _db.customInsert(
              'INSERT INTO $t (${cols.map((c) => '"$c"').join(',')}) VALUES (${cols.map((_) => '?').join(',')})',
              variables: [for (final v in values) _variable(v)],
            );
          }
        }
        for (final r in keepSettings) {
          await _db.customInsert(
            'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
            variables: [Variable.withString(r.read<String>('key')), Variable.withString(r.read<String>('value'))],
          );
        }
        final problems = await _db.customSelect('PRAGMA foreign_key_check').get();
        if (problems.isNotEmpty) {
          throw const BackupFormatException('This backup file is damaged');
        }
      });
    } finally {
      await _db.customStatement('PRAGMA foreign_keys = ON');
    }
    // Tell every open query that everything changed.
    _db.notifyUpdates({for (final t in _db.allTables) TableUpdate.onTable(t)});

    final nowReferenced = await _referencedPhotos();
    await _photos.deleteAll(oldPhotos.difference(nowReferenced));
  }

  Future<Set<String>> _referencedPhotos() async {
    final rows = await _db
        .customSelect(
          'SELECT photo_path FROM payments WHERE photo_path IS NOT NULL '
          'UNION SELECT photo_path FROM bills WHERE photo_path IS NOT NULL',
        )
        .get();
    return {for (final r in rows) r.read<String>('photo_path')};
  }

  static Variable<Object> _variable(Object? v) => switch (v) {
    null => const Variable(null),
    final int i => Variable.withInt(i),
    final double d => Variable.withReal(d),
    final String s => Variable.withString(s),
    final bool b => Variable.withBool(b),
    _ => Variable.withString(v.toString()),
  };
}
