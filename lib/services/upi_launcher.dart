import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The UPI apps the spike tests, by Android package name
/// (from the Architecture Plan; BHIM added for the handoff test matrix).
class UpiTarget {
  const UpiTarget(this.name, this.package);
  final String name;
  final String? package; // null = Android chooser

  static const gpay = UpiTarget(
    'GPay',
    'com.google.android.apps.nbu.paisa.user',
  );
  static const phonepe = UpiTarget('PhonePe', 'com.phonepe.app');
  static const paytm = UpiTarget('Paytm', 'net.one97.paytm');
  static const bhim = UpiTarget('BHIM', 'in.org.npci.upiapp');
  static const chooser = UpiTarget('Chooser', null);

  static const all = [gpay, phonepe, paytm, bhim];
}

class InstalledUpiApp {
  InstalledUpiApp(
    this.package,
    this.label,
    this.version, {
    this.opensUpiLinks = true,
  });
  final String package, label, version;

  /// False when the app is installed but did not answer our upi://pay probe.
  final bool opensUpiLinks;
}

class UpiLaunchResult {
  UpiLaunchResult({
    required this.resultCode,
    required this.hasData,
    required this.dataUri,
    required this.extras,
    this.error,
  });

  factory UpiLaunchResult.error(String error) => UpiLaunchResult(
    resultCode: 'LAUNCH_ERROR',
    hasData: false,
    dataUri: '',
    extras: const {},
    error: error,
  );

  final String resultCode;
  final bool hasData;
  final String dataUri;
  final Map<String, String> extras;
  final String? error;

  /// The UPI spec puts "txnId=..&responseCode=..&Status=..&txnRef=.." in
  /// the "response" extra. Pull Status out if it is there.
  String? get reportedStatus {
    final r = extras['response'] ?? extras['Status'] ?? '';
    final m = RegExp(
      r'status=([A-Za-z_]+)',
      caseSensitive: false,
    ).firstMatch(r);
    return m?.group(1)?.toUpperCase() ?? (extras['Status']?.toUpperCase());
  }

  Map<String, Object?> toJson() => {
    'resultCode': resultCode,
    'hasData': hasData,
    'dataUri': dataUri,
    'extras': extras,
    'error': error,
  };

  static UpiLaunchResult fromJson(Map<String, Object?> j) => UpiLaunchResult(
    resultCode: j['resultCode'] as String,
    hasData: j['hasData'] as bool? ?? false,
    dataUri: j['dataUri'] as String? ?? '',
    extras: Map<String, String>.from(j['extras'] as Map? ?? const {}),
    error: j['error'] as String?,
  );

  /// One-line summary for the log.
  String get summary {
    if (error != null) return 'Launch error: $error';
    final parts = <String>[resultCode];
    if (reportedStatus != null) parts.add('Status=$reportedStatus');
    if (!hasData) parts.add('no data');
    if (extras.isNotEmpty) parts.add('extras: ${extras.keys.join(", ")}');
    return parts.join(' · ');
  }
}

class UpiLauncher {
  static const _ch = MethodChannel('bucklog/upi');

  Future<List<InstalledUpiApp>> installedApps() async {
    final list =
        await _ch.invokeListMethod<Map>('installedUpiApps') ?? const [];
    return [
      for (final m in list)
        InstalledUpiApp(
          m['package'] as String,
          m['label'] as String,
          m['version'] as String? ?? '',
        ),
    ];
  }

  /// Starts something with plain startActivity (no result), then completes
  /// when the user comes back to this app.
  Future<UpiLaunchResult> _startAndWaitForReturn(
    String resultCode,
    Future<void> Function() start,
  ) async {
    final left = Completer<void>();
    final back = Completer<void>();
    final listener = AppLifecycleListener(
      onHide: () {
        if (!left.isCompleted) left.complete();
      },
      onResume: () {
        if (left.isCompleted && !back.isCompleted) back.complete();
      },
    );
    try {
      await start();
      await back.future;
      return UpiLaunchResult(
        resultCode: resultCode,
        hasData: false,
        dataUri: '',
        extras: const {},
      );
    } on PlatformException catch (e) {
      return UpiLaunchResult.error('${e.code}: ${e.message}');
    } finally {
      listener.dispose();
    }
  }

  /// Plain startActivity launch of the link: no result comes back.
  Future<UpiLaunchResult> launchPlain(String link, UpiTarget target) =>
      _startAndWaitForReturn(
        'PLAIN_LAUNCH',
        () => _ch.invokeMethod('launchPlain', {
          'link': link,
          'package': target.package,
        }),
      );

  /// Exactly what a camera / QR scanner app does: an implicit VIEW intent,
  /// no package, no chooser, no result.
  Future<UpiLaunchResult> launchLikeCamera(String link) =>
      _startAndWaitForReturn(
        'CAMERA_STYLE',
        () => _ch.invokeMethod('launchPlain', {
          'link': link,
          'package': null,
          'implicit': true,
        }),
      );

  /// Shares the QR PNG with any package ('' = Android share sheet).
  Future<UpiLaunchResult> sharePngTo(String path, String package) =>
      _startAndWaitForReturn(
        'SHARED_IMAGE',
        () =>
            _ch.invokeMethod('shareImage', {'path': path, 'package': package}),
      );

  /// Shares a QR image (PNG at [path]) with the UPI app.
  Future<UpiLaunchResult> shareImage(String path, UpiTarget target) =>
      _startAndWaitForReturn(
        'SHARED_IMAGE',
        () => _ch.invokeMethod('shareImage', {
          'path': path,
          'package': target.package,
        }),
      );

  Future<String?> saveToGallery(String path) =>
      _ch.invokeMethod<String>('saveToGallery', {'path': path});

  Future<bool> canShareImage(UpiTarget target) async =>
      await _ch.invokeMethod<bool>('canShareImage', {
        'package': target.package,
      }) ??
      false;

  /// A upi:// link another app sent to the spike, if any (taken once).
  Future<({String link, String from, String detail})?>
  takeCapturedLink() async {
    final m = await _ch.invokeMapMethod<String, String>('takeCapturedLink');
    return m == null
        ? null
        : (link: m['link']!, from: m['from'] ?? '', detail: m['detail'] ?? '');
  }

  /// Fallback: opens the UPI app's home screen (no link).
  Future<UpiLaunchResult> openApp(UpiTarget target) async {
    try {
      final r = await _ch.invokeMapMethod<String, Object?>('openApp', {
        'package': target.package,
      });
      return UpiLaunchResult(
        resultCode: r!['resultCode'] as String,
        hasData: r['hasData'] as bool,
        dataUri: r['dataUri'] as String,
        extras: Map<String, String>.from(r['extras'] as Map),
      );
    } on PlatformException catch (e) {
      return UpiLaunchResult.error('${e.code}: ${e.message}');
    }
  }

  /// Opens the link in the target app and completes when the user comes back.
  Future<UpiLaunchResult> launch(String link, UpiTarget target) async {
    try {
      final r = await _ch.invokeMapMethod<String, Object?>('launch', {
        'link': link,
        'package': target.package,
      });
      return UpiLaunchResult(
        resultCode: r!['resultCode'] as String,
        hasData: r['hasData'] as bool,
        dataUri: r['dataUri'] as String,
        extras: Map<String, String>.from(r['extras'] as Map),
      );
    } on PlatformException catch (e) {
      return UpiLaunchResult.error('${e.code}: ${e.message}');
    }
  }
}
