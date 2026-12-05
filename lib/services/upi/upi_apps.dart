import 'package:flutter/services.dart';

/// A UPI app installed on the phone.
class UpiApp {
  const UpiApp({
    required this.package,
    required this.label,
    this.version = '',
    this.icon,
    this.opensUpiLinks = true,
  });

  final String package;
  final String label;
  final String version;

  /// PNG of the app's launcher icon, when the platform provided one.
  final Uint8List? icon;

  /// False when installed but it did not answer a upi://pay probe.
  final bool opensUpiLinks;

  /// Short, familiar names for the big three.
  String get shortName => knownUpiApps[package] ?? label;

  @override
  bool operator ==(Object other) => other is UpiApp && other.package == package;

  @override
  int get hashCode => package.hashCode;
}

/// Package names from the Architecture Plan (BHIM added in the spike).
const knownUpiApps = {
  'com.google.android.apps.nbu.paisa.user': 'GPay',
  'com.phonepe.app': 'PhonePe',
  'net.one97.paytm': 'Paytm',
  'in.org.npci.upiapp': 'BHIM',
};

/// What came back from opening a UPI app. Only used to tell "the person
/// returned" from "it never opened"; the UPI app's own result data is
/// unreliable (spike findings) and is not used to decide anything.
sealed class UpiLaunchResult {
  const UpiLaunchResult();
}

class UpiReturned extends UpiLaunchResult {
  const UpiReturned({this.resultCode, this.rawResponse});
  final String? resultCode;

  /// Kept for diagnostics only.
  final String? rawResponse;
}

class UpiLaunchFailed extends UpiLaunchResult {
  const UpiLaunchFailed(this.code, this.message);

  /// not_found, busy, launch_failed.
  final String code;
  final String message;
}

/// The platform side of UPI: finding apps and opening them. Backed by the
/// `bucklog/upi` channel in MainActivity.kt.
class UpiPlatform {
  const UpiPlatform([this._ch = const MethodChannel('bucklog/upi')]);
  final MethodChannel _ch;

  Future<List<UpiApp>> installedApps() async {
    try {
      final list =
          await _ch.invokeListMethod<Map>('installedUpiApps') ?? const [];
      final apps = [
        for (final m in list)
          UpiApp(
            package: m['package'] as String,
            label: m['label'] as String? ?? m['package'] as String,
            version: m['version'] as String? ?? '',
            icon: m['icon'] as Uint8List?,
            opensUpiLinks: m['opensUpiLinks'] as bool? ?? true,
          ),
      ];
      // Known apps first, in a stable order.
      final order = knownUpiApps.keys.toList();
      apps.sort((a, b) {
        final ia = order.indexOf(a.package), ib = order.indexOf(b.package);
        if (ia >= 0 && ib >= 0) return ia.compareTo(ib);
        if (ia >= 0) return -1;
        if (ib >= 0) return 1;
        return a.label.toLowerCase().compareTo(b.label.toLowerCase());
      });
      return apps;
    } on MissingPluginException {
      return const [];
    }
  }

  /// Opens [link] in [package] (or the system chooser when null) and
  /// completes when the person comes back.
  Future<UpiLaunchResult> launchLink(String link, {String? package}) =>
      _call('launch', {'link': link, 'package': package});

  /// Opens the app's home screen without a link (the fallback for payees
  /// the apps refuse from a link) and completes when the person comes back.
  Future<UpiLaunchResult> openApp(String package) =>
      _call('openApp', {'package': package});

  Future<UpiLaunchResult> _call(String method, Map<String, Object?> args) async {
    try {
      final r = await _ch.invokeMapMethod<String, Object?>(method, args);
      final extras = (r?['extras'] as Map?)?.cast<String, Object?>() ?? const {};
      return UpiReturned(
        resultCode: r?['resultCode'] as String?,
        rawResponse: (extras['response'] ?? extras['Status'])?.toString(),
      );
    } on PlatformException catch (e) {
      return UpiLaunchFailed(e.code, e.message ?? 'Could not open the UPI app');
    } on MissingPluginException {
      return const UpiLaunchFailed('unsupported', 'UPI apps are not available here');
    }
  }
}
