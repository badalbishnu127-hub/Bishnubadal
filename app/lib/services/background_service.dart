import 'dart:io';

import 'package:flutter/services.dart';

/// Keeps protection running when the screen is off / app is in background.
///
/// Android: a native foreground service (type microphone|location) with a
/// visible "GPVC protection is on" notification — required by Android.
/// iOS: the app declares the `audio` and `location` background modes, so iOS
/// keeps listening while a session that started in the foreground is active.
class BackgroundService {
  static const _ch = MethodChannel('gpvc/protection');

  static Future<bool> start({required String title, required String text}) async {
    if (!Platform.isAndroid) return true;
    try {
      return await _ch.invokeMethod<bool>('start', {'title': title, 'text': text}) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> stop() async {
    if (!Platform.isAndroid) return;
    try {
      await _ch.invokeMethod('stop');
    } catch (_) {}
  }
}
