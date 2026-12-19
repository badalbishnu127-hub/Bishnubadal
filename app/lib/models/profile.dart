/// The girl's own profile. Lives only on her phone, encrypted with her PIN
/// (see services/vault.dart). Never uploaded except the fields she marks in
/// [share], and only inside an emergency alert.
class Address {
  String province, district, municipality, ward, tole;
  Address({this.province = '', this.district = '', this.municipality = '', this.ward = '', this.tole = ''});

  bool get complete =>
      province.isNotEmpty && district.trim().isNotEmpty && municipality.trim().isNotEmpty && ward.trim().isNotEmpty;

  String text(String Function(String) provinceName) => [
        tole.trim(),
        municipality.trim().isEmpty ? '' : '${municipality.trim()}${ward.trim().isEmpty ? '' : '-${ward.trim()}'}',
        district.trim(),
        provinceName(province),
      ].where((e) => e.isNotEmpty).join(', ');

  Map<String, dynamic> toJson() =>
      {'province': province, 'district': district, 'municipality': municipality, 'ward': ward, 'tole': tole};

  factory Address.fromJson(Map<String, dynamic>? j) => Address(
        province: j?['province'] as String? ?? '',
        district: j?['district'] as String? ?? '',
        municipality: j?['municipality'] as String? ?? '',
        ward: j?['ward'] as String? ?? '',
        tole: j?['tole'] as String? ?? '',
      );

  Address copy() => Address.fromJson(toJson());
}

class ShareChoices {
  bool name, photo, age, currentAddress, parents, school;
  ShareChoices({
    this.name = true,
    this.photo = true,
    this.age = true,
    this.currentAddress = true,
    this.parents = false,
    this.school = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'photo': photo,
        'age': age,
        'currentAddress': currentAddress,
        'parents': parents,
        'school': school,
      };

  factory ShareChoices.fromJson(Map<String, dynamic>? j) => ShareChoices(
        name: j?['name'] as bool? ?? true,
        photo: j?['photo'] as bool? ?? true,
        age: j?['age'] as bool? ?? true,
        currentAddress: j?['currentAddress'] as bool? ?? true,
        parents: j?['parents'] as bool? ?? false,
        school: j?['school'] as bool? ?? false,
      );
}

const provinces = <String, List<String>>{
  'koshi': ['Koshi', 'कोशी'],
  'madhesh': ['Madhesh', 'मधेश'],
  'bagmati': ['Bagmati', 'बागमती'],
  'gandaki': ['Gandaki', 'गण्डकी'],
  'lumbini': ['Lumbini', 'लुम्बिनी'],
  'karnali': ['Karnali', 'कर्णाली'],
  'sudur': ['Sudurpashchim', 'सुदूरपश्चिम'],
};

const classes = <String>[
  'nursery', 'lkg', 'ukg', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12',
  'bachelor', 'master', 'none',
];

const documentTypes = <String>['citizenship', 'birth', 'student', 'nid', 'parent', 'other'];

class Profile {
  String phone;
  bool phoneVerified;
  String name;
  String gender; // girl | woman
  DateTime? dob;
  String? photoBase64; // small JPEG, encrypted with the rest
  String father, mother;
  int brothers, sisters, birthOrder;
  Address permanent;
  bool sameAddress;
  Address current;
  String classLevel, school, previousSchools;
  String documentType;
  bool documentSubmitted, familyVideoSubmitted, girlConfirmed;
  ShareChoices share;
  DateTime created, updated;

  Profile({
    this.phone = '',
    this.phoneVerified = false,
    this.name = '',
    this.gender = '',
    this.dob,
    this.photoBase64,
    this.father = '',
    this.mother = '',
    this.brothers = 0,
    this.sisters = 0,
    this.birthOrder = 1,
    Address? permanent,
    this.sameAddress = false,
    Address? current,
    this.classLevel = '',
    this.school = '',
    this.previousSchools = '',
    this.documentType = 'citizenship',
    this.documentSubmitted = false,
    this.familyVideoSubmitted = false,
    this.girlConfirmed = false,
    ShareChoices? share,
    DateTime? created,
    DateTime? updated,
  })  : permanent = permanent ?? Address(),
        current = current ?? Address(),
        share = share ?? ShareChoices(),
        created = created ?? DateTime.now(),
        updated = updated ?? DateTime.now();

  Address get livingAt => sameAddress ? permanent : current;

  static int? ageOn(DateTime? dob, DateTime today) {
    if (dob == null) return null;
    var a = today.year - dob.year;
    if (today.month < dob.month || (today.month == dob.month && today.day < dob.day)) a--;
    return (a >= 0 && a < 120) ? a : null;
  }

