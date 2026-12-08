/// Input validation and normalisation shared by forms.
class Validators {
  Validators._();

  /// Normalises Nepali mobile input to E.164. Accepts `98XXXXXXXX`,
  /// `+97798XXXXXXXX`, `97798XXXXXXXX` and other full international numbers.
  /// Returns null when invalid.
  static String? normalizePhone(String input, {String dialCode = '+977'}) {
    var s = input.replaceAll(RegExp(r'[\s\-()]'), '');
    if (s.isEmpty) return null;
    if (s.startsWith('00')) s = '+${s.substring(2)}';
    if (!s.startsWith('+')) {
      if (s.startsWith('977') && s.length == 13) {
        s = '+$s';
      } else {
        s = '$dialCode${s.startsWith('0') ? s.substring(1) : s}';
      }
    }
    if (!RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(s)) return null;
    // Nepal mobile numbers: +977 9[678]X XXXXXXX (10 digits after the code).
    if (s.startsWith('+977') && !RegExp(r'^\+9779[678][0-9]{8}$').hasMatch(s)) return null;
    return s;
  }

  static bool isValidOtp(String s) => RegExp(r'^[0-9]{6}$').hasMatch(s.trim());

  static String? requiredText(String? v, {int min = 1, int max = 200, required String message}) {
    final t = v?.trim() ?? '';
    if (t.length < min || t.length > max) return message;
    return null;
  }

  static bool isValidEmail(String s) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s.trim());

  /// Nepal vehicle plates vary (old zonal "Ba 1 Ja 1234", provincial "Bagmati 01-002 Pa 1234",
  /// embossed). Accept letters (incl. Devanagari), digits, spaces and dashes, 4–30 chars.
  static bool isPlausiblePlate(String s) {
    final t = s.trim();
    return t.length >= 4 && t.length <= 30 && RegExp(r'^[A-Za-z0-9ऀ-ॿ\s\-]+$').hasMatch(t);
  }

  static bool isPlausibleLicence(String s) {
    final t = s.trim();
    return t.length >= 5 && t.length <= 40 && RegExp(r'^[A-Za-z0-9\-/ ]+$').hasMatch(t);
  }
}
