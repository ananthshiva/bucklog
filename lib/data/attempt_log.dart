import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../services/upi_launcher.dart';

/// What the user said after returning from the UPI app.
enum Outcome { pending, paid, notPaid, blocked }

extension OutcomeLabel on Outcome {
  String get label => switch (this) {
    Outcome.pending => 'Pending',
    Outcome.paid => 'Went through',
    Outcome.notPaid => "Didn't go through",
    Outcome.blocked => 'Refused / warned',
  };
  String get symbol => switch (this) {
    Outcome.pending => '?',
    Outcome.paid => '✓',
    Outcome.notPaid => '✗',
    Outcome.blocked => '⚠',
  };
}

/// One handoff attempt: one row of the UPI handoff test matrix.
class Attempt {
  Attempt({
    required this.id,
    required this.at,
    required this.app,
    required this.appVersion,
    required this.merchant,
    required this.signed,
    required this.amountInQr,
    required this.amountPaise,
    required this.variant,
    required this.link,
    required this.rawQr,
    this.result,
    this.outcome = Outcome.pending,
    this.note = '',
  });

  final String id;
  final DateTime at;
  final String app;
  final String appVersion;
  final bool merchant;
  final bool signed;
  final bool amountInQr;
  final int amountPaise;
  final String variant; // 'raw' or 'minimal'
  final String link;
  final String rawQr;
  UpiLaunchResult? result;
  Outcome outcome;
  String note;

  /// Matrix column, e.g. "Merchant · amount in QR".
  String get cell =>
      '${merchant ? 'Merchant' : 'Personal'} · '
      '${amountInQr ? 'amount in QR' : 'amount added'}'
      '${variant == 'minimal'
          ? ' · minimal link'
          : variant == 'open_app'
          ? ' · opened app only'
          : ''}';

  Map<String, Object?> toJson() => {
    'id': id,
    'at': at.toIso8601String(),
    'app': app,
    'appVersion': appVersion,
    'merchant': merchant,
    'signed': signed,
    'amountInQr': amountInQr,
    'amountPaise': amountPaise,
    'variant': variant,
    'link': link,
    'rawQr': rawQr,
    'result': result?.toJson(),
    'outcome': outcome.name,
    'note': note,
  };

  static Attempt fromJson(Map<String, Object?> j) => Attempt(
    id: j['id'] as String,
    at: DateTime.parse(j['at'] as String),
    app: j['app'] as String,
    appVersion: j['appVersion'] as String? ?? '',
    merchant: j['merchant'] as bool,
    signed: j['signed'] as bool? ?? false,
    amountInQr: j['amountInQr'] as bool,
    amountPaise: j['amountPaise'] as int,
    variant: j['variant'] as String? ?? 'raw',
    link: j['link'] as String,
    rawQr: j['rawQr'] as String,
    result: j['result'] == null
        ? null
        : UpiLaunchResult.fromJson(
            Map<String, Object?>.from(j['result'] as Map),
          ),
    outcome: Outcome.values.byName(j['outcome'] as String),
    note: j['note'] as String? ?? '',
  );
}

/// Attempts kept in shared_preferences. Fine for a spike; the real app
/// uses the encrypted Drift database.
class AttemptLog {
  static const _key = 'attempts_v1';

  Future<List<Attempt>> all() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(_key);
    if (s == null) return [];
    return [
      for (final j in jsonDecode(s) as List)
        Attempt.fromJson(Map<String, Object?>.from(j as Map)),
    ];
  }

  /// Saves (inserting or replacing by id). Called before leaving for the
  /// UPI app so an attempt survives the app being killed.
  Future<void> save(Attempt a) async {
    final list = await all();
    final i = list.indexWhere((x) => x.id == a.id);
    if (i >= 0) {
      list[i] = a;
    } else {
      list.insert(0, a);
    }
    await _write(list);
  }

  Future<void> delete(String id) async {
    final list = await all()
      ..removeWhere((x) => x.id == id);
    await _write(list);
  }

  Future<void> clear() => _write([]);

  Future<void> _write(List<Attempt> list) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode([for (final a in list) a.toJson()]));
  }

  static String toCsv(List<Attempt> list) {
    String q(Object? v) => '"${'$v'.replaceAll('"', '""')}"';
    final rows = [
      'time,app,app_version,qr_type,signed,amount_in_qr,amount,link_variant,result_code,launch_error,reported_status,extras,user_answer,note,link',
      for (final a in list)
        [
          a.at.toIso8601String(),
          a.app,
          a.appVersion,
          a.merchant ? 'merchant' : 'personal',
          a.signed,
          a.amountInQr,
          (a.amountPaise / 100).toStringAsFixed(2),
          a.variant,
          a.result?.resultCode ?? '',
          a.result?.error ?? '',
          a.result?.reportedStatus ?? '',
          a.result == null ? '' : jsonEncode(a.result!.extras),
          a.outcome.label,
          a.note,
          a.link,
        ].map(q).join(','),
    ];
    return rows.join('\n');
  }
}
