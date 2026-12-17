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
