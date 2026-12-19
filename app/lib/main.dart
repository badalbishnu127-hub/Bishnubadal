import 'package:cryptography_flutter/cryptography_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'firebase_config.dart';
import 'screens/shell.dart';
import 'services/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Native (fast) PBKDF2 / AES-GCM for the security wall.
  FlutterCryptography.enable();
  // Firebase is optional at runtime: without google-services.json /
  // GoogleService-Info.plist the app still works offline (SMS fallback).
  try {
    // Options from --dart-define, else google-services.json / GoogleService-Info.plist.
    await Firebase.initializeApp(options: gpvcFirebaseOptions());
  } catch (_) {}
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final state = AppState();
  await state.init();
  runApp(GpvcApp(state: state));
}

class GpvcApp extends StatelessWidget {
  final AppState state;
  const GpvcApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GPVC',
      debugShowCheckedModeBanner: false,
      theme: gpvcTheme(),
      home: Shell(state: state),
    );
  }
}
