import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/enums.dart';

DateTime? _ts(Object? v) {
  if (v is Timestamp) return v.toDate();
  if (v is DateTime) return v;
  if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
  return null;
}

double? _d(Object? v) => v is num ? v.toDouble() : null;
String? _s(Object? v) => v is String ? v : null;

class Place {
  const Place({required this.lat, required this.lng, this.address = ''});
  final double lat;
  final double lng;
  final String address;

  static Place? fromMap(Object? m) {
    if (m is! Map) return null;
    final lat = _d(m['lat']);
    final lng = _d(m['lng']);
    if (lat == null || lng == null) return null;
    return Place(lat: lat, lng: lng, address: _s(m['address']) ?? '');
  }

  Map<String, dynamic> toMap() => {'lat': lat, 'lng': lng, 'address': address};

  String get displayName =>
      address.isNotEmpty ? address : '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';

  String get mapsLink => 'https://maps.google.com/?q=$lat,$lng';

  Place copyWith({String? address}) => Place(lat: lat, lng: lng, address: address ?? this.address);
}

class AppUser {
  const AppUser({
    required this.uid,
    required this.phone,
    this.displayName,
    this.email,
    this.photoUrl,
    this.role,
    this.language = 'en',
    this.suspended = false,
    this.fcmTokens = const [],
  });

  final String uid;
  final String phone;
  final String? displayName;
  final String? email;
  final String? photoUrl;
  final UserRole? role;
  final String language;
  final bool suspended;
  final List<String> fcmTokens;

  factory AppUser.fromMap(String id, Map<String, dynamic> m) => AppUser(
        uid: id,
        phone: _s(m['phone']) ?? '',
        displayName: _s(m['displayName']),
        email: _s(m['email']),
        photoUrl: _s(m['photoUrl']),
        role: UserRole.fromWire(_s(m['role'])),
        language: _s(m['language']) ?? 'en',
        suspended: m['suspended'] == true,
        fcmTokens: (m['fcmTokens'] as List?)?.whereType<String>().toList() ?? const [],
      );

  String get firstName {
    final n = displayName?.trim() ?? '';
    return n.isEmpty ? '' : n.split(' ').first;
  }
}

class DriverProfile {
  const DriverProfile({
    required this.uid,
    required this.fullName,
    required this.phone,
    required this.verificationStatus,
    this.photoUrl,
    this.licenseNumber,
    this.licenseExpiry,
    this.experience,
    this.licensePhotoUrl,
    this.serviceAreaId,
    this.serviceAreaName,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.rejectionReason,
    this.isOnline = false,
    this.rating,
    this.ratingCount = 0,
    this.completedTrips = 0,
    this.totalCashCollected = 0,
  });

  final String uid;
  final String fullName;
  final String phone;
  final VerificationStatus verificationStatus;
  final String? photoUrl;
  final String? licenseNumber;
  final DateTime? licenseExpiry;
  final DrivingExperience? experience;
  final String? licensePhotoUrl;
  final String? serviceAreaId;
  final String? serviceAreaName;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? rejectionReason;
  final bool isOnline;
  final double? rating;
  final int ratingCount;
  final int completedTrips;
  final double totalCashCollected;

  factory DriverProfile.fromMap(String id, Map<String, dynamic> m) => DriverProfile(
        uid: id,
        fullName: _s(m['fullName']) ?? '',
        phone: _s(m['phone']) ?? '',
        verificationStatus: VerificationStatus.fromWire(_s(m['verificationStatus'])),
        photoUrl: _s(m['photoUrl']),
        licenseNumber: _s(m['licenseNumber']),
        licenseExpiry: _ts(m['licenseExpiry']),
        experience: DrivingExperience.fromWire(_s(m['experience'])),
        licensePhotoUrl: _s(m['licensePhotoUrl']),
        serviceAreaId: _s(m['serviceAreaId']),
        serviceAreaName: _s(m['serviceAreaName']),
        emergencyContactName: _s(m['emergencyContactName']),
        emergencyContactPhone: _s(m['emergencyContactPhone']),
        rejectionReason: _s(m['rejectionReason']),
        isOnline: m['isOnline'] == true,
        rating: _d(m['rating']),
        ratingCount: (m['ratingCount'] as num?)?.toInt() ?? 0,
        completedTrips: (m['completedTrips'] as num?)?.toInt() ?? 0,
        totalCashCollected: _d(m['totalCashCollected']) ?? 0,
      );
}

