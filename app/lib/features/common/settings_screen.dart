import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/common.dart';
import '../../data/services/location_service.dart';
import '../../data/services/push_service.dart';
import '../../routing/app_router.dart';
import '../session/session_providers.dart';
import 'profile_screen.dart';

final _permissionsProvider = FutureProvider.autoDispose<(bool, LocationAccess)>((ref) async {
  final push = await ref.read(pushServiceProvider).isPermitted().catchError((_) => false);
  final loc = await ref.read(locationServiceProvider).currentAccess();
  return (push, loc);
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = ref.watch(localeProvider).languageCode;
    final perms = ref.watch(_permissionsProvider).value;
    Widget status(bool ok) => Text(ok ? l.allowed : l.notAllowed,
        style: TextStyle(color: ok ? AppColors.success : AppColors.redDark, fontWeight: FontWeight.w600));

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(
            leading: const Icon(Icons.translate),
            title: Text(l.language),
            trailing: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [ButtonSegment(value: 'en', label: Text(l.english)), ButtonSegment(value: 'ne', label: Text(l.nepali))],
              selected: {lang},
              onSelectionChanged: (s) => ref.read(localeProvider.notifier).set(s.first),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: Text(l.notificationPermission),
            trailing: perms == null ? null : status(perms.$1),
            onTap: () async {
              await ref.read(pushServiceProvider).requestPermission();
              ref.invalidate(_permissionsProvider);
            },
          ),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(l.locationPermission),
            trailing: perms == null ? null : status(perms.$2 == LocationAccess.granted),
            onTap: () async {
              final svc = ref.read(locationServiceProvider);
              final r = await svc.ensurePermission();
              if (r == LocationAccess.deniedForever) await svc.openAppSettings();
              if (r == LocationAccess.serviceDisabled) await svc.openLocationSettings();
              ref.invalidate(_permissionsProvider);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l.privacy),
            onTap: () => showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(l.privacy),
                content: Text('${l.privacyBody}\n\n${l.emergencyDisclaimer}'),
                actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.close))],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.support_agent),
            title: Text(l.support),
            onTap: () => context.push(Routes.support),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l.about),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'AMBULINK',
              applicationVersion: AppConfig.appVersion,
              applicationIcon: const AmbulinkLogo(size: 48),
              applicationLegalese: l.emergencyDisclaimer,
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.redDark),
            title: Text(l.signOut, style: const TextStyle(color: AppColors.redDark)),
            onTap: () => signOutFlow(context, ref),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(l.version(AppConfig.appVersion), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
          ),
        ],
      ),
    );
  }
}
