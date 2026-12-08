import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/booking_repository.dart';
import '../../data/repositories/driver_repository.dart';
import '../../data/repositories/user_repository.dart';

/// Signed-in user's profile document (null when signed out or not created yet).
final appUserProvider = StreamProvider<AppUser?>((ref) {
  final user = ref.watch(authUserProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(user.uid);
});

final patientProfileProvider = StreamProvider<PatientProfile>((ref) {
  final uid = ref.watch(authUserProvider).value?.uid;
  if (uid == null) return Stream.value(const PatientProfile());
  return ref.watch(userRepositoryProvider).watchPatient(uid);
});

/// The patient's current active booking, if any.
final activeBookingProvider = StreamProvider<Booking?>((ref) {
  final id = ref.watch(patientProfileProvider).value?.activeBookingId;
  if (id == null) return Stream.value(null);
  return ref.watch(bookingRepositoryProvider).watchBooking(id);
});

final bookingProvider = StreamProvider.autoDispose.family<Booking?, String>(
  (ref, id) => ref.watch(bookingRepositoryProvider).watchBooking(id),
);

final driverProfileProvider = StreamProvider<DriverProfile?>((ref) {
  final uid = ref.watch(authUserProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(driverRepositoryProvider).watchDriver(uid);
});

final ambulanceProvider = StreamProvider<Ambulance?>((ref) {
  final uid = ref.watch(authUserProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(driverRepositoryProvider).watchAmbulance(uid);
});

final driverPresenceProvider = StreamProvider<DriverPresence>((ref) {
  final uid = ref.watch(authUserProvider).value?.uid;
  if (uid == null) return Stream.value(DriverPresence.offline);
  return ref.watch(driverRepositoryProvider).watchPresence(uid);
});

final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  final uid = ref.watch(authUserProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(userRepositoryProvider).watchNotifications(uid);
});

final emergencyContactsProvider = StreamProvider<List<EmergencyContact>>((ref) {
  final uid = ref.watch(authUserProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(userRepositoryProvider).watchContacts(uid);
});

final connectivityProvider = StreamProvider<bool>((ref) async* {
  final c = Connectivity();
  bool online(List<ConnectivityResult> r) => r.any((x) => x != ConnectivityResult.none);
  yield online(await c.checkConnectivity());
  yield* c.onConnectivityChanged.map(online);
});

final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Overridden in main()'),
);

/// App language. Persisted locally and mirrored to the profile so the server
/// sends notifications in the same language.
class LocaleController extends Notifier<Locale> {
  static const _key = 'locale';

  @override
  Locale build() {
    final code = ref.watch(sharedPrefsProvider).getString(_key);
    return Locale(code == 'ne' ? 'ne' : 'en');
  }

  Future<void> set(String code) async {
    state = Locale(code);
    await ref.read(sharedPrefsProvider).setString(_key, code);
    final uid = ref.read(authUserProvider).value?.uid;
    if (uid != null && ref.read(appUserProvider).value != null) {
      try {
        await ref.read(userRepositoryProvider).setLanguage(uid, code);
      } catch (_) {}
    }
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale>(LocaleController.new);
