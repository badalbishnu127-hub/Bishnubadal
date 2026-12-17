import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/enums.dart';
import '../../core/utils/failure.dart';
import '../models/models.dart';
import '../services/firebase_providers.dart';
import '../services/functions_service.dart';

class UserRepository {
  UserRepository(this._db, this._fn);
  final FirebaseFirestore _db;
  final FunctionsService _fn;

  DocumentReference<Map<String, dynamic>> _user(String uid) => _db.collection('users').doc(uid);

  Stream<AppUser?> watchUser(String uid) =>
      _user(uid).snapshots().map((s) => s.exists ? AppUser.fromMap(s.id, s.data()!) : null);

  Stream<PatientProfile> watchPatient(String uid) =>
      _db.collection('patients').doc(uid).snapshots().map((s) => PatientProfile.fromMap(s.data()));

  /// Creates the profile document after the phone number is verified.
  Future<void> ensureUserDoc(User user, {required String language}) async {
    final ref = _user(user.uid);
    final snap = await ref.get();
    if (snap.exists) {
      // Keep the stored phone in sync with the verified number (e.g. after re-linking).
      if (snap.data()?['phone'] != user.phoneNumber) {
        await ref.update({'phone': user.phoneNumber, 'updatedAt': FieldValue.serverTimestamp()});
      }
      return;
    }
    await ref.set({
      'uid': user.uid,
      'phone': user.phoneNumber,
      'displayName': user.displayName,
      'email': user.email,
      'photoUrl': user.photoURL,
      'role': null,
      'language': language,
      'fcmTokens': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Chooses the role once and creates the role-specific profile.
  Future<void> chooseRole(User user, UserRole role, {String? displayName}) async {
    try {
      final batch = _db.batch();
      batch.update(_user(user.uid), {
        'role': role.wire,
        if (displayName != null && displayName.trim().isNotEmpty) 'displayName': displayName.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (role == UserRole.patient) {
        batch.set(_db.collection('patients').doc(user.uid), {
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        batch.set(_db.collection('drivers').doc(user.uid), {
          'uid': user.uid,
          'fullName': (displayName?.trim().isNotEmpty ?? false) ? displayName!.trim() : (user.displayName ?? ''),
          'phone': user.phoneNumber,
          'verificationStatus': VerificationStatus.unsubmitted.wire,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  /// Switches between Patient mode and Driver mode on the same account (server-side).
  Future<void> switchMode(UserRole mode) async {
    await _fn.call('switchMode', {'mode': mode.wire});
  }

  /// Permanently deletes the signed-in account on the server (Play Store requirement).
  Future<void> deleteAccount() async {
    await _fn.call('deleteAccount', <String, dynamic>{});
  }

  Future<void> updateProfile(String uid, {String? displayName, String? email, String? photoUrl}) async {
    await _user(uid).update({
      if (displayName != null) 'displayName': displayName.trim(),
      if (email != null) 'email': email.trim().isEmpty ? null : email.trim(),
      'photoUrl': ?photoUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updatePatientMedical(String uid, {String? bloodGroup}) => _db.collection('patients').doc(uid).set({
        'bloodGroup': bloodGroup,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  Future<void> setLanguage(String uid, String language) =>
      _user(uid).update({'language': language, 'updatedAt': FieldValue.serverTimestamp()});

  Future<void> addFcmToken(String uid, String token) async {
    final snap = await _user(uid).get();
    if (!snap.exists) return;
    final tokens = (snap.data()?['fcmTokens'] as List?)?.whereType<String>().toList() ?? <String>[];
    if (tokens.contains(token)) return;
    tokens.add(token);
    // Keep the most recent devices only (rules cap the list at 10).
    final trimmed = tokens.length > 5 ? tokens.sublist(tokens.length - 5) : tokens;
    await _user(uid).update({'fcmTokens': trimmed, 'updatedAt': FieldValue.serverTimestamp()});
  }

  Future<void> removeFcmToken(String uid, String token) =>
      _user(uid).update({'fcmTokens': FieldValue.arrayRemove([token])});

  // ---- emergency contacts ----
  CollectionReference<Map<String, dynamic>> _contacts(String uid) => _user(uid).collection('emergency_contacts');

  Stream<List<EmergencyContact>> watchContacts(String uid) => _contacts(uid)
      .orderBy('createdAt')
      .snapshots()
      .map((q) => q.docs.map((d) => EmergencyContact.fromMap(d.id, d.data())).toList());

  Future<void> saveContact(String uid, {String? id, required String name, required String phone, String? relation}) {
    final data = {
      'name': name.trim(),
      'phone': phone,
      'relation': (relation?.trim().isEmpty ?? true) ? null : relation!.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (id == null) return _contacts(uid).add({...data, 'createdAt': FieldValue.serverTimestamp()});
    return _contacts(uid).doc(id).update(data);
  }

  Future<void> deleteContact(String uid, String id) => _contacts(uid).doc(id).delete();

  // ---- notifications inbox ----
  Stream<List<AppNotification>> watchNotifications(String uid) => _db
      .collection('notifications')
      .where('userId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((q) => q.docs.map((d) => AppNotification.fromMap(d.id, d.data())).toList());

  Future<void> markNotificationRead(String id) =>
      _db.collection('notifications').doc(id).update({'read': true, 'readAt': FieldValue.serverTimestamp()});

  // ---- support ----
  Future<void> submitComplaint({
    required String uid,
    required UserRole? role,
    required ComplaintCategory category,
    required String message,
    String? bookingId,
  }) async {
    try {
      await _db.collection('complaints').add({
        'userId': uid,
        'userRole': role?.wire ?? 'patient',
        'bookingId': bookingId,
        'category': category.wire,
        'message': message.trim(),
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  Future<String> requestAccountRecovery({
    required String registeredPhone,
    required String contactPhone,
    required String fullName,
    String? email,
    String? details,
  }) async {
    final res = await _fn.call('requestAccountRecovery', {
      'registeredPhone': registeredPhone,
      'contactPhone': contactPhone,
      'fullName': fullName,
      if (email != null && email.isNotEmpty) 'email': email,
      if (details != null && details.isNotEmpty) 'details': details,
    });
    return res['reference'] as String? ?? '';
  }
}

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(firestoreProvider), ref.watch(functionsServiceProvider)),
);
