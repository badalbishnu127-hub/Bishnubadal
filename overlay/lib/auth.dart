import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_config.dart';

/// Google login, number bata account recover, ra Face/Thumb lock.
class AuthService {
  static bool firebaseReady = false;

  static Future<void> init() async {
    final opts = Platform.isAndroid
        ? firebaseAndroid
        : Platform.isIOS
            ? firebaseIos
            : null;
    if (opts == null) return;
    try {
      await Firebase.initializeApp(options: opts);
      await GoogleSignIn.instance.initialize(serverClientId: googleServerClientId);
      firebaseReady = true;
    } catch (_) {
      firebaseReady = false;
    }
  }

  static User? get user => firebaseReady ? FirebaseAuth.instance.currentUser : null;

  static Stream<User?> get changes =>
      firebaseReady ? FirebaseAuth.instance.authStateChanges() : const Stream.empty();

  // ---------------- Google ----------------

  static Future<String?> signInWithGoogle() async {
    try {
      final acc = await GoogleSignIn.instance.authenticate();
      final idToken = acc.authentication.idToken;
      if (idToken == null) return 'Google bata token aayena.';
      await FirebaseAuth.instance
          .signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
      return null;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return 'Login cancel bhayo.';
      return 'Google login bhayena (${e.code.name}).';
    } on FirebaseAuthException catch (e) {
      return e.message ?? e.code;
    } catch (e) {
      return 'Google login bhayena.';
    }
  }

  static Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    await FirebaseAuth.instance.signOut();
  }

  // ---------------- Phone number ----------------

  /// Nepal ko number ma +977 aafai thapne
  static String normalize(String raw) {
    var p = raw.replaceAll(RegExp(r'[\s-]'), '');
    if (p.startsWith('+')) return p;
    if (p.startsWith('977')) return '+$p';
    if (p.startsWith('0')) p = p.substring(1);
    return '+977$p';
  }

  /// OTP pathaune. [onSent] ma verificationId aauchha.
  static Future<void> sendCode(
    String phone, {
    required void Function(String verificationId) onSent,
    required void Function(String error) onError,
    required void Function(PhoneAuthCredential cred) onAuto,
  }) {
    return FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: normalize(phone),
      timeout: const Duration(seconds: 60),
      verificationCompleted: onAuto,
      verificationFailed: (e) => onError(e.message ?? e.code),
      codeSent: (id, _) => onSent(id),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  /// link = true: login bhayeko account ma number jodne (recover ko lagi)
  /// link = false: number le login garne (account recover)
  static Future<String?> useCredential(PhoneAuthCredential cred, {required bool link}) async {
    try {
      final u = FirebaseAuth.instance.currentUser;
      if (link && u != null) {
        await u.linkWithCredential(cred);
        await u.reload();
      } else {
        await FirebaseAuth.instance.signInWithCredential(cred);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'credential-already-in-use') {
        return 'Yo number arko account ma jodiyeko chha.';
      }
      if (e.code == 'invalid-verification-code') return 'Code milena. Pheri hernus.';
      return e.message ?? e.code;
    }
  }

  static Future<String?> useCode(String verificationId, String code, {required bool link}) =>
      useCredential(
        PhoneAuthProvider.credential(verificationId: verificationId, smsCode: code.trim()),
        link: link,
      );

  // ---------------- Face / Thumb lock ----------------

  static final _local = LocalAuthentication();

  static Future<bool> lockEnabled() async =>
      (await SharedPreferences.getInstance()).getBool('bio_lock') ?? false;

  static Future<void> setLock(bool on) async =>
      (await SharedPreferences.getInstance()).setBool('bio_lock', on);

  static Future<bool> canUseBiometric() async {
    try {
      return await _local.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  /// Face ID / thumb (fingerprint) maagne. Nabhaye phone ko PIN le pani milchha.
  static Future<bool> unlock() async {
    try {
      return await _local.authenticate(
        localizedReason: 'NetBlock kholna Face wa Thumb scan garnus',
        options: const AuthenticationOptions(stickyAuth: true),
      );
    } catch (_) {
      return false;
    }
  }
}
