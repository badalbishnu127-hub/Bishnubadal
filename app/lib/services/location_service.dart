import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:geolocator/geolocator.dart';

import '../models/models.dart';

enum LocationState { unknown, ok, serviceOff, denied }

class LocationService {
  final Battery _battery = Battery();
  StreamSubscription<Position>? _stream;
  LocationFix? last;

  Future<LocationState> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return LocationState.serviceOff;
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
      return LocationState.denied;
    }
    return LocationState.ok;
  }

  Future<int?> _batteryPct() async {
    try {
      return await _battery.batteryLevel;
    } catch (_) {
      return null;
    }
  }

  static Future<String> network() async {
    try {
      final r = await Connectivity().checkConnectivity();
      if (r.contains(ConnectivityResult.wifi)) return 'wifi';
      if (r.contains(ConnectivityResult.mobile)) return 'mobile';
      if (r.contains(ConnectivityResult.ethernet)) return 'ethernet';
      return 'none';
    } catch (_) {
      return 'unknown';
    }
  }

  Future<LocationFix> _fix(Position p) async => last = LocationFix(
        p.latitude,
        p.longitude,
        accuracyM: p.accuracy,
        batteryPct: await _batteryPct(),
        network: await network(),
      );

  /// Best effort: fresh GPS fix within 8 s, else last known position, else null.
  Future<LocationFix?> current() async {
    if (await ensurePermission() != LocationState.ok) return last;
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      return await _fix(p);
    } catch (_) {
      try {
        final p = await Geolocator.getLastKnownPosition();
        if (p != null) return await _fix(p);
      } catch (_) {}
      return last;
    }
  }

  /// Continuous updates during an active emergency only.
  void startTracking(void Function(LocationFix) onFix) {
    _stream?.cancel();
    _stream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 15,
      ),
    ).listen((p) async => onFix(await _fix(p)), onError: (_) {});
  }

  void stopTracking() {
    _stream?.cancel();
    _stream = null;
  }
}
