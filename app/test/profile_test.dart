import 'package:flutter_test/flutter_test.dart';
import 'package:gpvc/models/profile.dart';
import 'package:gpvc/services/vault.dart';

Profile sample() => Profile(
      phone: '9812345678',
      phoneVerified: true,
      name: 'Sita Sharma',
      gender: 'girl',
      dob: DateTime(2010, 5, 15),
      father: 'Ram Sharma',
      mother: 'Gita Sharma',
      brothers: 1,
      sisters: 1,
      birthOrder: 2,
      permanent: Address(province: 'bagmati', district: 'Kathmandu', municipality: 'Kathmandu', ward: '10', tole: 'Baneshwor'),
      sameAddress: true,
      classLevel: '9',
      school: 'Shree Kanya Secondary School',
    );

void main() {
  group('Profile', () {
    test('age from date of birth', () {
      expect(Profile.ageOn(DateTime(2010, 5, 15), DateTime(2026, 5, 14)), 15);
      expect(Profile.ageOn(DateTime(2010, 5, 15), DateTime(2026, 5, 15)), 16);
      expect(Profile.ageOn(DateTime(2030, 1, 1), DateTime(2026, 1, 1)), isNull);
    });

    test('json round trip keeps everything', () {
      final p = Profile.fromJson(sample().toJson());
      expect(p.name, 'Sita Sharma');
      expect(p.dob, DateTime(2010, 5, 15));
      expect(p.livingAt.tole, 'Baneshwor');
      expect(p.share.parents, isFalse);
    });

    test('step rules', () {
      final today = DateTime(2026, 12, 19);
      expect(ProfileRules.phone('+977 981-234-5678'), isNull);
      expect(ProfileRules.phone('12345'), 'e_phone');
      final p = sample();
      expect(ProfileRules.me(p, today), isNull);
      p.gender = 'other';
      expect(ProfileRules.me(p, today), 'e_gender_other');
      p.gender = 'girl';
      p.birthOrder = 5;
      expect(ProfileRules.family(p), 'e_order');
      p.birthOrder = 2;
      expect(ProfileRules.family(p), isNull);
      expect(ProfileRules.address(p), isNull);
      p.sameAddress = false;
      expect(ProfileRules.address(p), 'e_addr');
      p.documentType = 'parent';
      expect(ProfileRules.document(p, hasPhoto: true, hasVideo: false, now: today), 'e_vid');
      expect(
          ProfileRules.document(p,
              hasPhoto: true, hasVideo: true, videoTime: today.subtract(const Duration(days: 30)), now: today),
          'e_vid_old');
      expect(ProfileRules.document(p, hasPhoto: true, hasVideo: true, videoTime: today, now: today), isNull);
      expect(ProfileRules.pin('1234', '1234'), 'e_weak');
      expect(ProfileRules.pin('2580', '2581'), 'e_pin2');
      expect(ProfileRules.pin('2580', '2580'), isNull);
    });
  });

  group('Security wall', () {
    final vault = Vault(iterations: 1000); // small for test speed; the app uses 150 000

    test('seal hides the profile and the right PIN opens it', () async {
      final sealed = await vault.seal('2580', sample());
      final stored = sealed.toJson().toString();
      for (final secret in ['Sita', 'Baneshwor', '9812345678', 'Ram Sharma', '2010']) {
        expect(stored.contains(secret), isFalse, reason: '$secret leaked');
      }
      final back = await vault.open('2580', SealedVault.fromJson(sealed.toJson()));
      expect(back.name, 'Sita Sharma');
    });

    test('wrong PIN is refused', () async {
      final sealed = await vault.seal('2580', sample());
      expect(() => vault.open('1111', sealed), throwsA(isA<WrongPin>()));
    });

    test('lockout after 5 wrong tries', () {
      final l = Lockout();
      final now = DateTime(2026);
      for (var i = 0; i < 4; i++) {
        expect(l.fail(now), greaterThan(0));
      }
      expect(l.fail(now), 0);
      expect(l.remaining(now), const Duration(seconds: 30));
      expect(l.remaining(now.add(const Duration(seconds: 31))), isNull);
    });
  });
}
