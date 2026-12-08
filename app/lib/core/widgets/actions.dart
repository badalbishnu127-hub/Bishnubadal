import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_colors.dart';
import '../utils/failure.dart';
import 'common.dart';

void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.redDark : AppColors.navy,
    ));
}

/// Runs [action] and shows any failure as a snackbar. Returns true on success.
Future<bool> guarded(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (e) {
    if (context.mounted) {
      showSnack(context, AppFailure.from(e, fallback: context.l10n.somethingWentWrong).message, error: true);
    }
    return false;
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  String? confirmLabel,
  bool destructive = false,
}) async {
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(96, 44),
            backgroundColor: destructive ? AppColors.redDark : AppColors.red,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel ?? l.confirm),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Opens the dialer (no CALL_PHONE permission needed; the user taps call).
Future<void> callNumber(BuildContext context, String number) async {
  final uri = Uri(scheme: 'tel', path: number);
  if (!await launchUrl(uri) && context.mounted) {
    showSnack(context, context.l10n.callNumber(number), error: true);
  }
}

/// Opens turn-by-turn navigation in Google Maps (falls back to the browser /
/// Apple Maps when Google Maps isn't installed).
Future<void> openNavigation(double lat, double lng) async {
  final candidates = <Uri>[
    if (!kIsWeb && Platform.isAndroid) Uri.parse('google.navigation:q=$lat,$lng&mode=d'),
    if (!kIsWeb && Platform.isIOS) Uri.parse('comgooglemaps://?daddr=$lat,$lng&directionsmode=driving'),
    Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving'),
    if (!kIsWeb && Platform.isIOS) Uri.parse('maps://?daddr=$lat,$lng'),
  ];
  for (final uri in candidates) {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
  }
}

Future<void> sendSms(List<String> recipients, String body) async {
  final uri = Uri(
    scheme: 'sms',
    path: recipients.join(Platform.isIOS ? ',' : ';'),
    queryParameters: {'body': body},
  );
  await launchUrl(uri);
}
