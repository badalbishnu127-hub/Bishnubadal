import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/config/app_config.dart';
import '../../core/utils/failure.dart';
import '../services/firebase_providers.dart';

/// Result of starting phone verification.
sealed class PhoneVerificationResult {}

/// SMS sent; the user must enter the code.
class CodeSent extends PhoneVerificationResult {
  CodeSent(this.verificationId, this.resendToken);
  final String verificationId;
  final int? resendToken;
}

/// Android auto-retrieved the SMS and the user is already signed in / linked.
class AutoVerified extends PhoneVerificationResult {}

class AuthRepository {
  AuthRepository(this._auth);
  final FirebaseAuth _auth;
  bool _googleInitialized = false;

  /// Emits on sign-in/out and when the ID token changes (e.g. phone linked).
  Stream<User?> userChanges() => _auth.userChanges();

  User? get currentUser => _auth.currentUser;

  static bool hasVerifiedPhone(User? u) => (u?.phoneNumber ?? '').isNotEmpty;

  /// Sends an OTP. When [link] is true (user signed in with Google but has no
  /// phone yet) the verified number is linked to the current account.
  Future<PhoneVerificationResult> startPhoneVerification(
    String e164, {
    bool link = false,
    int? resendToken,
  }) {
    final completer = Completer<PhoneVerificationResult>();
    _auth
        .verifyPhoneNumber(
          phoneNumber: e164,
          forceResendingToken: resendToken,
          timeout: const Duration(seconds: 60),
          verificationCompleted: (credential) async {
            // Android instant verification / auto-retrieval.
            try {
              await _applyCredential(credential, link: link);
              if (!completer.isCompleted) completer.complete(AutoVerified());
            } catch (e) {
              if (!completer.isCompleted) completer.completeError(mapAuthError(e));
            }
          },
          verificationFailed: (e) {
            if (!completer.isCompleted) completer.completeError(mapAuthError(e));
          },
          codeSent: (verificationId, token) {
            if (!completer.isCompleted) completer.complete(CodeSent(verificationId, token));
          },
          codeAutoRetrievalTimeout: (_) {},
        )
        .catchError((Object e) {
      if (!completer.isCompleted) completer.completeError(mapAuthError(e));
    });
    return completer.future;
  }

  Future<void> confirmOtp(String verificationId, String code, {bool link = false}) async {
    try {
      final credential = PhoneAuthProvider.credential(verificationId: verificationId, smsCode: code.trim());
      await _applyCredential(credential, link: link);
    } catch (e) {
      throw mapAuthError(e);
    }
  }

  Future<void> _applyCredential(PhoneAuthCredential credential, {required bool link}) async {
    final user = _auth.currentUser;
    if (link && user != null) {
      await user.linkWithCredential(credential);
    } else {
      await _auth.signInWithCredential(credential);
    }
    // Refresh so the ID token carries `phone_number` (required by security rules).
    await _auth.currentUser?.getIdToken(true);
    await _auth.currentUser?.reload();
  }

  Future<void> _ensureGoogle() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: AppConfig.googleServerClientId.isEmpty ? null : AppConfig.googleServerClientId,
    );
    _googleInitialized = true;
  }

  /// Google sign-in. The account still has to verify a phone number before the
  /// app lets it continue (enforced by the router and by security rules).
  Future<void> signInWithGoogle() async {
    try {
      await _ensureGoogle();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw const AppFailure('Google did not return a sign-in token.');
      await _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) throw const AppFailure('Sign-in cancelled.', code: 'cancelled');
      throw AppFailure(e.description ?? 'Google sign-in failed.', code: e.code.name);
    } catch (e) {
      throw mapAuthError(e);
    }
  }

  Future<void> signOut() async {
    if (_googleInitialized) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (e) {
        debugPrint('Google sign-out failed: $e');
      }
    }
    await _auth.signOut();
  }

  static AppFailure mapAuthError(Object e) {
    if (e is AppFailure) return e;
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-verification-code':
        case 'session-expired':
        case 'invalid-verification-id':
          return AppFailure('The code is incorrect or has expired.', code: e.code);
        case 'too-many-requests':
        case 'quota-exceeded':
          return AppFailure('Too many attempts. Please wait and try again.', code: e.code);
        case 'credential-already-in-use':
        case 'provider-already-linked':
        case 'account-exists-with-different-credential':
          return AppFailure('This number is already linked to another account. Sign in with the number instead.',
              code: e.code);
        case 'invalid-phone-number':
          return AppFailure('Enter a valid mobile number', code: e.code);
        case 'user-disabled':
          return AppFailure('This account is suspended. Please contact support.', code: e.code);
        case 'network-request-failed':
          return AppFailure('No internet connection. Please try again.', code: 'network');
      }
      return AppFailure(e.message ?? 'Sign-in failed. Please try again.', code: e.code);
    }
    return AppFailure.from(e, fallback: 'Sign-in failed. Please try again.');
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(ref.watch(firebaseAuthProvider)));

final authUserProvider = StreamProvider<User?>((ref) => ref.watch(authRepositoryProvider).userChanges());
