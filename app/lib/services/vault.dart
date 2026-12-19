import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../models/profile.dart';

/// The "security wall": her profile is encrypted on the phone with a key
/// derived from her PIN (PBKDF2-HMAC-SHA256 → AES-256-GCM). Without the PIN,
/// nobody — not GPVC, not an admin, not someone holding the phone — can read it.
class SealedVault {
  final String salt, nonce, cipherText, mac;
  final int iterations;
  const SealedVault(this.salt, this.nonce, this.cipherText, this.mac, this.iterations);

  Map<String, dynamic> toJson() =>
      {'v': 1, 'salt': salt, 'nonce': nonce, 'ct': cipherText, 'mac': mac, 'it': iterations};

  factory SealedVault.fromJson(Map<String, dynamic> j) => SealedVault(j['salt'] as String,
      j['nonce'] as String, j['ct'] as String, j['mac'] as String, (j['it'] as num?)?.toInt() ?? 150000);
}

class WrongPin implements Exception {}

class Vault {
  final int iterations;
  Vault({this.iterations = 150000});

  static final _aes = AesGcm.with256bits();
  static final _rng = Random.secure();

  static List<int> _random(int n) => List<int>.generate(n, (_) => _rng.nextInt(256));

  Future<SecretKey> _key(String pin, List<int> salt, int it) => Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: it,
        bits: 256,
      ).deriveKeyFromPassword(password: pin, nonce: salt);

  Future<SealedVault> seal(String pin, Profile profile) async {
    final salt = _random(16);
    final key = await _key(pin, salt, iterations);
    final box = await _aes.encrypt(utf8.encode(jsonEncode(profile.toJson())), secretKey: key);
    return SealedVault(base64Encode(salt), base64Encode(box.nonce), base64Encode(box.cipherText),
        base64Encode(box.mac.bytes), iterations);
  }

  Future<Profile> open(String pin, SealedVault v) async {
    final key = await _key(pin, base64Decode(v.salt), v.iterations);
    try {
      final clear = await _aes.decrypt(
        SecretBox(base64Decode(v.cipherText), nonce: base64Decode(v.nonce), mac: Mac(base64Decode(v.mac))),
        secretKey: key,
      );
      return Profile.fromJson(jsonDecode(utf8.decode(clear)) as Map<String, dynamic>);
    } on SecretBoxAuthenticationError {
      throw WrongPin();
    }
  }
}

/// Wrong-PIN lockout: 5 free tries, then 30 s, 60 s, 120 s … (max ~32 min).
class Lockout {
  int fails;
  DateTime? until;
  Lockout({this.fails = 0, this.until});

  Duration? remaining(DateTime now) {
    final u = until;
    if (u == null || !now.isBefore(u)) return null;
    return u.difference(now);
  }

  /// Records a wrong PIN. Returns tries left before a lockout (0 = locked now).
  int fail(DateTime now) {
    fails++;
    final left = 5 - fails;
    if (left <= 0) {
      until = now.add(Duration(seconds: 30 * (1 << min(6, fails - 5))));
      return 0;
    }
    return left;
  }

  void reset() {
    fails = 0;
    until = null;
  }

  Map<String, dynamic> toJson() => {'fails': fails, 'until': until?.toIso8601String()};
  factory Lockout.fromJson(Map<String, dynamic>? j) =>
      Lockout(fails: (j?['fails'] as num?)?.toInt() ?? 0, until: DateTime.tryParse(j?['until'] as String? ?? ''));
}
