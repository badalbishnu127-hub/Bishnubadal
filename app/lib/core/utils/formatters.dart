import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  static String npr(num amount, {String locale = 'en'}) =>
      NumberFormat.decimalPattern(locale == 'ne' ? 'ne' : 'en_IN').format(amount);

  static String km(double km) => km < 10 ? km.toStringAsFixed(1) : km.round().toString();

  static String dateTime(DateTime? d, {String locale = 'en'}) =>
      d == null ? '—' : DateFormat.yMMMd(locale).add_jm().format(d.toLocal());

  static String date(DateTime? d, {String locale = 'en'}) =>
      d == null ? '—' : DateFormat.yMMMd(locale).format(d.toLocal());

  /// Masks all but the last 3 digits of a phone number for display.
  static String maskPhone(String phone) {
    if (phone.length < 6) return phone;
    return '${phone.substring(0, 4)}${'•' * (phone.length - 7)}${phone.substring(phone.length - 3)}';
  }
}
