import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/enums.dart';
import '../../core/utils/failure.dart';
import '../../core/utils/geo.dart';
import '../models/models.dart';
import '../services/firebase_providers.dart';
import '../services/functions_service.dart';

/// Document kinds stored under driver_documents/{uid}/{docType}/ (see storage.rules).
enum DriverDocType { license, vehicle, bluebook, insurance, permit }

class DriverRepository {
  DriverRepository(this._db, this._fn, this._storage);
  final FirebaseFirestore _db;
  final FunctionsService _fn;
  final FirebaseStorage _storage;

  DocumentReference<Map<String, dynamic>> _driver(String uid) => _db.collection('drivers').doc(uid);
  DocumentReference<Map<String, dynamic>> _ambulance(String uid) => _db.collection('ambulances').doc(uid);
  DocumentReference<Map<String, dynamic>> _location(String uid) => _db.collection('driver_locations').doc(uid);

  Stream<DriverProfile?> watchDriver(String uid) =>
      _driver(uid).snapshots().map((s) => s.exists ? DriverProfile.fromMap(s.id, s.data()!) : null);

  Stream<Ambulance?> watchAmbulance(String uid) =>
      _ambulance(uid).snapshots().map((s) => s.exists ? Ambulance.fromMap(s.id, s.data()!) : null);

  Stream<DriverPresence> watchPresence(String uid) =>
      _location(uid).snapshots().map((s) => DriverPresence.fromMap(s.data()));

  /// Readable by the patient only while this driver is assigned to their booking.
  Stream<LiveLocation?> watchDriverLocation(String driverId) =>
      _location(driverId).snapshots().map((s) => LiveLocation.fromMap(s.data()));

  Stream<List<ServiceArea>> watchServiceAreas() => _db
      .collection('service_areas')
      .where('active', isEqualTo: true)
      .snapshots()
      .map((q) => q.docs.map((d) => ServiceArea.fromMap(d.id, d.data())).toList()
        ..sort((a, b) => a.name.compareTo(b.name)));

  Future<void> saveDriverProfile(String uid, Map<String, Object?> fields) async {
    try {
      await _driver(uid).update({...fields, 'updatedAt': FieldValue.serverTimestamp()});
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  Future<void> saveAmbulance(
    String uid, {
    VehicleKind kind = VehicleKind.ambulance,
    required String registrationNumber,
    required AmbulanceType type,
    String? model,
    String? vehiclePhotoUrl,
    String? bluebookUrl,
    String? insuranceUrl,
    String? permitUrl,
    DateTime? bluebookValidUntil,
  }) async {
    try {
      await _ambulance(uid).set({
        'driverId': uid,
        'kind': kind.wire,
        'registrationNumber': registrationNumber.trim().toUpperCase(),
        // Ride vehicles have no ambulance type.
        'type': kind == VehicleKind.ambulance ? type.wire : null,
        'model': (model?.trim().isEmpty ?? true) ? null : model!.trim(),
        'vehiclePhotoUrl': vehiclePhotoUrl,
        'bluebookUrl': bluebookUrl,
        'insuranceUrl': insuranceUrl,
        'permitUrl': permitUrl,
        if (bluebookValidUntil != null) 'bluebookValidUntil': Timestamp.fromDate(bluebookValidUntil),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  Future<String> uploadDocument(String uid, DriverDocType type, File file) async {
    final ext = file.path.split('.').last.toLowerCase();
    final contentType = switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'heic' => 'image/heic',
      'pdf' => 'application/pdf',
      _ => 'image/jpeg',
    };
    final ref = _storage.ref('driver_documents/$uid/${type.name}/${DateTime.now().millisecondsSinceEpoch}.$ext');
    try {
      await ref.putFile(file, SettableMetadata(contentType: contentType));
      return await ref.getDownloadURL();
    } catch (e) {
      throw AppFailure.from(e, fallback: 'Upload failed. Check your connection and try again.');
    }
  }

  Future<String> uploadProfilePhoto(String uid, File file) async {
    final ref = _storage.ref('profile_photos/$uid/${DateTime.now().millisecondsSinceEpoch}.jpg');
    try {
      await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
      return await ref.getDownloadURL();
    } catch (e) {
      throw AppFailure.from(e, fallback: 'Upload failed. Check your connection and try again.');
    }
  }

  Future<void> submitVerification() => _fn.call('submitDriverVerification');

  Future<void> setAvailability({required bool online, double? lat, double? lng, double? accuracy}) =>
      _fn.call('setDriverAvailability', {
        'online': online,
        'lat': ?lat,
        'lng': ?lng,
        'accuracy': ?accuracy,
      });

  /// High-frequency position update written directly (allowed by rules only while online).
  Future<void> updateLocation(String uid, {
    required double lat,
    required double lng,
    double? heading,
    double? speed,
    double? accuracy,
  }) =>
      _location(uid).update({
        'lat': lat,
        'lng': lng,
        'geohash': Geohash.encode(lat, lng),
        'heading': heading,
        'speed': speed,
        'accuracy': accuracy,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Future<void> acceptBooking(String bookingId) => _fn.call('acceptBooking', {'bookingId': bookingId});
  Future<void> rejectBooking(String bookingId) => _fn.call('rejectBooking', {'bookingId': bookingId});
  Future<void> updateTripStatus(String bookingId, BookingStatus status) =>
      _fn.call('updateTripStatus', {'bookingId': bookingId, 'status': status.wire});
  Future<void> withdraw(String bookingId, String reason) =>
      _fn.call('withdrawFromBooking', {'bookingId': bookingId, 'reason': reason});
  Future<void> confirmCashPayment(String bookingId, double amount) =>
      _fn.call('confirmCashPayment', {'bookingId': bookingId, 'amount': amount});
}

final driverRepositoryProvider = Provider<DriverRepository>(
  (ref) => DriverRepository(
    ref.watch(firestoreProvider),
    ref.watch(functionsServiceProvider),
    ref.watch(storageProvider),
  ),
);
