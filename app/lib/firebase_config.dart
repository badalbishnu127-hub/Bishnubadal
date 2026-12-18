import 'dart:io';

import 'package:firebase_core/firebase_core.dart';

/// Firebase settings come in at build time (no files to copy by hand):
///   --dart-define=FB_PROJECT_ID=... --dart-define=FB_SENDER_ID=...
///   --dart-define=FB_ANDROID_API_KEY=... --dart-define=FB_ANDROID_APP_ID=...
///   --dart-define=FB_IOS_API_KEY=...     --dart-define=FB_IOS_APP_ID=...
/// The deploy workflow fills these automatically. They are public app
/// identifiers, not secrets.
FirebaseOptions? gpvcFirebaseOptions() {
  const projectId = String.fromEnvironment('FB_PROJECT_ID');
  const senderId = String.fromEnvironment('FB_SENDER_ID');
  const androidKey = String.fromEnvironment('FB_ANDROID_API_KEY');
  const androidApp = String.fromEnvironment('FB_ANDROID_APP_ID');
  const iosKey = String.fromEnvironment('FB_IOS_API_KEY');
  const iosApp = String.fromEnvironment('FB_IOS_APP_ID');
  if (projectId.isEmpty) return null;
  final ios = Platform.isIOS;
  final apiKey = ios ? iosKey : androidKey;
  final appId = ios ? iosApp : androidApp;
  if (apiKey.isEmpty || appId.isEmpty) return null;
  return FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: senderId,
    projectId: projectId,
    iosBundleId: ios ? 'np.gpvc.gpvc' : null,
  );
}
