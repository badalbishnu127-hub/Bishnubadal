import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/common.dart';
import '../../data/services/location_service.dart';

/// Asks for location permission when needed and returns a fix, or null after
/// explaining to the user what to do (enable GPS / open settings).
Future<Position?> obtainPosition(BuildContext context, WidgetRef ref) async {
  final svc = ref.read(locationServiceProvider);
  final l = context.l10n;
  final access = await svc.ensurePermission();
  if (!context.mounted) return null;
  if (access != LocationAccess.granted) {
    final serviceOff = access == LocationAccess.serviceDisabled;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.location_off),
        title: Text(serviceOff ? l.locationServicesOff : l.locationPermission),
        content: Text(l.locationNeeded),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.close)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
            onPressed: () {
              Navigator.pop(ctx);
              serviceOff ? svc.openLocationSettings() : svc.openAppSettings();
            },
            child: Text(l.openSettings),
          ),
        ],
      ),
    );
    return null;
  }
  try {
    return await svc.currentPosition();
  } catch (_) {
    // Timeout indoors: fall back to the last known fix.
    return svc.lastKnown();
  }
}
