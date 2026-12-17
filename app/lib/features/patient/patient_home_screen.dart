import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/booking_widgets.dart';
import '../../core/widgets/common.dart';
import '../../data/models/models.dart';
import '../../routing/app_router.dart';
import '../session/session_providers.dart';

class PatientHomeScreen extends ConsumerWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final user = ref.watch(appUserProvider).value;
    final active = ref.watch(activeBookingProvider).value;
    final unread = ref.watch(notificationsProvider).value?.where((n) => !n.read).length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [AmbulinkLogo(size: 30), SizedBox(width: 8), AmbulinkWordmark(size: 19)]),
        actions: [
          IconButton(
            tooltip: l.notifications,
            onPressed: () => context.push(Routes.notifications),
            icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.notifications_outlined)),
          ),
          IconButton(tooltip: l.settings, onPressed: () => context.push(Routes.settings), icon: const Icon(Icons.settings_outlined)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const ModeSwitch(current: UserRole.patient),
          const SizedBox(height: 14),
          Text(
            l.hello(user?.firstName.isNotEmpty == true ? user!.firstName : '👋'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          if (active != null) ...[_ActiveBookingCard(booking: active), const SizedBox(height: 16)],
          _EmergencyButton(onTap: () => context.push(Routes.emergency)),
          const SizedBox(height: 14),
          AppCard(
            key: const Key('saw-accident'),
            onTap: active != null
                ? () => context.push(Routes.tracking(active.id))
                : () => context.push('${Routes.emergency}?case=accident&for=bystander'),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: AppColors.redSoft, borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.car_crash_outlined, color: AppColors.red, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.sawAccident, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(l.sawAccidentDesc, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            key: const Key('find-ambulance'),
            onTap: active != null ? () => context.push(Routes.tracking(active.id)) : () => context.push(Routes.book),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.airport_shuttle, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.findAmbulance, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(l.findAmbulanceDesc, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.call,
                  label: l.call102,
                  color: AppColors.red,
                  onTap: () => callNumber(context, AppConfig.ambulanceEmergencyNumber),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickAction(
                  icon: Icons.contacts_outlined,
                  label: l.emergencyContacts,
                  color: AppColors.navy,
                  onTap: () => context.push(Routes.contacts),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(l.emergencyDisclaimer, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

class _EmergencyButton extends StatelessWidget {
  const _EmergencyButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Semantics(
      button: true,
      label: '${l.emergency}. ${l.emergencyDesc}',
      child: Material(
        color: AppColors.red,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          key: const Key('emergency-button'),
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: [
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), shape: BoxShape.circle),
                  child: const Icon(Icons.emergency, color: Colors.white, size: 38),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.emergency,
                        style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1),
                      ),
                      const SizedBox(height: 4),
                      Text(l.emergencyDesc, style: TextStyle(color: Colors.white.withValues(alpha: 0.92))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.color, required this.onTap});
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _ActiveBookingCard extends StatelessWidget {
  const _ActiveBookingCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppCard(
      color: booking.condition.softColor,
      onTap: () => context.push(Routes.tracking(booking.id)),
      child: Row(
        children: [
          Icon(booking.condition.icon, color: booking.condition.color, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.activeBooking, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                Text(booking.status.label(l), style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
          TextButton(onPressed: () => context.push(Routes.tracking(booking.id)), child: Text(l.viewTrip)),
        ],
      ),
    );
  }
}
