import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

/// Real SMS one-time-code login with Firebase Phone Auth.
/// Needs the Firebase project connected (and, for SMS to real numbers, the
/// Blaze plan). If Firebase is not set up yet, [send] returns an error key and
/// the app lets her continue with the number marked "not verified".
class PhoneAuth {
  String? _verificationId;
  int? _resendToken;

  static String e164(String local) => '+977$local';

  /// Returns null when a code was sent (or the phone verified itself), else an error key.
  Future<String?> send(String localNumber, {void Function()? onAutoVerified}) async {
    final done = Completer<String?>();
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: e164(localNumber),
        forceResendingToken: _resendToken,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (cred) async {
          // Android can read the SMS by itself.
          try {
            await _signIn(cred);
            onAutoVerified?.call();
          } catch (_) {}
          if (!done.isCompleted) done.complete(null);
        },
        verificationFailed: (e) {
          if (!done.isCompleted) {
            done.complete(e.code == 'too-many-requests' ? 'e_too_many' : 'e_sms_failed');
          }
        },
        codeSent: (id, token) {
          _verificationId = id;
          _resendToken = token;
          if (!done.isCompleted) done.complete(null);
        },
        codeAutoRetrievalTimeout: (id) => _verificationId = id,
      );
    } catch (_) {
      if (!done.isCompleted) done.complete('e_no_server');
    }
    return done.future.timeout(const Duration(seconds: 70), onTimeout: () => 'e_sms_failed');
  }

  /// Returns null when the code is right, else an error key.
  Future<String?> confirm(String code) async {
    final id = _verificationId;
    if (id == null) return 'e_phone_code';
    try {
      await _signIn(PhoneAuthProvider.credential(verificationId: id, smsCode: code.trim()));
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code == 'invalid-verification-code' ? 'e_code' : 'e_sms_failed';
    } catch (_) {
      return 'e_sms_failed';
    }
  }

  Future<void> _signIn(PhoneAuthCredential cred) async {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser;
    if (user != null && user.isAnonymous) {
      try {
        await user.linkWithCredential(cred); // keeps her alerts on the same account
        return;
      } on FirebaseAuthException catch (e) {
        if (e.code != 'credential-already-in-use' && e.code != 'provider-already-linked') rethrow;
      }
    }
    await auth.signInWithCredential(cred);
  }
}
