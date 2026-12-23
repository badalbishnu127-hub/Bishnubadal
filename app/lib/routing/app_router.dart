import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/enums.dart';
import '../data/repositories/auth_repository.dart';
import '../features/auth/account_recovery_screen.dart';
import '../features/auth/link_phone_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/otp_screen.dart';
import '../features/auth/role_selection_screen.dart';
import '../features/auth/suspended_screen.dart';
import '../features/common/booking_details_screen.dart';
import '../features/common/notifications_screen.dart';
import '../features/common/profile_screen.dart';
import '../features/common/settings_screen.dart';
import '../features/common/support_screen.dart';
import '../features/driver/driver_dashboard_screen.dart';
import '../features/driver/driver_earnings_screen.dart';
import '../features/driver/driver_registration_screen.dart';
import '../features/driver/driver_shell.dart';
import '../features/driver/driver_trip_screen.dart';
import '../features/driver/driver_trips_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/patient/booking_history_screen.dart';
import '../features/patient/booking_screen.dart';
import '../features/patient/emergency_contacts_screen.dart';
import '../features/patient/emergency_screen.dart';
import '../features/patient/patient_home_screen.dart';
import '../features/patient/patient_shell.dart';
import '../features/patient/tracking_screen.dart';
import '../features/ride/ride_booking_screen.dart';
import '../features/session/session_providers.dart';

class Routes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const login = '/login';
  static const otp = '/otp';
  static const linkPhone = '/link-phone';
  static const recovery = '/recovery';
  static const role = '/role';
  static const suspended = '/suspended';

  static const patientHome = '/patient';
  static const patientHistory = '/patient/history';
  static const patientProfile = '/patient/profile';
  static const book = '/patient/book';
  static const emergency = '/patient/emergency';
  static const contacts = '/patient/contacts';
  static const ride = '/patient/ride';
  static const delivery = '/patient/delivery';
  static String tracking(String id) => '/patient/booking/$id';

  static const driverHome = '/driver';
  static const driverTrips = '/driver/trips';
  static const driverEarnings = '/driver/earnings';
  static const driverProfile = '/driver/profile';
  static const driverRegister = '/driver/register';
  static String driverTrip(String id) => '/driver/trip/$id';

  static const notifications = '/notifications';
  static const settings = '/settings';
  static const support = '/support';
  static String bookingDetails(String id) => '/booking/$id';
}

/// Bridges Riverpod session state to GoRouter's refresh mechanism.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(authUserProvider, (_, _) => notifyListeners());
    ref.listen(appUserProvider, (_, _) => notifyListeners());
  }
}

const _publicRoutes = {Routes.welcome, Routes.login, Routes.otp, Routes.recovery};
const _onboardingRoutes = {
  Routes.splash,
  Routes.welcome,
  Routes.login,
  Routes.otp,
  Routes.linkPhone,
  Routes.recovery,
  Routes.role,
  Routes.suspended,
};

/// Pure redirect decision so it can be unit-tested.
String? decideRedirect({
  required String location,
  required bool authLoading,
  required bool signedIn,
  required bool phoneVerified,
  required bool profileLoading,
  required bool profileExists,
  required bool suspended,
  required UserRole? role,
}) {
  if (authLoading) return location == Routes.splash ? null : Routes.splash;
  if (!signedIn) return _publicRoutes.contains(location) ? null : Routes.welcome;
  if (!phoneVerified) {
    return {Routes.linkPhone, Routes.otp, Routes.recovery}.contains(location) ? null : Routes.linkPhone;
  }
  if (profileLoading || !profileExists) return location == Routes.splash ? null : Routes.splash;
  if (suspended) return location == Routes.suspended ? null : Routes.suspended;
  if (role == null) return location == Routes.role ? null : Routes.role;
  final home = role == UserRole.patient ? Routes.patientHome : Routes.driverHome;
  if (_onboardingRoutes.contains(location)) return home;
  if (role == UserRole.patient && location.startsWith('/driver')) return home;
  if (role == UserRole.driver && location.startsWith('/patient')) return home;
  return null;
}

final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authUserProvider);
      final user = auth.value;
      final profile = ref.read(appUserProvider);
      return decideRedirect(
        location: state.matchedLocation,
        authLoading: auth.isLoading && !auth.hasValue,
        signedIn: user != null,
        phoneVerified: AuthRepository.hasVerifiedPhone(user),
        profileLoading: profile.isLoading && !profile.hasValue,
        profileExists: profile.value != null,
        suspended: profile.value?.suspended ?? false,
        role: profile.value?.role,
      );
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: Routes.otp,
        builder: (_, s) => OtpScreen(args: s.extra! as OtpArgs),
      ),
      GoRoute(path: Routes.linkPhone, builder: (_, _) => const LinkPhoneScreen()),
      GoRoute(path: Routes.recovery, builder: (_, _) => const AccountRecoveryScreen()),
      GoRoute(path: Routes.role, builder: (_, _) => const RoleSelectionScreen()),
      GoRoute(path: Routes.suspended, builder: (_, _) => const SuspendedScreen()),

      // ---- patient ----
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => PatientShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.patientHome, builder: (_, _) => const PatientHomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.patientHistory, builder: (_, _) => const BookingHistoryScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.patientProfile, builder: (_, _) => const ProfileScreen()),
          ]),
        ],
      ),
      GoRoute(
        path: Routes.book,
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, s) => BookingScreen(
          initialCondition: PatientCondition.fromWire(s.uri.queryParameters['condition']),
          initialCaseType: CaseType.fromWire(s.uri.queryParameters['case']),
          initialRequester: RequesterRelation.fromWire(s.uri.queryParameters['for']),
        ),
      ),
      GoRoute(path: Routes.emergency, parentNavigatorKey: rootNavigatorKey, builder: (_, s) => EmergencyScreen(
          initialCaseType: CaseType.fromWire(s.uri.queryParameters['case']),
          initialRequester: RequesterRelation.fromWire(s.uri.queryParameters['for']),
        ),
      ),
      GoRoute(
        path: Routes.ride,
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, s) => RideBookingScreen(initialVehicle: RideVehicle.fromWire(s.uri.queryParameters['vehicle'])),
      ),
      GoRoute(
        path: Routes.delivery,
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, s) => RideBookingScreen(
          delivery: true,
          initialVehicle: RideVehicle.fromWire(s.uri.queryParameters['vehicle']),
        ),
      ),
      GoRoute(
        path: Routes.contacts,
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, _) => const EmergencyContactsScreen(),
      ),
      GoRoute(
        path: '/patient/booking/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, s) => TrackingScreen(bookingId: s.pathParameters['id']!),
      ),

      // ---- driver ----
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => DriverShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.driverHome, builder: (_, _) => const DriverDashboardScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.driverTrips, builder: (_, _) => const DriverTripsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.driverEarnings, builder: (_, _) => const DriverEarningsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.driverProfile, builder: (_, _) => const ProfileScreen()),
          ]),
        ],
      ),
      GoRoute(
        path: Routes.driverRegister,
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, _) => const DriverRegistrationScreen(),
      ),
      GoRoute(
        path: '/driver/trip/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, s) => DriverTripScreen(bookingId: s.pathParameters['id']!),
      ),

      // ---- shared ----
      GoRoute(path: Routes.notifications, builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: Routes.support,
        builder: (_, s) => SupportScreen(bookingId: s.uri.queryParameters['bookingId']),
      ),
      GoRoute(
        path: '/booking/:id',
        builder: (_, s) => BookingDetailsScreen(bookingId: s.pathParameters['id']!),
      ),
    ],
  );
});
