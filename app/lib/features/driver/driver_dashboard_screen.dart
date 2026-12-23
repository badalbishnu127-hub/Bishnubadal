import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/geo.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/booking_widgets.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/common.dart';
import '../../data/models/models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/booking_repository.dart';
import '../../data/repositories/driver_repository.dart';
import '../../routing/app_router.dart';
import '../common/location_helper.dart';
import '../session/session_providers.dart';
import 'driver_location_controller.dart';

final driverOffersProvider = StreamProvider.autoDispose<List<Booking>>((ref) {
  final uid = ref.watch(authUserProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(bookingRepositoryProvider).driverOffers(uid);
});

class DriverDashboardScreen extends ConsumerStatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  ConsumerState<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends ConsumerState<DriverDashboardScreen> {
  Set<String> _seenOffers = {};

  Future<void> _ensureTracking(bool online) async {
    final ctrl = ref.read(driverLocationControllerProvider.notifier);
    final tracking = ref.read(driverLocationControllerProvider).tracking;
    final l = context.l10n;
    if (online && !tracking) {
      await ctrl.start(notificationTitle: 'AMBULINK — ${l.online}', notificationText: l.onlineHint);
    } else if (!online && tracking) {
      await ctrl.stop();
    }
  }

  Future<void> _toggle(bool goOnline) async {
    final l = context.l10n;
    final repo = ref.read(driverRepositoryProvider);
    if (goOnline) {
      final ok = await confirmDialog(context, title: l.goOnline, body: l.backgroundLocationNotice, confirmLabel: l.goOnline);
      if (!ok || !mounted) return;
      final pos = await obtainPosition(context, ref);
      if (pos == null || !mounted) return;
      final done = await guarded(
        context,
        () => repo.setAvailability(online: true, lat: pos.latitude, lng: pos.longitude, accuracy: pos.accuracy),
      );
      if (done) await _ensureTracking(true);
    } else {
      final done = await guarded(context, () => repo.setAvailability(online: false));
      if (done) await _ensureTracking(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final driver = ref.watch(driverProfileProvider).value;
    final presence = ref.watch(driverPresenceProvider).value ?? DriverPresence.offline;
    final offers = ref.watch(driverOffersProvider).value ?? const <Booking>[];
    final tracking = ref.watch(driverLocationControllerProvider);

    // Resume GPS streaming after an app restart while still online; stop when the server marks us offline.
    ref.listen(driverPresenceProvider, (_, next) {
      final p = next.value;
      if (p != null) _ensureTracking(p.online);
    });
    // Alert (haptic + sound) on each new offer while the app is open.
    ref.listen(driverOffersProvider, (_, next) {
      final ids = (next.value ?? const <Booking>[]).map((b) => b.id).toSet();
      if (ids.difference(_seenOffers).isNotEmpty) {
        HapticFeedback.heavyImpact();
        SystemSound.play(SystemSoundType.alert);
      }
      _seenOffers = ids;
    });

    final status = driver?.verificationStatus ?? VerificationStatus.unsubmitted;
    final approved = status == VerificationStatus.approved;
    final unread = ref.watch(notificationsProvider).value?.where((n) => !n.read).length ?? 0;
    final locale = ref.watch(localeProvider).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [AmbulinkLogo(size: 30), SizedBox(width: 8), AmbulinkWordmark(size: 19)]),
        actions: [
          IconButton(
            onPressed: () => context.push(Routes.notifications),
            icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.notifications_outlined)),
          ),
          IconButton(onPressed: () => context.push(Routes.settings), icon: const Icon(Icons.settings_outlined)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(driverOffersProvider);
          ref.invalidate(driverPresenceProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const ModeSwitch(current: UserRole.driver),
            const SizedBox(height: 14),
            Text(l.hello(driver?.fullName.split(' ').first ?? ''), style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 14),
            _VerificationBanner(driver: driver),
            if (approved) ...[
              _OnlineCard(online: presence.online, onToggle: _toggle, gpsError: tracking.error != null),
              const SizedBox(height: 16),
            ],
            if (presence.bookingId != null) ...[
              SectionTitle(l.currentTrip),
              _CurrentTripCard(bookingId: presence.bookingId!),
              const SizedBox(height: 16),
            ],
            if (approved && presence.online) ...[
              SectionTitle(l.incomingRequests),
              if (offers.isEmpty)
                AppCard(child: EmptyState(icon: Icons.notifications_paused_outlined, message: l.noRequests))
              else
                for (final b in offers) ...[
                  _OfferCard(booking: b, driverFix: tracking.lastFix == null ? null : (tracking.lastFix!.latitude, tracking.lastFix!.longitude)),
                  const SizedBox(height: 12),
                ],
              const SizedBox(height: 8),
            ],
            if (driver != null) ...[
              Row(
                children: [
                  Expanded(child: StatTile(label: l.completedTrips, value: '${driver.completedTrips}', icon: Icons.check_circle_outline)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      label: l.rating,
                      value: driver.ratingCount == 0 ? '—' : '${driver.rating?.toStringAsFixed(1)} ★',
                      icon: Icons.star_outline,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(label: l.cashCollected, value: 'Rs ${Fmt.npr(driver.totalCashCollected, locale: locale)}', icon: Icons.payments_outlined),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _VerificationBanner extends StatelessWidget {
  const _VerificationBanner({required this.driver});
  final DriverProfile? driver;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final status = driver?.verificationStatus ?? VerificationStatus.unsubmitted;
    final (Color bg, IconData icon, String title, String body, String? action) = switch (status) {
      VerificationStatus.approved => (AppColors.normalSoft, Icons.verified, l.verificationApproved, '', null),
      VerificationStatus.pending => (AppColors.mediumSoft, Icons.hourglass_top, l.verificationPending, l.verificationPendingBody, null),
      VerificationStatus.rejected => (
          AppColors.redSoft,
          Icons.error_outline,
          l.verificationRejected,
          driver?.rejectionReason ?? '',
          l.fixAndResubmit
        ),
      _ => (AppColors.redSoft, Icons.assignment_outlined, l.completeRegistration, l.completeRegistrationBody, l.completeRegistration),
    };
    if (status == VerificationStatus.approved) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [Icon(icon, color: AppColors.success, size: 18), const SizedBox(width: 6), Text(title, style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w700))]),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        color: bg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [Icon(icon), const SizedBox(width: 10), Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium))]),
            if (body.isNotEmpty) ...[const SizedBox(height: 6), Text(body)],
            const SizedBox(height: 6),
            Text(l.mustBeVerified, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
            if (action != null) ...[
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('open-registration'),
                onPressed: () => context.push(Routes.driverRegister),
                child: Text(action),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OnlineCard extends StatelessWidget {
  const _OnlineCard({required this.online, required this.onToggle, required this.gpsError});
  final bool online;
  final Future<void> Function(bool) onToggle;
  final bool gpsError;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppCard(
      color: online ? AppColors.normalSoft : Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: online ? AppColors.success : AppColors.textMuted, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(online ? l.online : l.offline, style: Theme.of(context).textTheme.titleLarge),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(online ? l.onlineHint : l.offlineHint, style: const TextStyle(color: AppColors.textMuted)),
          if (gpsError && online) ...[
            const SizedBox(height: 6),
            Text(l.locationNeeded, style: const TextStyle(color: AppColors.redDark, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 12),
          BusyButton(
            key: const Key('online-toggle'),
            label: online ? l.goOffline : l.goOnline,
            icon: online ? Icons.pause_circle_outline : Icons.power_settings_new,
            color: online ? AppColors.navy : AppColors.success,
            onPressed: () => onToggle(!online),
          ),
        ],
      ),
    );
  }
}

class _OfferCard extends ConsumerStatefulWidget {
  const _OfferCard({required this.booking, this.driverFix});
  final Booking booking;
  final (double, double)? driverFix;

  @override
  ConsumerState<_OfferCard> createState() => _OfferCardState();
}

class _OfferCardState extends ConsumerState<_OfferCard> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final b = widget.booking;
    final fix = widget.driverFix;
    final km = fix == null ? null : GeoMath.haversineKm(fix.$1, fix.$2, b.pickup.lat, b.pickup.lng);
    final remaining = b.offerExpiresAt?.difference(DateTime.now()).inSeconds;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: b.isRide ? AppColors.navy : b.condition.color, width: b.isCritical ? 3 : 1.5),
        boxShadow: b.isCritical ? [BoxShadow(color: AppColors.red.withValues(alpha: 0.25), blurRadius: 16)] : null,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (b.isRide)
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: Icon(b.rideVehicle?.icon ?? Icons.two_wheeler, size: 18),
                  label: Text(b.rideVehicle?.label(l) ?? ''),
                )
              else ...[
                ConditionBadge(b.condition),
                const SizedBox(width: 8),
                if (b.ambulanceType != AmbulanceType.any) Text(b.ambulanceType.label(l), style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
              const Spacer(),
              if (remaining != null && remaining > 0)
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.timer_outlined, size: 16),
                  label: Text(l.expiresIn(remaining)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          CaseSummary(booking: b),
          const SizedBox(height: 10),
          PlaceTile(icon: Icons.my_location, color: AppColors.red, label: l.pickup, place: b.pickup),
          if (km != null)
            Padding(
              padding: const EdgeInsets.only(left: 32, top: 2),
              child: Text(l.awayKm(Fmt.km(km)), style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ),
          const SizedBox(height: 8),
          PlaceTile(
            icon: b.isRide ? Icons.place : Icons.local_hospital,
            color: AppColors.navy,
            label: b.isRide ? l.dropLocation : l.destination,
            place: b.destination,
          ),
          if (b.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('${l.patientNotes}: ${b.notes}', style: const TextStyle(fontStyle: FontStyle.italic)),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: BusyButton(
                  outlined: true,
                  label: l.reject,
                  onPressed: () => guarded(context, () => ref.read(driverRepositoryProvider).rejectBooking(b.id)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: BusyButton(
                  key: Key('accept-${b.id}'),
                  label: l.accept,
                  icon: Icons.check,
                  color: b.isRide ? AppColors.navy : b.condition.color,
                  onPressed: () async {
                    final ok = await guarded(context, () => ref.read(driverRepositoryProvider).acceptBooking(b.id));
                    if (ok && context.mounted) context.push(Routes.driverTrip(b.id));
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CurrentTripCard extends ConsumerWidget {
  const _CurrentTripCard({required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final b = ref.watch(bookingProvider(bookingId)).value;
    if (b == null) return const SizedBox.shrink();
    return AppCard(
      color: b.isRide ? AppColors.background : b.condition.softColor,
      onTap: () => context.push(Routes.driverTrip(bookingId)),
      child: Row(
        children: [
          Icon(
            b.isRide ? (b.rideVehicle?.icon ?? Icons.two_wheeler) : b.condition.icon,
            color: b.isRide ? AppColors.navy : b.condition.color,
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.status.labelFor(l, ride: b.isRide), style: Theme.of(context).textTheme.titleMedium),
                Text(b.pickup.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
