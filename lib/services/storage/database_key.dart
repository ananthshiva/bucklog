import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The database key: 32 random bytes made on first launch, kept by
/// flutter_secure_storage, which wraps it with a key held in the Android
/// Keystore, so it never sits in plain form on disk.
class DatabaseKeyStore {
  const DatabaseKeyStore([
    this._storage = const FlutterSecureStorage(
      // Never wipe silently: a lost key means an unreadable database, so a
      // read error must reach the app, which offers restore from backup.
      aOptions: AndroidOptions(resetOnError: false),
    ),
  ]);

  final FlutterSecureStorage _storage;
  static const _name = 'bucklog.db.key.v1';

  /// The existing key, or a new one when there is none. [hasDatabase] says
  /// whether a database file already exists: then a missing key is an error,
  /// not a first launch.
  Future<String> loadOrCreate({required bool hasDatabase}) async {
    final existing = await _storage.read(key: _name);
    if (existing == null && hasDatabase) {
      throw const DatabaseKeyMissing();
    }
    if (existing != null && RegExp(r'^[0-9a-f]{64}$').hasMatch(existing)) {
      return existing;
    }
    final key = generateHexKey();
    await _storage.write(key: _name, value: key);
    return key;
  }

  /// Replaces the key (used when restoring a backup into a fresh database).
  Future<void> write(String hexKey) => _storage.write(key: _name, value: hexKey);

  static String generateHexKey([Random? random]) {
    final r = random ?? Random.secure();
    return List.generate(
      32,
      (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}

class DatabaseKeyMissing implements Exception {
  const DatabaseKeyMissing();
  @override
  String toString() => 'The key for the existing database is missing';
}
