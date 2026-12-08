import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/driver_repository.dart';
import '../../data/services/location_service.dart';

class DriverTrackingState {
  const DriverTrackingState({this.tracking = false, this.lastFix, this.error});
  final bool tracking;
  final Position? lastFix;
  final String? error;
}

/// Streams the driver's GPS position to `driver_locations/{uid}` while online.
/// Writes are throttled (every 5 s or 25 m) to keep battery and cost low.
class DriverLocationController extends Notifier<DriverTrackingState> {
  StreamSubscription<Position>? _sub;
  DateTime _lastWrite = DateTime(0);
  Position? _lastWritten;
  static const _minInterval = Duration(seconds: 5);
  static const _minDistanceM = 25.0;

  @override
  DriverTrackingState build() {
    ref.onDispose(() => _sub?.cancel());
    return const DriverTrackingState();
  }

  Future<void> start({required String notificationTitle, required String notificationText}) async {
    if (_sub != null) return;
    final uid = ref.read(authUserProvider).value?.uid;
    if (uid == null) return;
    final svc = ref.read(locationServiceProvider);
    if (await svc.ensurePermission() != LocationAccess.granted) {
      state = const DriverTrackingState(error: 'location');
      return;
    }
    state = DriverTrackingState(tracking: true, lastFix: state.lastFix);
    _sub = svc.driverStream(notificationTitle: notificationTitle, notificationText: notificationText).listen(
      (p) => _onFix(uid, p),
      onError: (Object e) {
        debugPrint('Driver location stream error: $e');
        state = DriverTrackingState(tracking: true, lastFix: state.lastFix, error: 'stream');
      },
    );
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    state = DriverTrackingState(lastFix: state.lastFix);
  }

  Future<void> _onFix(String uid, Position p) async {
    state = DriverTrackingState(tracking: true, lastFix: p);
    final now = DateTime.now();
    final moved = _lastWritten == null
        ? double.infinity
        : Geolocator.distanceBetween(_lastWritten!.latitude, _lastWritten!.longitude, p.latitude, p.longitude);
    if (now.difference(_lastWrite) < _minInterval && moved < _minDistanceM) return;
    _lastWrite = now;
    _lastWritten = p;
    try {
      await ref.read(driverRepositoryProvider).updateLocation(
            uid,
            lat: p.latitude,
            lng: p.longitude,
            heading: p.heading >= 0 ? p.heading : null,
            speed: p.speed >= 0 ? p.speed : null,
            accuracy: p.accuracy,
          );
    } catch (e) {
      // Offline: Firestore queues the write; permission errors mean we went offline server-side.
      debugPrint('Location write failed: $e');
    }
  }
}

final driverLocationControllerProvider =
    NotifierProvider<DriverLocationController, DriverTrackingState>(DriverLocationController.new);
