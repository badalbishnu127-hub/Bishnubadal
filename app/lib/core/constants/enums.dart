import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// Mirrors functions/src/domain/types.ts. The wire value is `name` in snake_case.
enum BookingStatus {
  searching('searching'),
  driverAssigned('driver_assigned'),
  accepted('accepted'),
  onTheWay('on_the_way'),
  arrived('arrived'),
  pickedUp('picked_up'),
  reachedHospital('reached_hospital'),
  completed('completed'),
  cancelled('cancelled');

  const BookingStatus(this.wire);
  final String wire;

  static BookingStatus fromWire(String? v) =>
      BookingStatus.values.firstWhere((s) => s.wire == v, orElse: () => BookingStatus.searching);

  bool get isActive => this != completed && this != cancelled;
  bool get hasDriver => index >= accepted.index && index <= completed.index;
  bool get patientCanCancel => index <= arrived.index;
  bool get driverCanWithdraw => index >= driverAssigned.index && index <= arrived.index;

  /// The next step a driver performs from this status, or null.
  BookingStatus? get nextDriverStep => switch (this) {
        accepted => onTheWay,
        onTheWay => arrived,
        arrived => pickedUp,
        pickedUp => reachedHospital,
        reachedHospital => completed,
        _ => null,
      };

  String label(AppLocalizations l) => switch (this) {
        searching => l.statusSearching,
        driverAssigned => l.statusDriverAssigned,
        accepted => l.statusAccepted,
        onTheWay => l.statusOnTheWay,
        arrived => l.statusArrived,
        pickedUp => l.statusPickedUp,
        reachedHospital => l.statusReachedHospital,
        completed => l.statusCompleted,
        cancelled => l.statusCancelled,
      };

  String driverAction(AppLocalizations l) => switch (this) {
        onTheWay => l.markOnTheWay,
        arrived => l.markArrived,
        pickedUp => l.markPickedUp,
        reachedHospital => l.markReachedHospital,
        completed => l.markCompleted,
        _ => label(l),
      };

  /// Patient-facing progress steps (excludes searching/cancelled bookkeeping).
  static const timeline = [accepted, onTheWay, arrived, pickedUp, reachedHospital, completed];

  /// Ride sharing has no hospital step: the trip goes from started to completed.
  static const rideTimeline = [accepted, onTheWay, arrived, pickedUp, completed];

  /// Next driver step, taking the service into account.
  BookingStatus? nextStepFor({required bool ride, bool delivery = false}) =>
      ride && this == pickedUp ? completed : nextDriverStep;

  /// Status label with ride wording ("Rider on the way", "Trip started").
  String labelFor(AppLocalizations l, {required bool ride, bool delivery = false}) {
    if (!ride) return label(l);
    if (delivery) {
      return switch (this) {
        searching => l.deliveryStatusSearching,
        accepted => l.deliveryStatusAccepted,
        onTheWay => l.deliveryStatusOnTheWay,
        arrived => l.deliveryStatusArrived,
        pickedUp => l.deliveryStatusPickedUp,
        completed => l.deliveryStatusDelivered,
        _ => label(l),
      };
    }
    return switch (this) {
      searching => l.rideStatusSearching,
      accepted => l.rideStatusAccepted,
      onTheWay => l.rideStatusOnTheWay,
      arrived => l.rideStatusArrived,
      pickedUp => l.rideStatusStarted,
      completed => l.statusCompleted,
      _ => label(l),
    };
  }

  /// Driver button text with ride wording.
  String driverActionFor(AppLocalizations l, {required bool ride, bool delivery = false}) {
    if (!ride) return driverAction(l);
    if (delivery) {
      return switch (this) {
        pickedUp => l.markParcelCollected,
        completed => l.markParcelDelivered,
        _ => driverAction(l),
      };
    }
    return switch (this) {
      pickedUp => l.markRideStarted,
      completed => l.markRideCompleted,
      _ => driverAction(l),
    };
  }
}

/// The two services offered after login. Mirrors SERVICES in functions.
enum AppService {
  ambulance('ambulance'),
  ride('ride'),
  delivery('delivery');

  const AppService(this.wire);
  final String wire;

  static AppService fromWire(String? v) =>
      AppService.values.firstWhere((s) => s.wire == v, orElse: () => AppService.ambulance);
}

/// Parcel size for a delivery. A bike carries small and medium only. Mirrors PACKAGE_SIZES.
enum PackageSize {
  small('small'),
  medium('medium'),
  large('large');

  const PackageSize(this.wire);
  final String wire;

