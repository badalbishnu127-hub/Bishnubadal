import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';

/// SMS + call helpers.
///
/// OS limit: iOS never lets an app send SMS silently, and Google Play only
/// allows background SMS for default SMS apps. So the compliant fallback is to
/// open the SMS app with every contact and the message already filled in —
/// the user taps Send once. When the backend is online it sends the SMS itself.
class SmsFallback {
  static String message(LocationFix? fix, String language, {String name = '', String extra = ''}) {
    final link = fix?.mapLink ?? (language == 'ne' ? '(स्थान उपलब्ध छैन)' : '(location unavailable)');
    final battery = fix?.batteryPct != null ? ' | Battery ${fix!.batteryPct}%' : '';
    final more = extra.isEmpty ? '' : ' | $extra';
    final who = name.trim();
    return language == 'ne'
        ? 'GPVC आपतकाल! ${who.isEmpty ? 'मलाई' : '$who लाई'} तुरुन्त सहयोग चाहियो। स्थान: $link$battery$more. '
            'आवश्यक भए प्रहरी 100 वा महिला हेल्पलाइन 1145 मा फोन गर्नुहोस्।'
        : 'GPVC EMERGENCY! ${who.isEmpty ? 'I need' : '$who needs'} help now. Location: $link$battery$more. '
            'If needed call Police 100 or Women Helpline 1145.';
  }

  static Uri smsUri(List<String> phones, String body, {bool? ios}) {
    final isIos = ios ?? Platform.isIOS;
    final to = phones.join(',');
    final encoded = Uri.encodeComponent(body);
    return Uri.parse(isIos ? 'sms:/open?addresses=$to&body=$encoded' : 'sms:$to?body=$encoded');
  }

  static Future<bool> openComposer(List<TrustedContact> contacts, String body) async {
    if (contacts.isEmpty) return false;
    final uri = smsUri(contacts.map((c) => c.phone).toList(), body);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> call(String number) async {
    try {
      return await launchUrl(Uri(scheme: 'tel', path: number),
          mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openLink(String url) async {
    try {
      return await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
