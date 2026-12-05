import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../db/database.dart';

/// Everything in Settings, as one immutable value.
class AppSettings {
  const AppSettings({
    this.photoOnPayment = true,
    this.preferredUpiApp,
    this.budgetStartDay = 1,
    this.appLock = false,
    this.themeMode = ThemeMode.system,
    this.onboarded = false,
    this.lastBackupAt,
    this.backupNudgeDismissed = false,
    this.myUpiId,
  });

  /// Off hides the camera panel on the payment screen entirely.
  final bool photoOnPayment;

  /// Android package of the preferred UPI app; null until first chosen.
  final String? preferredUpiApp;

  /// Day of the month budget periods start on (1–28).
  final int budgetStartDay;
  final bool appLock;
  final ThemeMode themeMode;
  final bool onboarded;
  final DateTime? lastBackupAt;
  final bool backupNudgeDismissed;

  /// The person's own UPI ID, for the pay-me QR in split shares.
  final String? myUpiId;

  static AppSettings fromMap(Map<String, String> m) => AppSettings(
    photoOnPayment: m[_K.photo] != 'false',
    preferredUpiApp: m[_K.upiApp],
    budgetStartDay: (int.tryParse(m[_K.startDay] ?? '') ?? 1).clamp(1, 28),
    appLock: m[_K.lock] == 'true',
    themeMode: ThemeMode.values.firstWhere(
      (t) => t.name == m[_K.theme],
      orElse: () => ThemeMode.system,
    ),
    onboarded: m[_K.onboarded] == 'true',
    lastBackupAt: DateTime.tryParse(m[_K.lastBackup] ?? ''),
    backupNudgeDismissed: m[_K.backupNudge] == 'true',
    myUpiId: m[_K.myUpi],
  );
}

abstract final class _K {
  static const photo = 'photo_on_payment';
  static const upiApp = 'preferred_upi_app';
  static const startDay = 'budget_start_day';
  static const lock = 'app_lock';
  static const theme = 'theme_mode';
  static const onboarded = 'onboarded';
  static const lastBackup = 'last_backup_at';
  static const backupNudge = 'backup_nudge_dismissed';
  static const myUpi = 'my_upi_id';
  static const aiSplitsDay = 'ai_splits_day';
  static const aiSplitsCount = 'ai_splits_count';
}

class SettingsRepository {
  SettingsRepository(this._db);
  final AppDatabase _db;

  Stream<AppSettings> watch() => _db
      .select(_db.settings)
      .watch()
      .map((rows) => AppSettings.fromMap({for (final r in rows) r.key: r.value}));

  Future<AppSettings> read() async {
    final rows = await _db.select(_db.settings).get();
    return AppSettings.fromMap({for (final r in rows) r.key: r.value});
  }

  Future<void> _set(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.settings)..where((s) => s.key.equals(key))).go();
    } else {
      await _db
          .into(_db.settings)
          .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
    }
  }

  Future<void> setPhotoOnPayment(bool on) => _set(_K.photo, '$on');
  Future<void> setPreferredUpiApp(String? package) => _set(_K.upiApp, package);
  Future<void> setBudgetStartDay(int day) =>
      _set(_K.startDay, '${day.clamp(1, 28)}');
  Future<void> setAppLock(bool on) => _set(_K.lock, '$on');
  Future<void> setThemeMode(ThemeMode mode) => _set(_K.theme, mode.name);
  Future<void> setOnboarded() => _set(_K.onboarded, 'true');
  Future<void> setLastBackupAt(DateTime at) =>
      _set(_K.lastBackup, at.toIso8601String());
  Future<void> dismissBackupNudge() => _set(_K.backupNudge, 'true');
  Future<void> setMyUpiId(String? vpa) =>
      _set(_K.myUpi, vpa == null || vpa.trim().isEmpty ? null : vpa.trim().toLowerCase());

  /// Counts AI splits per local day, for the 20-a-day cap. Returns the count
  /// after this one, or null if the cap was already reached (not counted).
  Future<int?> takeAiSplit({required DateTime now, int cap = 20}) {
    return _db.transaction(() async {
      final rows = await (_db.select(
        _db.settings,
      )..where((s) => s.key.isIn([_K.aiSplitsDay, _K.aiSplitsCount]))).get();
      final m = {for (final r in rows) r.key: r.value};
      final today =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      var count = m[_K.aiSplitsDay] == today
          ? int.tryParse(m[_K.aiSplitsCount] ?? '') ?? 0
          : 0;
      if (count >= cap) return null;
      count++;
      await _set(_K.aiSplitsDay, today);
      await _set(_K.aiSplitsCount, '$count');
      return count;
    });
  }
}
