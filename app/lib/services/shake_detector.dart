import 'dart:async';
import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';

/// Pure counting logic (testable): N strong shakes within a time window.
class ShakeCounter {
  final double threshold; // m/s² of user acceleration
  final int requiredShakes;
  final Duration window;
  final Duration minGap;
  final List<DateTime> _hits = [];
  DateTime? _last;

  ShakeCounter({
    this.threshold = 18,
    this.requiredShakes = 3,
    this.window = const Duration(seconds: 2),
    this.minGap = const Duration(milliseconds: 250),
  });

  /// Returns true when the shake gesture is complete.
  bool add(double x, double y, double z, DateTime now) {
    final mag = sqrt(x * x + y * y + z * z);
    if (mag < threshold) return false;
    if (_last != null && now.difference(_last!) < minGap) return false;
    _last = now;
    _hits.add(now);
    _hits.removeWhere((t) => now.difference(t) > window);
    if (_hits.length >= requiredShakes) {
      _hits.clear();
      return true;
    }
    return false;
  }
}

/// Discreet SOS: shake the phone hard 3 times.
class ShakeDetector {
  StreamSubscription<UserAccelerometerEvent>? _sub;
  final ShakeCounter _counter = ShakeCounter();

  void start(void Function() onShake) {
    _sub ??= userAccelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen((e) {
      if (_counter.add(e.x, e.y, e.z, DateTime.now())) onShake();
    }, onError: (_) {});
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
  }
}
