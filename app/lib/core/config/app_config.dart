/// Build-time configuration. Values come from `--dart-define` so no secrets or
/// environment-specific values are hard-coded. Firebase itself is configured by
/// the native files (google-services.json / GoogleService-Info.plist).
class AppConfig {
  AppConfig._();

  /// Cloud Functions region (must match functions/src/lib/firebase.ts).
  static const functionsRegion = String.fromEnvironment('FUNCTIONS_REGION', defaultValue: 'asia-south1');

  /// Set to `true` to use the local Firebase Emulator Suite.
  static const useEmulators = bool.fromEnvironment('USE_EMULATORS');
  static const emulatorHost = String.fromEnvironment('EMULATOR_HOST', defaultValue: '10.0.2.2');

  /// Nepal emergency numbers.
  static const ambulanceEmergencyNumber = '102';
  static const policeEmergencyNumber = '100';

  /// Default country dialing code for phone input.
  static const defaultDialCode = '+977';

  /// Operator support contact shown in the app. Empty hides the option.
  static const supportPhone = String.fromEnvironment('SUPPORT_PHONE');
  static const supportEmail = String.fromEnvironment('SUPPORT_EMAIL', defaultValue: 'hiboshobdl@gmail.com');

  /// Web client ID (OAuth) required by google_sign_in on Android to obtain an
  /// ID token for Firebase. From Firebase console > Authentication > Google.
  static const googleServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  static const appVersion = '1.0.0';

  /// Kathmandu, used as the initial map camera before a GPS fix.
  static const defaultLat = 27.7172;
  static const defaultLng = 85.3240;
}