  static PackageSize fromWire(String? v) =>
      PackageSize.values.firstWhere((p) => p.wire == v, orElse: () => PackageSize.small);

  bool fitsOn(RideVehicle v) => v == RideVehicle.car || this != large;

  String label(AppLocalizations l) => switch (this) {
        small => l.parcelSmall,
        medium => l.parcelMedium,
        large => l.parcelLarge,
      };

  String description(AppLocalizations l) => switch (this) {
        small => l.parcelSmallDesc,
        medium => l.parcelMediumDesc,
        large => l.parcelLargeDesc,
      };
}

/// Who pays the delivery fare in cash. Mirrors DELIVERY_PAYERS.
enum DeliveryPayer {
  sender('sender'),
  receiver('receiver');

  const DeliveryPayer(this.wire);
  final String wire;

  static DeliveryPayer fromWire(String? v) => v == 'receiver' ? receiver : sender;

  String label(AppLocalizations l) => switch (this) {
        sender => l.payerMe,
        receiver => l.payerReceiver,
      };
}

/// Ride-sharing vehicles. Mirrors RIDE_VEHICLES in functions.
enum RideVehicle {
  bike('bike', 1),
  car('car', 4);

  const RideVehicle(this.wire, this.seats);
  final String wire;
  final int seats;

  static RideVehicle? fromWire(String? v) {
    for (final r in RideVehicle.values) {
      if (r.wire == v) return r;
    }
    return null;
  }

  IconData get icon => switch (this) {
        bike => Icons.two_wheeler,
        car => Icons.local_taxi,
      };

  String label(AppLocalizations l) => switch (this) {
        bike => l.rideBike,
        car => l.rideCar,
      };

  String description(AppLocalizations l) => switch (this) {
        bike => l.rideBikeDesc,
        car => l.rideCarDesc,
      };

  String deliveryDescription(AppLocalizations l) => switch (this) {
        bike => l.deliveryBikeDesc,
        car => l.deliveryCarDesc,
      };
}

/// What a driver drives. Mirrors VEHICLE_KINDS in functions.
enum VehicleKind {
  ambulance('ambulance'),
  bike('bike'),
  car('car');

  const VehicleKind(this.wire);
  final String wire;

  static VehicleKind fromWire(String? v) =>
      VehicleKind.values.firstWhere((k) => k.wire == v, orElse: () => VehicleKind.ambulance);

  bool get isRide => this != ambulance;

  IconData get icon => switch (this) {
        ambulance => Icons.local_hospital_outlined,
        bike => Icons.two_wheeler,
        car => Icons.local_taxi,
      };

  String label(AppLocalizations l) => switch (this) {
        ambulance => l.vehicleAmbulance,
        bike => l.rideBike,
        car => l.rideCar,
      };
}

enum PatientCondition {
  normal('normal', 3),
  medium('medium', 2),
  critical('critical', 1);

  const PatientCondition(this.wire, this.priority);
  final String wire;
  final int priority;

  static PatientCondition fromWire(String? v) =>
      PatientCondition.values.firstWhere((c) => c.wire == v, orElse: () => PatientCondition.normal);

  Color get color => switch (this) {
        normal => AppColors.normal,
        medium => AppColors.medium,
        critical => AppColors.critical,
      };

  Color get softColor => switch (this) {
        normal => AppColors.normalSoft,
        medium => AppColors.mediumSoft,
        critical => AppColors.criticalSoft,
      };

  IconData get icon => switch (this) {
        normal => Icons.health_and_safety_outlined,
        medium => Icons.warning_amber_rounded,
        critical => Icons.emergency,
      };

  String label(AppLocalizations l) => switch (this) {
        normal => l.conditionNormal,
        medium => l.conditionMedium,
        critical => l.conditionCritical,
      };

  String description(AppLocalizations l) => switch (this) {
        normal => l.conditionNormalDesc,
        medium => l.conditionMediumDesc,
        critical => l.conditionCriticalDesc,
      };
}

/// What happened. Mirrors CASE_TYPES in functions/src/domain/types.ts.
enum CaseType {
  medical('medical'),
  accident('accident');

  const CaseType(this.wire);
  final String wire;

  static CaseType fromWire(String? v) => CaseType.values.firstWhere((c) => c.wire == v, orElse: () => CaseType.medical);

  IconData get icon => switch (this) {
        medical => Icons.medical_services_outlined,
        accident => Icons.car_crash_outlined,
      };

  String label(AppLocalizations l) => switch (this) {
        medical => l.caseMedical,
        accident => l.caseAccident,
      };

  String description(AppLocalizations l) => switch (this) {
        medical => l.caseMedicalDesc,
        accident => l.caseAccidentDesc,
      };
}

