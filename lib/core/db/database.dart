import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'tables.dart';

part 'database.g.dart';

/// The starter tag set from the spec, created on first launch.
const starterTags = <(String name, String icon, int colour)>[
  ('Food', 'food', 0xFFE0703A),
  ('Groceries', 'groceries', 0xFF2E9E6A),
  ('Transport', 'transport', 0xFF3A7BD5),
  ('Shopping', 'shopping', 0xFFC2459A),
  ('Bills', 'bills', 0xFF6B7A8F),
  ('Health', 'health', 0xFFD64545),
  ('Entertainment', 'entertainment', 0xFF8A5CD0),
  ('Other', 'other', 0xFF9C6B3F),
];

@DriftDatabase(
  tables: [
    Payees,
    Tags,
    Payments,
    PaymentTags,
    Bills,
    BillItems,
    SplitShares,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// An encrypted database file. [key] is the raw 32-byte key as hex; the
  /// file is encrypted with SQLite3 Multiple Ciphers (ChaCha20-Poly1305).
  factory AppDatabase.encrypted(File file, String hexKey) {
    assert(RegExp(r'^[0-9a-f]{64}$').hasMatch(hexKey));
    return AppDatabase(
      NativeDatabase.createInBackground(
        file,
        setup: (db) {
          // Raw key (x'…'): no key derivation, the key is already random.
          db.execute("PRAGMA key = \"x'$hexKey'\";");
          // Fails here, not on first query, if the key is wrong.
          db.select('SELECT count(*) FROM sqlite_master;');
        },
      ),
    );
  }

  /// In-memory database for tests and previews.
  factory AppDatabase.memory() => AppDatabase(NativeDatabase.memory());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seedStarterTags();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // Statement import.
        await m.addColumn(payments, payments.importRef);
        await m.createIndex(paymentsImportRef);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _seedStarterTags() async {
    await batch((b) {
      for (final (i, (name, icon, colour)) in starterTags.indexed) {
        b.insert(
          tags,
          TagsCompanion.insert(
            name: name,
            icon: icon,
            colour: colour,
            sortOrder: Value(i),
          ),
        );
      }
    });
  }
}
