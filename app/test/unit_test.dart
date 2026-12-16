import 'package:ambulink/core/constants/enums.dart';
import 'package:ambulink/core/utils/geo.dart';
import 'package:ambulink/core/utils/validators.dart';
import 'package:ambulink/data/models/models.dart';
import 'package:ambulink/routing/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.normalizePhone', () {
    test('accepts local Nepali mobile formats', () {
      expect(Validators.normalizePhone('9841234567'), '+9779841234567');
      expect(Validators.normalizePhone('984-123 4567'), '+9779841234567');
      expect(Validators.normalizePhone('+9779801234567'), '+9779801234567');
      expect(Validators.normalizePhone('9779761234567'), '+9779761234567');
      expect(Validators.normalizePhone('009779841234567'), '+9779841234567');
    });
    test('rejects invalid numbers', () {
      expect(Validators.normalizePhone(''), isNull);
      expect(Validators.normalizePhone('12345'), isNull);
      expect(Validators.normalizePhone('9541234567'), isNull); // not 96/97/98
      expect(Validators.normalizePhone('98412345'), isNull); // too short
    });
    test('accepts other international numbers', () {
      expect(Validators.normalizePhone('+919876543210'), '+919876543210');
    });
  });

  test('OTP, plate and licence checks', () {
    expect(Validators.isValidOtp('123456'), isTrue);
    expect(Validators.isValidOtp('12345a'), isFalse);
    expect(Validators.isPlausiblePlate('Ba 1 Ja 1234'), isTrue);
    expect(Validators.isPlausiblePlate('ab'), isFalse);
    expect(Validators.isPlausibleLicence('01-06-12345678'), isTrue);
    expect(Validators.isPlausibleLicence('x'), isFalse);
  });

  group('Geo', () {
    test('geohash matches the reference encoding', () {
      // Reference value from the geohash spec example (57.64911, 10.40744) → u4pruydqqv
      expect(Geohash.encode(57.64911, 10.40744), 'u4pruydqqv');
    });
    test('haversine Kathmandu → Pokhara is ~140 km', () {
      final d = GeoMath.haversineKm(27.7172, 85.3240, 28.2096, 83.9856);
      expect(d, inInclusiveRange(135, 145));
    });
    test('decodes Google polyline', () {
      final pts = decodePolyline('_p~iF~ps|U_ulLnnqC_mqNvxq`@');
      expect(pts.length, 3);
      expect(pts.first.$1, closeTo(38.5, 1e-5));
      expect(pts.first.$2, closeTo(-120.2, 1e-5));
      expect(pts.last.$1, closeTo(43.252, 1e-5));
    });
  });

  group('BookingStatus', () {
    test('wire round trip and driver steps', () {
      for (final s in BookingStatus.values) {
        expect(BookingStatus.fromWire(s.wire), s);
      }
      expect(BookingStatus.accepted.nextDriverStep, BookingStatus.onTheWay);
      expect(BookingStatus.reachedHospital.nextDriverStep, BookingStatus.completed);
      expect(BookingStatus.searching.nextDriverStep, isNull);
      expect(BookingStatus.completed.isActive, isFalse);
      expect(BookingStatus.pickedUp.patientCanCancel, isFalse);
      expect(BookingStatus.arrived.patientCanCancel, isTrue);
    });
    test('conditions are prioritised critical first', () {
      final sorted = [...PatientCondition.values]..sort((a, b) => a.priority.compareTo(b.priority));
      expect(sorted.first, PatientCondition.critical);
    });
  });

  test('Booking.fromMap parses server documents defensively', () {
    final b = Booking.fromMap('b1', {
      'patientId': 'p1',
      'condition': 'critical',
      'ambulanceType': 'basic',
      'status': 'on_the_way',
      'pickup': {'lat': 27.7, 'lng': 85.3, 'address': 'Thamel'},
      'offeredDriverIds': ['d1', 3, 'd2'],
      'payment': {'status': 'pending_collection', 'amount': 1200},
      'statusHistory': [
        {'status': 'accepted', 'at': 1700000000000},
        'garbage',
      ],
    });
    expect(b.isCritical, isTrue);
    expect(b.status, BookingStatus.onTheWay);
    expect(b.pickup.address, 'Thamel');
    expect(b.destination, isNull);
    expect(b.offeredDriverIds, ['d1', 'd2']);
    expect(b.paymentAmount, 1200);
    expect(b.timeOf(BookingStatus.accepted), isNotNull);

    final empty = Booking.fromMap('x', {});
    expect(empty.status, BookingStatus.searching);
    expect(empty.condition, PatientCondition.normal);

    final noDriver = Booking.fromMap('y', {'status': 'cancelled', 'cancelReason': 'no_driver_available'});
    expect(noDriver.noDriverAvailable, isTrue);
  });

  group('decideRedirect', () {
    String? go(
      String loc, {
      bool authLoading = false,
      bool signedIn = true,
      bool phone = true,
      bool profileLoading = false,
      bool exists = true,
      bool suspended = false,
      UserRole? role = UserRole.patient,
    }) =>
        decideRedirect(
          location: loc,
          authLoading: authLoading,
          signedIn: signedIn,
          phoneVerified: phone,
          profileLoading: profileLoading,
          profileExists: exists,
          suspended: suspended,
          role: role,
        );

    test('signed-out users only see public routes', () {
      expect(go(Routes.patientHome, signedIn: false), Routes.welcome);
      expect(go(Routes.login, signedIn: false), isNull);
    });
    test('Google-only users must link a phone first', () {
      expect(go(Routes.patientHome, phone: false), Routes.linkPhone);
      expect(go(Routes.otp, phone: false), isNull);
    });
    test('suspended users are locked out', () {
      expect(go(Routes.patientHome, suspended: true), Routes.suspended);
    });
    test('role selection and role separation', () {
      expect(go(Routes.patientHome, role: null), Routes.role);
      expect(go(Routes.driverHome, role: UserRole.patient), Routes.patientHome);
      expect(go(Routes.patientHome, role: UserRole.driver), Routes.driverHome);
      expect(go(Routes.welcome, role: UserRole.driver), Routes.driverHome);
      expect(go(Routes.notifications), isNull);
    });
    test('loading states hold on splash', () {
      expect(go(Routes.patientHome, authLoading: true), Routes.splash);
      expect(go(Routes.patientHome, profileLoading: true), Routes.splash);
    });
  });

  test('Booking.fromMap reads accident and third-party fields', () {
    final b = Booking.fromMap('acc', {
      'caseType': 'accident',
      'requesterRelation': 'bystander',
      'injuredCount': 3,
      'requesterName': 'Ram',
      'requesterPhone': '+9779841234567',
      'condition': 'critical',
    });
    expect(b.isAccident, isTrue);
    expect(b.requestedForOther, isTrue);
    expect(b.requesterRelation, RequesterRelation.bystander);
    expect(b.injuredCount, 3);
    // Older bookings without these fields stay medical / self.
    final old = Booking.fromMap('old', {});
    expect(old.caseType, CaseType.medical);
    expect(old.requesterRelation, RequesterRelation.self);
    expect(old.injuredCount, 1);
    expect(CaseType.fromWire('nonsense'), CaseType.medical);
  });
}