class Ambulance {
  const Ambulance({
    required this.driverId,
    required this.registrationNumber,
    required this.type,
    this.model,
    this.vehiclePhotoUrl,
    this.bluebookUrl,
    this.insuranceUrl,
    this.permitUrl,
    this.bluebookValidUntil,
    this.kind = VehicleKind.ambulance,
  });

  final String driverId;
  final String registrationNumber;
  final VehicleKind kind;
  final AmbulanceType type;
  final String? model;
  final String? vehiclePhotoUrl;
  final String? bluebookUrl;
  final String? insuranceUrl;
  final String? permitUrl;
  final DateTime? bluebookValidUntil;

  factory Ambulance.fromMap(String id, Map<String, dynamic> m) => Ambulance(
        driverId: id,
        registrationNumber: _s(m['registrationNumber']) ?? '',
        type: AmbulanceType.fromWire(_s(m['type'])),
        model: _s(m['model']),
        vehiclePhotoUrl: _s(m['vehiclePhotoUrl']),
        bluebookUrl: _s(m['bluebookUrl']),
        insuranceUrl: _s(m['insuranceUrl']),
        permitUrl: _s(m['permitUrl']),
        bluebookValidUntil: _ts(m['bluebookValidUntil']),
        kind: VehicleKind.fromWire(_s(m['kind'])),
      );
}

class AssignedDriver {
  const AssignedDriver({
    required this.id,
    required this.name,
    required this.phone,
    this.photoUrl,
    this.rating,
    this.ambulanceRegistration = '',
    this.ambulanceType,
    this.ambulanceModel,
    this.vehicleKind = VehicleKind.ambulance,
  });

  final String id;
  final VehicleKind vehicleKind;
  final String name;
  final String phone;
  final String? photoUrl;
  final double? rating;
  final String ambulanceRegistration;
  final AmbulanceType? ambulanceType;
  final String? ambulanceModel;

  static AssignedDriver? fromMap(Object? m) {
    if (m is! Map) return null;
    return AssignedDriver(
      id: _s(m['id']) ?? '',
      name: _s(m['name']) ?? '',
      phone: _s(m['phone']) ?? '',
      photoUrl: _s(m['photoUrl']),
      rating: _d(m['rating']),
      ambulanceRegistration: _s(m['ambulanceRegistration']) ?? '',
      ambulanceType: m['ambulanceType'] == null ? null : AmbulanceType.fromWire(_s(m['ambulanceType'])),
      ambulanceModel: _s(m['ambulanceModel']),
      vehicleKind: VehicleKind.fromWire(_s(m['vehicleKind'])),
    );
  }
}

class FareEstimate {
  const FareEstimate({
    required this.amount,
    required this.low,
    required this.high,
    required this.distanceKm,
    this.approximate = true,
  });
  final double amount;
  final double low;
  final double high;
  final double distanceKm;
  final bool approximate;

  static FareEstimate? fromMap(Object? m) {
    if (m is! Map) return null;
    return FareEstimate(
      amount: _d(m['amount']) ?? 0,
      low: _d(m['low']) ?? 0,
      high: _d(m['high']) ?? 0,
      distanceKm: _d(m['distanceKm']) ?? 0,
      approximate: m['approximate'] != false,
    );
  }
}

class DriverEta {
  const DriverEta({required this.minutes, required this.distanceKm, required this.approximate});
  final int minutes;
  final double distanceKm;
  final bool approximate;

  static DriverEta? fromMap(Object? m) {
    if (m is! Map) return null;
    return DriverEta(
      minutes: (m['minutes'] as num?)?.toInt() ?? 0,
      distanceKm: _d(m['distanceKm']) ?? 0,
      approximate: m['approximate'] != false,
    );
  }
}

class StatusEvent {
  const StatusEvent(this.status, this.at);
  final BookingStatus status;
  final DateTime? at;
}

class Booking {
  const Booking({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.patientPhone,
    required this.condition,
    required this.ambulanceType,
    required this.pickup,
    required this.status,
    this.caseType = CaseType.medical,
    this.requesterRelation = RequesterRelation.self,
    this.injuredCount = 1,
    this.requesterName,
    this.requesterPhone,
    this.destination,
    this.notes = '',
    this.driverId,
    this.driver,
    this.offeredDriverIds = const [],
    this.dispatchRound = 0,
    this.searchRadiusKm,
    this.offerExpiresAt,
    this.fareEstimate,
    this.tripDistanceKm,
    this.paymentStatus = 'unpaid',
    this.paymentAmount,
    this.driverEta,
    this.cancelReason,
    this.cancelledBy,
    this.rated = false,
    this.createdAt,
    this.updatedAt,
    this.history = const [],
    this.service = AppService.ambulance,
    this.rideVehicle,
    this.seats = 1,
    this.packageSize = PackageSize.small,
    this.itemDescription = '',
    this.receiverName,
    this.receiverPhone,
    this.payer = DeliveryPayer.sender,
    this.itemValue,
    this.senderName,
    this.senderPhone,
  });

