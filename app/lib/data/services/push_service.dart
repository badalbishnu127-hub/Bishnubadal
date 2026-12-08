import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/user_repository.dart';
import 'firebase_providers.dart';

/// Must be a top-level function. Notification messages are displayed by the OS
/// while the app is in the background, so nothing else is needed here.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {}

class PushTap {
  const PushTap({required this.type, this.bookingId});
  final String type;
  final String? bookingId;
}

/// FCM + local notifications. Push is best-effort: the app also observes
/// Firestore in real time, so a lost or blocked push never loses a request.
class PushService {
  PushService(this._messaging, this._users);
  final FirebaseMessaging _messaging;
  final UserRepository _users;
  final _local = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<PushTap>.broadcast();
  StreamSubscription<String>? _tokenSub;
  StreamSubscription<RemoteMessage>? _fgSub;
  StreamSubscription<RemoteMessage>? _openSub;
  String? _token;
  bool _initialized = false;

  Stream<PushTap> get taps => _taps.stream;

  static const emergencyChannel = AndroidNotificationChannel(
    'ambulink_emergency',
    'Emergency requests',
    description: 'Critical ambulance requests and urgent trip alerts',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );
  static const updatesChannel = AndroidNotificationChannel(
    'ambulink_updates',
    'Trip updates',
    description: 'Booking status and account updates',
    importance: Importance.high,
  );

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (r) => _emitPayload(r.payload),
      );
      final android = _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await android?.createNotificationChannel(emergencyChannel);
      await android?.createNotificationChannel(updatesChannel);

      await _messaging.setForegroundNotificationPresentationOptions(alert: false, badge: true, sound: false);
      _fgSub = FirebaseMessaging.onMessage.listen(_showForeground);
      _openSub = FirebaseMessaging.onMessageOpenedApp.listen((m) => _emit(m.data));
      final initial = await _messaging.getInitialMessage();
      if (initial != null) {
        // Deliver after listeners attach.
        Future<void>.delayed(const Duration(milliseconds: 600), () => _emit(initial.data));
      }
    } catch (e) {
      debugPrint('Push init failed: $e');
    }
  }

  Future<bool> requestPermission() async {
    try {
      final s = await _messaging.requestPermission(alert: true, badge: true, sound: true);
      return s.authorizationStatus == AuthorizationStatus.authorized ||
          s.authorizationStatus == AuthorizationStatus.provisional;
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
      return false;
    }
  }

  Future<bool> isPermitted() async {
    final s = await _messaging.getNotificationSettings();
    return s.authorizationStatus == AuthorizationStatus.authorized ||
        s.authorizationStatus == AuthorizationStatus.provisional;
  }

  /// Registers this device's token on the user's profile.
  Future<void> registerUser(String uid) async {
    try {
      await requestPermission();
      if (!kIsWeb && Platform.isIOS) {
        // APNs token must exist before an FCM token can be fetched on iOS.
        await _messaging.getAPNSToken();
      }
      // Registration tokens (getToken) are what firebase-admin's sendEachForMulticast
      // targets. The newer register()/FID direct-send API is not used by the backend.
      // ignore: deprecated_member_use
      _token = await _messaging.getToken();
      if (_token != null) await _users.addFcmToken(uid, _token!);
      await _tokenSub?.cancel();
      // ignore: deprecated_member_use
      _tokenSub = _messaging.onTokenRefresh.listen((t) async {
        _token = t;
        try {
          await _users.addFcmToken(uid, t);
        } catch (e) {
          debugPrint('Token refresh save failed: $e');
        }
      });
    } catch (e) {
      debugPrint('Push registration failed: $e');
    }
  }

  /// Removes this device's token on sign-out so the next user doesn't get alerts.
  Future<void> unregisterUser(String uid) async {
    await _tokenSub?.cancel();
    _tokenSub = null;
    // ignore: deprecated_member_use
    final t = _token ?? await _messaging.getToken().catchError((_) => null);
    if (t != null) {
      try {
        await _users.removeFcmToken(uid, t);
      } catch (e) {
        debugPrint('Token removal failed: $e');
      }
    }
    try {
      // ignore: deprecated_member_use
      await _messaging.deleteToken();
    } catch (_) {}
    _token = null;
  }

  Future<void> _showForeground(RemoteMessage m) async {
    final n = m.notification;
    if (n == null) return;
    final emergency = m.data['priority'] == 'emergency';
    final channel = emergency ? emergencyChannel : updatesChannel;
    try {
      await _local.show(
        id: m.hashCode & 0x7fffffff,
        title: n.title,
        body: n.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: channel.importance,
            priority: emergency ? Priority.max : Priority.high,
            category: emergency ? AndroidNotificationCategory.call : AndroidNotificationCategory.status,
            fullScreenIntent: emergency,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentSound: true,
            interruptionLevel: emergency ? InterruptionLevel.timeSensitive : InterruptionLevel.active,
          ),
        ),
        payload: jsonEncode(m.data),
      );
    } catch (e) {
      debugPrint('Local notification failed: $e');
    }
  }

  void _emitPayload(String? payload) {
    if (payload == null) return;
    try {
      _emit(Map<String, dynamic>.from(jsonDecode(payload) as Map));
    } catch (_) {}
  }

  void _emit(Map<String, dynamic> data) {
    final type = data['type'] as String? ?? '';
    final id = data['bookingId'] as String?;
    _taps.add(PushTap(type: type, bookingId: (id?.isEmpty ?? true) ? null : id));
  }

  Future<void> dispose() async {
    await _tokenSub?.cancel();
    await _fgSub?.cancel();
    await _openSub?.cancel();
    await _taps.close();
  }
}

final pushServiceProvider = Provider<PushService>((ref) {
  final s = PushService(ref.watch(messagingProvider), ref.watch(userRepositoryProvider));
  ref.onDispose(s.dispose);
  return s;
});
