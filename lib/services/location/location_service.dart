import 'package:geolocator/geolocator.dart';

import '../../core/domain/models.dart';

/// One-shot location when a payment starts. Never throws: if location is off,
/// refused, or slow, the payment simply saves without a place.
class LocationService {
  const LocationService();

  /// Asks for permission the first time (the first payment), then returns
  /// the current position, or null.
  Future<GeoPoint?> capture({Duration timeout = const Duration(seconds: 8)}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever ||
          perm == LocationPermission.unableToDetermine) {
        return null;
      }
      try {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: timeout,
          ),
        );
        return GeoPoint(pos.latitude, pos.longitude);
      } catch (_) {
        final last = await Geolocator.getLastKnownPosition();
        return last == null ? null : GeoPoint(last.latitude, last.longitude);
      }
    } catch (_) {
      return null;
    }
  }

  /// Whether a payment can capture location without asking.
  Future<bool> isGranted() async {
    try {
      final perm = await Geolocator.checkPermission();
      return perm == LocationPermission.always ||
          perm == LocationPermission.whileInUse;
    } catch (_) {
      return false;
    }
  }
}