  final String id;
  final AppService service;
  final RideVehicle? rideVehicle;
  final int seats;
  final PackageSize packageSize;
  final String itemDescription;
  final String? receiverName;
  final String? receiverPhone;
  final DeliveryPayer payer;
  final double? itemValue;
  final String? senderName;
  final String? senderPhone;
  final String patientId;
  final String patientName;
  final String patientPhone;
  final PatientCondition condition;
  final CaseType caseType;
  final RequesterRelation requesterRelation;
  final int injuredCount;
  final String? requesterName;
  final String? requesterPhone;
  final AmbulanceType ambulanceType;
  final Place pickup;
  final Place? destination;
  final BookingStatus status;
  final String notes;
  final String? driverId;
  final AssignedDriver? driver;
  final List<String> offeredDriverIds;
  final int dispatchRound;
  final double? searchRadiusKm;
  final DateTime? offerExpiresAt;
  final FareEstimate? fareEstimate;
  final double? tripDistanceKm;
  final String paymentStatus;
  final double? paymentAmount;
  final DriverEta? driverEta;
  final String? cancelReason;
  final String? cancelledBy;
  final bool rated;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<StatusEvent> history;

  /// Uses the bike / car fleet (a ride or a parcel delivery), not an ambulance.
  bool get isRide => service != AppService.ambulance;
  bool get isDelivery => service == AppService.delivery;
  bool get isCritical => !isRide && condition == PatientCondition.critical;
  bool get isAccident => caseType == CaseType.accident;
  bool get requestedForOther => requesterRelation != RequesterRelation.self;
  bool get noDriverAvailable => status == BookingStatus.cancelled && cancelReason == 'no_driver_available';

  DateTime? timeOf(BookingStatus s) {
    for (final e in history.reversed) {
      if (e.status == s) return e.at;
    }
    return null;
  }

