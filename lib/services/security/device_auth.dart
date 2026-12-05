import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

enum AuthOutcome { ok, cancelled, unavailable, lockedOut }

/// Fingerprint, face or the device PIN, through Android's own prompt.
class DeviceAuth {
  DeviceAuth([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();
  final LocalAuthentication _auth;

  /// True when the phone has a screen lock that can protect the app.
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<AuthOutcome> authenticate(String reason) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        // Device PIN is allowed too, so the lock works without biometrics.
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      return ok ? AuthOutcome.ok : AuthOutcome.cancelled;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.uiUnavailable => AuthOutcome.unavailable,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => AuthOutcome.lockedOut,
        _ => AuthOutcome.cancelled,
      };
    } on PlatformException {
      return AuthOutcome.unavailable;
    } on MissingPluginException {
      return AuthOutcome.unavailable;
    }
  }
}

/// Hides the app in the recent-apps view (MainActivity, `bucklog/window`).
class WindowSecurity {
  const WindowSecurity([this._ch = const MethodChannel('bucklog/window')]);
  final MethodChannel _ch;

  Future<void> setSecure(bool secure) async {
    try {
      await _ch.invokeMethod<void>('setSecure', {'secure': secure});
    } on MissingPluginException {
      // Tests and previews.
    }
  }
}
