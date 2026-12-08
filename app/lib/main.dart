import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/brand.dart';
import 'data/services/firebase_providers.dart';
import 'data/services/push_service.dart';
import 'features/session/session_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = await SharedPreferences.getInstance();

  // Firebase reads its configuration from android/app/google-services.json and
  // ios/Runner/GoogleService-Info.plist. No credentials are embedded in Dart code.
  try {
    await Firebase.initializeApp();
    await connectEmulatorsIfEnabled();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (e) {
    debugPrint('Firebase initialisation failed: $e');
    runApp(const ConfigErrorApp());
    return;
  }

  runApp(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const AmbulinkApp(),
    ),
  );
}

/// Shown when the build has no Firebase configuration, instead of crashing.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AmbulinkLogo(size: 72),
                SizedBox(height: 24),
                Text('Setup required', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                SizedBox(height: 12),
                Text(
                  'AMBULINK could not connect to its backend. Firebase is not configured for this build. '
                  'See docs/SETUP.md.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
