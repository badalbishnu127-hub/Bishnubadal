import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/enums.dart';
import '../models/models.dart';
import '../services/firebase_providers.dart';
import '../services/functions_service.dart';

class FareQuote {
  const FareQuote({required this.fare, required this.distanceKm, required this.durationMinutes, this.polyline});
  final FareEstimate fare;
  final double distanceKm;
  final int durationMinutes;
  final String? polyline;
}

/// One ride option (bike or car) with its fare and how close the nearest one is.
class RideQuote {
  const RideQuote({required this.vehicle, required this.fare, this.nearbyCount = 0, this.etaMinutes});
  final RideVehicle vehicle;
  final FareEstimate fare;
  final int nearbyCount;
  final int? etaMinutes;
}

class RideQuotes {
  const RideQuotes({required this.options, required this.distanceKm, required this.durationMinutes});
  final List<RideQuote> options;
  final double distanceKm;
  final int durationMinutes;
}

class BookingRepository {
  BookingRepository(this._db, this._fn);
  final FirebaseFirestore _db;
  final FunctionsService _fn;

  CollectionReference<Map<String, dynamic>> get _bookings => _db.collection('bookings');

  Stream<Booking?> watchBooking(String id) =>
      _bookings.doc(id).snapshots().map((s) => s.exists ? Booking.fromMap(s.id, s.data()!) : null);

