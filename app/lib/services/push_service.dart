import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

/// Runs when a push arrives while the app is closed. The system shows the
/// notification itself; tapping it opens GPVC on the guardian screen.
@pragma('vm:entry-point')
Future<void> gpvcBackgroundMessage(RemoteMessage message) async {}

class PushService {
  String? token;
  void Function()? onAlertPush;

  Future<String?> init() async {
    try {
      final m = FirebaseMessaging.instance;
      FirebaseMessaging.onBackgroundMessage(gpvcBackgroundMessage);
      await m.requestPermission(alert: true, sound: true, badge: true, criticalAlert: false);
      await m.setForegroundNotificationPresentationOptions(alert: true, sound: true, badge: true);
      token = await m.getToken();
      FirebaseMessaging.onMessage.listen((msg) {
        if (msg.data['type'] == 'alert') onAlertPush?.call();
      });
      FirebaseMessaging.onMessageOpenedApp.listen((_) => onAlertPush?.call());
      final initial = await m.getInitialMessage();
      if (initial != null) onAlertPush?.call();
      return token;
    } catch (_) {
      return null; // Firebase not configured yet: guardian push disabled.
    }
  }

  Stream<String> get tokenRefresh {
    try {
      return FirebaseMessaging.instance.onTokenRefresh;
    } catch (_) {
      return const Stream.empty();
    }
  }
}