/// Who is asking for the ambulance. Mirrors REQUESTER_RELATIONS in functions.
enum RequesterRelation {
  self('self'),
  known('known'),
  bystander('bystander');

  const RequesterRelation(this.wire);
  final String wire;

  static RequesterRelation fromWire(String? v) =>
      RequesterRelation.values.firstWhere((r) => r.wire == v, orElse: () => RequesterRelation.self);

  IconData get icon => switch (this) {
        self => Icons.person_outline,
        known => Icons.family_restroom,
        bystander => Icons.volunteer_activism_outlined,
      };

  String label(AppLocalizations l) => switch (this) {
        self => l.forMyself,
        known => l.forSomeoneIKnow,
        bystander => l.forBystander,
      };

  String description(AppLocalizations l) => switch (this) {
        self => l.forMyselfDesc,
        known => l.forSomeoneIKnowDesc,
        bystander => l.forBystanderDesc,
      };
}

/// Years of driving experience, as ranges. Mirrors DRIVING_EXPERIENCE in functions.
enum DrivingExperience {
  lt1('lt1'),
  y1to2('1-2'),
  y3to5('3-5'),
  y6to10('6-10'),
  y10plus('10+');

  const DrivingExperience(this.wire);
  final String wire;

  static DrivingExperience? fromWire(String? v) {
    for (final e in DrivingExperience.values) {
      if (e.wire == v) return e;
    }
    return null;
  }

  String label(AppLocalizations l) => switch (this) {
        lt1 => l.experienceLt1,
        y1to2 => l.experienceYears('1–2'),
        y3to5 => l.experienceYears('3–5'),
        y6to10 => l.experienceYears('6–10'),
        y10plus => l.experienceYears('10+'),
      };
}

enum AmbulanceType {
  any('any'),
  basic('basic'),
  advanced('advanced'),
  icu('icu'),
  neonatal('neonatal'),
  mortuary('mortuary');

  const AmbulanceType(this.wire);
  final String wire;

  static AmbulanceType fromWire(String? v) =>
      AmbulanceType.values.firstWhere((t) => t.wire == v, orElse: () => AmbulanceType.any);

  /// Types a driver can register (excludes `any`).
  static const registrable = [basic, advanced, icu, neonatal, mortuary];

  String label(AppLocalizations l) => switch (this) {
        any => l.typeAny,
        basic => l.typeBasic,
        advanced => l.typeAdvanced,
        icu => l.typeIcu,
        neonatal => l.typeNeonatal,
        mortuary => l.typeMortuary,
      };
}

enum VerificationStatus {
  unsubmitted('unsubmitted'),
  pending('pending'),
  approved('approved'),
  rejected('rejected'),
  suspended('suspended');

  const VerificationStatus(this.wire);
  final String wire;

  static VerificationStatus fromWire(String? v) =>
      VerificationStatus.values.firstWhere((s) => s.wire == v, orElse: () => VerificationStatus.unsubmitted);

  bool get canEditDocuments => this == unsubmitted || this == rejected;
}

enum UserRole {
  patient('patient'),
  driver('driver');

  const UserRole(this.wire);
  final String wire;

  static UserRole? fromWire(String? v) {
    for (final r in UserRole.values) {
      if (r.wire == v) return r;
    }
    return null;
  }
}

enum CancelReason {
  changedMind('changed_mind'),
  foundOtherTransport('found_other_transport'),
  driverTooFar('driver_too_far'),
  driverNotResponding('driver_not_responding'),
  wrongLocation('wrong_location'),
  emergencyServicesCalled('emergency_services_called'),
  other('other');

  const CancelReason(this.wire);
  final String wire;

  String label(AppLocalizations l) => switch (this) {
        changedMind => l.reasonChangedMind,
        foundOtherTransport => l.reasonOtherTransport,
        driverTooFar => l.reasonDriverFar,
        driverNotResponding => l.reasonDriverNotResponding,
        wrongLocation => l.reasonWrongLocation,
        emergencyServicesCalled => l.reasonEmergencyServices,
        other => l.reasonOther,
      };
}

enum ComplaintCategory {
  service('service'),
  driver('driver'),
  patient('patient'),
  payment('payment'),
  app('app'),
  safety('safety'),
  other('other');

  const ComplaintCategory(this.wire);
  final String wire;

  String label(AppLocalizations l) => switch (this) {
        service => l.catService,
        driver => l.catDriver,
        patient => l.catPatient,
        payment => l.catPayment,
        app => l.catApp,
        safety => l.catSafety,
        other => l.catOther,
      };
}