  factory Booking.fromMap(String id, Map<String, dynamic> m) {
    final payment = m['payment'] is Map ? m['payment'] as Map : const {};
    return Booking(
      id: id,
      service: AppService.fromWire(_s(m['service'])),
      rideVehicle: RideVehicle.fromWire(_s(m['rideVehicle'])),
      seats: (m['seats'] as num?)?.toInt() ?? 1,
      packageSize: PackageSize.fromWire(_s(m['packageSize'])),
      itemDescription: _s(m['itemDescription']) ?? '',
      receiverName: _s(m['receiverName']),
      receiverPhone: _s(m['receiverPhone']),
      payer: DeliveryPayer.fromWire(_s(m['payer'])),
      itemValue: _d(m['itemValue']),
      senderName: _s(m['senderName']),
      senderPhone: _s(m['senderPhone']),
      patientId: _s(m['patientId']) ?? '',
      patientName: _s(m['patientName']) ?? '',
      patientPhone: _s(m['patientPhone']) ?? '',
      condition: PatientCondition.fromWire(_s(m['condition'])),
      caseType: CaseType.fromWire(_s(m['caseType'])),
      requesterRelation: RequesterRelation.fromWire(_s(m['requesterRelation'])),
      injuredCount: (m['injuredCount'] as num?)?.toInt() ?? 1,
      requesterName: _s(m['requesterName']),
      requesterPhone: _s(m['requesterPhone']),
      ambulanceType: AmbulanceType.fromWire(_s(m['ambulanceType'])),
      pickup: Place.fromMap(m['pickup']) ?? const Place(lat: 0, lng: 0),
      destination: Place.fromMap(m['destination']),
      status: BookingStatus.fromWire(_s(m['status'])),
      notes: _s(m['notes']) ?? '',
      driverId: _s(m['driverId']),
      driver: AssignedDriver.fromMap(m['driver']),
      offeredDriverIds: (m['offeredDriverIds'] as List?)?.whereType<String>().toList() ?? const [],
      dispatchRound: (m['dispatchRound'] as num?)?.toInt() ?? 0,
      searchRadiusKm: _d(m['searchRadiusKm']),
      offerExpiresAt: _ts(m['offerExpiresAt']),
      fareEstimate: FareEstimate.fromMap(m['fareEstimate']),
      tripDistanceKm: _d(m['tripDistanceKm']),
      paymentStatus: _s(payment['status']) ?? 'unpaid',
      paymentAmount: _d(payment['amount']),
      driverEta: DriverEta.fromMap(m['driverEta']),
      cancelReason: _s(m['cancelReason']),
      cancelledBy: _s(m['cancelledBy']),
      rated: m['rated'] == true,
      createdAt: _ts(m['createdAt']),
      updatedAt: _ts(m['updatedAt']),
      history: ((m['statusHistory'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => StatusEvent(BookingStatus.fromWire(_s(e['status'])), _ts(e['at'])))
          .toList(),
    );
  }
}

class LiveLocation {
  const LiveLocation({required this.lat, required this.lng, this.heading, this.updatedAt});
  final double lat;
  final double lng;
  final double? heading;
  final DateTime? updatedAt;

  static LiveLocation? fromMap(Map<String, dynamic>? m) {
    if (m == null) return null;
    final lat = _d(m['lat']);
    final lng = _d(m['lng']);
    if (lat == null || lng == null) return null;
    return LiveLocation(lat: lat, lng: lng, heading: _d(m['heading']), updatedAt: _ts(m['updatedAt']));
  }
}

class DriverPresence {
  const DriverPresence({required this.online, required this.available, this.bookingId, this.location});
  final bool online;
  final bool available;
  final String? bookingId;
  final LiveLocation? location;

  static const offline = DriverPresence(online: false, available: false);

  factory DriverPresence.fromMap(Map<String, dynamic>? m) {
    if (m == null) return offline;
    return DriverPresence(
      online: m['online'] == true,
      available: m['available'] == true,
      bookingId: _s(m['bookingId']),
      location: LiveLocation.fromMap(m),
    );
  }
}

class NearbyAmbulance {
  const NearbyAmbulance({
    required this.ref,
    required this.type,
    required this.lat,
    required this.lng,
    required this.distanceKm,
    required this.etaMinutes,
  });
  final String ref;
  final AmbulanceType type;
  final double lat;
  final double lng;
  final double distanceKm;
  final int etaMinutes;

  factory NearbyAmbulance.fromMap(Map m) => NearbyAmbulance(
        ref: _s(m['ref']) ?? '',
        type: AmbulanceType.fromWire(_s(m['type'])),
        lat: _d(m['lat']) ?? 0,
        lng: _d(m['lng']) ?? 0,
        distanceKm: _d(m['distanceKm']) ?? 0,
        etaMinutes: (m['etaMinutes'] as num?)?.toInt() ?? 0,
      );
}

class EmergencyContact {
  const EmergencyContact({required this.id, required this.name, required this.phone, this.relation});
  final String id;
  final String name;
  final String phone;
  final String? relation;

  factory EmergencyContact.fromMap(String id, Map<String, dynamic> m) => EmergencyContact(
        id: id,
        name: _s(m['name']) ?? '',
        phone: _s(m['phone']) ?? '',
        relation: _s(m['relation']),
      );
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.bookingId,
    this.read = false,
    this.createdAt,
  });
  final String id;
  final String title;
  final String body;
  final String type;
  final String? bookingId;
  final bool read;
  final DateTime? createdAt;

  factory AppNotification.fromMap(String id, Map<String, dynamic> m) => AppNotification(
        id: id,
        title: _s(m['title']) ?? '',
        body: _s(m['body']) ?? '',
        type: _s(m['type']) ?? '',
        bookingId: _s(m['bookingId']),
        read: m['read'] == true,
        createdAt: _ts(m['createdAt']),
      );
}

class ServiceArea {
  const ServiceArea({required this.id, required this.name, required this.active});
  final String id;
  final String name;
  final bool active;

  factory ServiceArea.fromMap(String id, Map<String, dynamic> m) =>
      ServiceArea(id: id, name: _s(m['name']) ?? id, active: m['active'] == true);
}

class PatientProfile {
  const PatientProfile({this.activeBookingId, this.bloodGroup, this.medicalNotes});
  final String? activeBookingId;
  final String? bloodGroup;
  final String? medicalNotes;

  factory PatientProfile.fromMap(Map<String, dynamic>? m) => PatientProfile(
        activeBookingId: _s(m?['activeBookingId']),
        bloodGroup: _s(m?['bloodGroup']),
        medicalNotes: _s(m?['medicalNotes']),
      );
}
