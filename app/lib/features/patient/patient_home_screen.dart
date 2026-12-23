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

/// Home after login: two separate services, Ambulance and Ride (bike / car taxi).
class PatientHomeScreen extends ConsumerStatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  ConsumerState<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends ConsumerState<PatientHomeScreen> {
  static const _prefKey = 'home_service';
  late AppService _service = AppService.fromWire(ref.read(sharedPrefsProvider).getString(_prefKey));

  void _select(AppService s) {
    setState(() => _service = s);
    ref.read(sharedPrefsProvider).setString(_prefKey, s.wire);
  }

  @override
  Widget build(BuildContext context) {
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
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ServiceTile(
                  key: const Key('service-ambulance'),
                  icon: Icons.local_hospital,
                  title: l.serviceAmbulance,
                  subtitle: l.serviceAmbulanceDesc,
                  color: AppColors.red,
                  selected: _service == AppService.ambulance,
                  onTap: () => _select(AppService.ambulance),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ServiceTile(
                  key: const Key('service-ride'),
                  icon: Icons.two_wheeler,
                  title: l.serviceRide,
                  subtitle: l.serviceRideDesc,
                  color: AppColors.navy,
                  selected: _service == AppService.ride,
                  onTap: () => _select(AppService.ride),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ServiceTile(
                  key: const Key('service-delivery'),
                  icon: Icons.local_shipping_outlined,
                  title: l.serviceDelivery,
                  subtitle: l.serviceDeliveryDesc,
                  color: AppColors.success,
                  selected: _service == AppService.delivery,
                  onTap: () => _select(AppService.delivery),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (active != null) ...[_ActiveBookingCard(booking: active), const SizedBox(height: 16)],
          switch (_service) {
            AppService.ambulance => _AmbulanceHome(active: active),
            AppService.ride => _RideHome(active: active),
            AppService.delivery => _DeliveryHome(active: active),
          },
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? color : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: selected ? color : AppColors.border, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 30, color: selected ? Colors.white : color),
                const SizedBox(height: 8),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: selected ? Colors.white : AppColors.navy),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: selected ? Colors.white.withValues(alpha: 0.9) : AppColors.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ambulance service: emergency button, accident report, find ambulance, 102.
class _AmbulanceHome extends StatelessWidget {
  const _AmbulanceHome({required this.active});
  final Booking? active;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final active = this.active;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
    );
  }
}

/// Ride sharing: where to, bike or car.
class _RideHome extends StatelessWidget {
  const _RideHome({required this.active});
  final Booking? active;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final active = this.active;
    void open([RideVehicle? v]) => active != null
        ? context.push(Routes.tracking(active.id))
        : context.push(v == null ? Routes.ride : '${Routes.ride}?vehicle=${v.wire}');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: AppColors.navy,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            key: const Key('ride-where-to'),
            borderRadius: BorderRadius.circular(20),
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.whereTo,
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const Icon(Icons.arrow_forward, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (final v in RideVehicle.values) ...[
              if (v != RideVehicle.values.first) const SizedBox(width: 12),
              Expanded(
                child: AppCard(
                  onTap: () => open(v),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(v.icon, color: AppColors.navy, size: 34),
                      const SizedBox(height: 8),
                      Text(v.label(l), style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(v.description(l), style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Row(
            children: [
              const Icon(Icons.payments_outlined, color: AppColors.navy),
              const SizedBox(width: 12),
              Expanded(child: Text(l.rideCashInfo, style: const TextStyle(fontSize: 13))),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(l.rideSafetyNote, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
      ],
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

/// Parcel delivery: send something by bike or car.
class _DeliveryHome extends StatelessWidget {
  const _DeliveryHome({required this.active});
  final Booking? active;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final active = this.active;
    void open([RideVehicle? v]) => active != null
        ? context.push(Routes.tracking(active.id))
        : context.push(v == null ? Routes.delivery : '${Routes.delivery}?vehicle=${v.wire}');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: AppColors.success,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            key: const Key('send-parcel'),
            borderRadius: BorderRadius.circular(20),
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              child: Row(
                children: [
                  const Icon(Icons.inventory_2_outlined, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.sendParcel,
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const Icon(Icons.arrow_forward, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (final v in RideVehicle.values) ...[
              if (v != RideVehicle.values.first) const SizedBox(width: 12),
              Expanded(
                child: AppCard(
                  onTap: () => open(v),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(v.icon, color: AppColors.navy, size: 34),
                      const SizedBox(height: 8),
                      Text(l.deliveryBy(v.label(l)), style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(v.deliveryDescription(l), style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Row(
            children: [
              const Icon(Icons.verified_user_outlined, color: AppColors.navy),
              const SizedBox(width: 12),
              Expanded(child: Text(l.deliveryRules, style: const TextStyle(fontSize: 13))),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActiveBookingCard extends StatelessWidget {
  const _ActiveBookingCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ride = booking.isRide;
    return AppCard(
      color: ride ? AppColors.background : booking.condition.softColor,
      onTap: () => context.push(Routes.tracking(booking.id)),
      child: Row(
        children: [
          Icon(
            booking.isDelivery ? Icons.inventory_2_outlined : ride ? (booking.rideVehicle?.icon ?? Icons.two_wheeler) : booking.condition.icon,
            color: ride ? AppColors.navy : booking.condition.color,
            size: 32,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.activeBooking, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                Text(booking.status.labelFor(l, ride: booking.isRide, delivery: booking.isDelivery), style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
          TextButton(onPressed: () => context.push(Routes.tracking(booking.id)), child: Text(l.viewTrip)),
        ],
      ),
    );
  }
}