  Stream<List<Booking>> patientHistory(String uid) => _bookings
      .where('patientId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((q) => q.docs.map((d) => Booking.fromMap(d.id, d.data())).toList());

  Stream<List<Booking>> driverHistory(String uid) => _bookings
      .where('driverId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((q) => q.docs.map((d) => Booking.fromMap(d.id, d.data())).toList());

  /// Open offers for a driver, most urgent first.
  Stream<List<Booking>> driverOffers(String uid) => _bookings
      .where('offeredDriverIds', arrayContains: uid)
      .where('status', whereIn: [BookingStatus.searching.wire, BookingStatus.driverAssigned.wire])
      .snapshots()
      .map((q) {
        final list = q.docs.map((d) => Booking.fromMap(d.id, d.data())).toList();
        list.sort((a, b) {
          if (a.isRide != b.isRide) return a.isRide ? 1 : -1;
          final p = a.condition.priority.compareTo(b.condition.priority);
          if (p != 0) return p;
          return (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0));
        });
        return list;
      });

  // ---- patient live location during an active booking ----
  DocumentReference<Map<String, dynamic>> _tracking(String bookingId) =>
      _bookings.doc(bookingId).collection('tracking').doc('patient');

  Future<void> publishPatientLocation(String bookingId, double lat, double lng, double accuracy) =>
      _tracking(bookingId).set({
        'lat': lat,
        'lng': lng,
        'accuracy': accuracy,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Stream<LiveLocation?> watchPatientLocation(String bookingId) =>
      _tracking(bookingId).snapshots().map((s) => LiveLocation.fromMap(s.data()));

  // ---- callables ----
  Future<List<NearbyAmbulance>> nearbyAmbulances(double lat, double lng, {AmbulanceType type = AmbulanceType.any}) async {
    final res = await _fn.call(
      'getNearbyAmbulances',
      {'lat': lat, 'lng': lng, 'radiusKm': 10, 'ambulanceType': type.wire},
      true,
    );
    return ((res['ambulances'] as List?) ?? const []).whereType<Map>().map(NearbyAmbulance.fromMap).toList();
  }

  Future<FareQuote> fareEstimate(Place pickup, Place destination, AmbulanceType type) async {
    final res = await _fn.call(
      'getFareEstimate',
      {'pickup': pickup.toMap(), 'destination': destination.toMap(), 'ambulanceType': type.wire},
      true,
    );
    final route = (res['route'] as Map?) ?? const {};
    return FareQuote(
      fare: FareEstimate.fromMap(res['fare'])!,
      distanceKm: (route['distanceKm'] as num?)?.toDouble() ?? 0,
      durationMinutes: (route['durationMinutes'] as num?)?.toInt() ?? 0,
      polyline: route['encodedPolyline'] as String?,
    );
  }

  Future<String?> routePolyline(double fromLat, double fromLng, double toLat, double toLng) async {
    final res = await _fn.call(
      'getRoute',
      {
        'origin': {'lat': fromLat, 'lng': fromLng},
        'destination': {'lat': toLat, 'lng': toLng},
      },
      true,
    );
    return res['encodedPolyline'] as String?;
  }

  /// A random id so a retried request (network drop) does not create a second booking.
  static String newClientRequestId() {
    final r = Random.secure();
    return List.generate(20, (_) => 'abcdefghijklmnopqrstuvwxyz0123456789'[r.nextInt(36)]).join();
  }

  Future<String> createBooking({
    required PatientCondition condition,
    CaseType caseType = CaseType.medical,
    RequesterRelation requesterRelation = RequesterRelation.self,
    int injuredCount = 1,
    required Place pickup,
    Place? destination,
    required AmbulanceType ambulanceType,
    String? notes,
    String? patientName,
    String? contactPhone,
    required String clientRequestId,
  }) async {
    final res = await _fn.call('createBooking', {
      'condition': condition.wire,
      'caseType': caseType.wire,
      'requesterRelation': requesterRelation.wire,
      if (caseType == CaseType.accident) 'injuredCount': injuredCount,
      'pickup': pickup.toMap(),
      'destination': ?destination?.toMap(),
      'ambulanceType': ambulanceType.wire,
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      if (patientName != null && patientName.trim().isNotEmpty) 'patientName': patientName.trim(),
      'contactPhone': ?contactPhone,
      'clientRequestId': clientRequestId,
    });
    return res['bookingId'] as String;
  }

  // ---- ride sharing ----

  /// Fares for bike and car plus how many of each are nearby.
  Future<RideQuotes> rideQuotes(Place pickup, Place destination) async {
    final results = await Future.wait([
      _fn.call('getRideEstimate', {'pickup': pickup.toMap(), 'destination': destination.toMap()}, true),
      _fn.call('getNearbyRides', {'lat': pickup.lat, 'lng': pickup.lng}, true),
    ]);
    final est = results[0];
    final near = (results[1]['vehicles'] as Map?) ?? const {};
    final fares = (est['fares'] as Map?) ?? const {};
    final route = (est['route'] as Map?) ?? const {};
    return RideQuotes(
      distanceKm: (route['distanceKm'] as num?)?.toDouble() ?? 0,
      durationMinutes: (route['durationMinutes'] as num?)?.toInt() ?? 0,
      options: [
        for (final v in RideVehicle.values)
          if (FareEstimate.fromMap(fares[v.wire]) != null)
            RideQuote(
              vehicle: v,
              fare: FareEstimate.fromMap(fares[v.wire])!,
              nearbyCount: ((near[v.wire] as Map?)?['count'] as num?)?.toInt() ?? 0,
              etaMinutes: ((near[v.wire] as Map?)?['etaMinutes'] as num?)?.toInt(),
            ),
      ],
    );
  }

  /// Delivery fares for bike and car (bike only for small/medium parcels) plus nearby counts.
  Future<RideQuotes> deliveryQuotes(Place pickup, Place destination, PackageSize size) async {
    final results = await Future.wait([
      _fn.call(
        'getDeliveryEstimate',
        {'pickup': pickup.toMap(), 'destination': destination.toMap(), 'packageSize': size.wire},
        true,
      ),
      _fn.call('getNearbyRides', {'lat': pickup.lat, 'lng': pickup.lng}, true),
    ]);
    final est = results[0];
    final near = (results[1]['vehicles'] as Map?) ?? const {};
    final fares = (est['fares'] as Map?) ?? const {};
    final route = (est['route'] as Map?) ?? const {};
    return RideQuotes(
      distanceKm: (route['distanceKm'] as num?)?.toDouble() ?? 0,
      durationMinutes: (route['durationMinutes'] as num?)?.toInt() ?? 0,
      options: [
        for (final v in RideVehicle.values)
          if (FareEstimate.fromMap(fares[v.wire]) != null)
            RideQuote(
              vehicle: v,
              fare: FareEstimate.fromMap(fares[v.wire])!,
              nearbyCount: ((near[v.wire] as Map?)?['count'] as num?)?.toInt() ?? 0,
              etaMinutes: ((near[v.wire] as Map?)?['etaMinutes'] as num?)?.toInt(),
            ),
      ],
    );
  }

  Future<String> createDelivery({
    required RideVehicle vehicle,
    required PackageSize size,
    required Place pickup,
    required Place destination,
    required String itemDescription,
    required String receiverName,
    required String receiverPhone,
    required DeliveryPayer payer,
    String? senderName,
    String? senderPhone,
    double? itemValue,
    String? notes,
    required String clientRequestId,
  }) async {
    final res = await _fn.call('createDelivery', {
      if (senderName != null && senderName.trim().isNotEmpty) 'senderName': senderName.trim(),
      'senderPhone': ?senderPhone,
      'itemValue': ?itemValue,
      'vehicle': vehicle.wire,
      'packageSize': size.wire,
      'pickup': pickup.toMap(),
      'destination': destination.toMap(),
      'itemDescription': itemDescription.trim(),
      'receiverName': receiverName.trim(),
      'receiverPhone': receiverPhone,
      'payer': payer.wire,
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      'clientRequestId': clientRequestId,
    });
    return res['bookingId'] as String;
  }

  Future<String> createRide({
    required RideVehicle vehicle,
    required Place pickup,
    required Place destination,
    int seats = 1,
    String? passengerName,
    String? passengerPhone,
    String? notes,
    required String clientRequestId,
  }) async {
    final res = await _fn.call('createRide', {
      if (passengerPhone != null) ...{'passengerName': passengerName?.trim(), 'passengerPhone': passengerPhone},
      'vehicle': vehicle.wire,
      'pickup': pickup.toMap(),
      'destination': destination.toMap(),
      'seats': seats,
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      'clientRequestId': clientRequestId,
    });
    return res['bookingId'] as String;
  }

  Future<void> cancelBooking(String bookingId, CancelReason reason) =>
      _fn.call('cancelBooking', {'bookingId': bookingId, 'reason': reason.wire});

  Future<void> rateTrip(String bookingId, int rating, String comment) =>
      _fn.call('rateTrip', {'bookingId': bookingId, 'rating': rating, if (comment.isNotEmpty) 'comment': comment});
}

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => BookingRepository(ref.watch(firestoreProvider), ref.watch(functionsServiceProvider)),
);