  int? get age => ageOn(dob, DateTime.now());

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'phoneVerified': phoneVerified,
        'name': name,
        'gender': gender,
        'dob': dob == null ? null : '${dob!.year.toString().padLeft(4, '0')}-${dob!.month.toString().padLeft(2, '0')}-${dob!.day.toString().padLeft(2, '0')}',
        'photo': photoBase64,
        'father': father,
        'mother': mother,
        'brothers': brothers,
        'sisters': sisters,
        'birthOrder': birthOrder,
        'permanent': permanent.toJson(),
        'sameAddress': sameAddress,
        'current': current.toJson(),
        'classLevel': classLevel,
        'school': school,
        'previousSchools': previousSchools,
        'documentType': documentType,
        'documentSubmitted': documentSubmitted,
        'familyVideoSubmitted': familyVideoSubmitted,
        'girlConfirmed': girlConfirmed,
        'share': share.toJson(),
        'created': created.toIso8601String(),
        'updated': updated.toIso8601String(),
      };

  factory Profile.fromJson(Map<String, dynamic> j) {
    DateTime? dob;
    final d = j['dob'] as String?;
    if (d != null && d.length >= 10) {
      final p = d.split('-').map(int.tryParse).toList();
      if (p.length == 3 && p.every((e) => e != null)) dob = DateTime(p[0]!, p[1]!, p[2]!);
    }
    return Profile(
      phone: j['phone'] as String? ?? '',
      phoneVerified: j['phoneVerified'] as bool? ?? false,
      name: j['name'] as String? ?? '',
      gender: j['gender'] as String? ?? '',
      dob: dob,
      photoBase64: j['photo'] as String?,
      father: j['father'] as String? ?? '',
      mother: j['mother'] as String? ?? '',
      brothers: (j['brothers'] as num?)?.toInt() ?? 0,
      sisters: (j['sisters'] as num?)?.toInt() ?? 0,
      birthOrder: (j['birthOrder'] as num?)?.toInt() ?? 1,
      permanent: Address.fromJson(j['permanent'] as Map<String, dynamic>?),
      sameAddress: j['sameAddress'] as bool? ?? false,
      current: Address.fromJson(j['current'] as Map<String, dynamic>?),
      classLevel: j['classLevel'] as String? ?? '',
      school: j['school'] as String? ?? '',
      previousSchools: j['previousSchools'] as String? ?? '',
      documentType: j['documentType'] as String? ?? 'citizenship',
      documentSubmitted: j['documentSubmitted'] as bool? ?? false,
      familyVideoSubmitted: j['familyVideoSubmitted'] as bool? ?? false,
      girlConfirmed: j['girlConfirmed'] as bool? ?? false,
      share: ShareChoices.fromJson(j['share'] as Map<String, dynamic>?),
      created: DateTime.tryParse(j['created'] as String? ?? ''),
      updated: DateTime.tryParse(j['updated'] as String? ?? ''),
    );
  }

  Profile copy() => Profile.fromJson(toJson());
}

/// Validation rules for each registration step. Returns a string key or null.
class ProfileRules {
  static final _phone = RegExp(r'^9[78]\d{8}$');

  static String normalizePhone(String s) {
    var d = s.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('977') && d.length == 13) d = d.substring(3);
    return d;
  }

  static String? phone(String s) => _phone.hasMatch(normalizePhone(s)) ? null : 'e_phone';

  static String? me(Profile p, DateTime today) {
    if (p.name.trim().length < 2) return 'e_full_name';
    if (p.gender.isEmpty) return 'e_gender';
    if (p.gender != 'girl' && p.gender != 'woman') return 'e_gender_other';
    if (p.dob == null || p.dob!.isAfter(today) || Profile.ageOn(p.dob, today) == null) return 'e_dob';
    return null;
  }

  static String? family(Profile p) {
    if (p.father.trim().isEmpty && p.mother.trim().isEmpty) return 'e_parents';
    if (p.brothers < 0 || p.sisters < 0 || p.birthOrder < 1) return 'e_order';
    if (p.birthOrder > p.brothers + p.sisters + 1) return 'e_order';
    return null;
  }

  static String? address(Profile p) {
    if (!p.permanent.complete) return 'e_addr';
    if (!p.sameAddress && !p.current.complete) return 'e_addr';
    return null;
  }

  static String? education(Profile p) => p.classLevel.isEmpty ? 'e_class' : null;

  static String? document(Profile p, {required bool hasPhoto, required bool hasVideo, DateTime? videoTime, required DateTime now}) {
    if (!hasPhoto && !p.documentSubmitted) return 'e_id';
    if (p.documentType == 'parent' && !p.familyVideoSubmitted) {
      if (!hasVideo) return 'e_vid';
      if (videoTime != null && now.difference(videoTime).inDays > 7) return 'e_vid_old';
    }
    return null;
  }

  static String? pin(String a, String b) {
    if (!RegExp(r'^\d{4,6}$').hasMatch(a)) return 'e_pin';
    if (a != b) return 'e_pin2';
    if (RegExp(r'^(\d)\1+$').hasMatch(a) || '0123456789'.contains(a) || '9876543210'.contains(a)) return 'e_weak';
    return null;
  }
}
