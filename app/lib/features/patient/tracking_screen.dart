import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/geo.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/booking_widgets.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/map_view.dart';
import '../../data/models/models.dart';
import '../../data/repositories/booking_repository.dart';
import '../../data/repositories/driver_repository.dart';
import '../../data/services/location_service.dart';
import '../../routing/app_router.dart';
import '../session/session_providers.dart';

/// Assigned driver's live position (security rules allow this only for the
/// patient of the driver's current booking).
final driverLiveLocationProvider = StreamProvider.autoDispose.family<LiveLocation?, String>(
  (ref, driverId) => ref.watch(driverRepositoryProvider).watchDriverLocation(driverId),
);

class TrackingScreen extends ConsumerStatefulWidget {
  const TrackingScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  StreamSubscription<Position>? _posSub;
  DateTime _lastPublish = DateTime(0);
  String? _route;
  String _routeKey = '';
  bool _ratingShown = false;

  @override
  void dispose() {
    _posSub?.cancel();
    super.dispose();
  }

  /// Shares the patient's live location with the assigned driver until pickup.
  Future<void> _syncLocationSharing(Booking b) async {
    final share = b.status.index <= BookingStatus.arrived.index && b.status != BookingStatus.cancelled;
    if (share && _posSub == null) {
      final svc = ref.read(locationServiceProvider);
      if (await svc.currentAccess() != LocationAccess.granted) return;
      _posSub = svc.patientStream().listen((p) {
        if (DateTime.now().difference(_lastPublish) < const Duration(seconds: 10)) return;
        _lastPublish = DateTime.now();
        ref
            .read(bookingRepositoryProvider)
            .publishPatientLocation(widget.bookingId, p.latitude, p.longitude, p.accuracy)
            .catchError((_) {});
      }, onError: (_) {});
    } else if (!share && _posSub != null) {
      await _posSub?.cancel();
      _posSub = null;
    }
  }

  Future<void> _syncRoute(Booking b, LiveLocation? driver) async {
    (double, double)? from, to;
    final beforePickup = b.status.index < BookingStatus.pickedUp.index;
    if (beforePickup && driver != null && b.status.hasDriver) {
      from = (driver.lat, driver.lng);
      to = (b.pickup.lat, b.pickup.lng);
    } else if (!beforePickup && b.destination != null && b.status.isActive) {
      from = (b.pickup.lat, b.pickup.lng);
      to = (b.destination!.lat, b.destination!.lng);
    }
    if (from == null || to == null) return;
    final key = '${b.status.index < BookingStatus.pickedUp.index}';
    if (key == _routeKey) return;
    _routeKey = key;
    try {
      final r = await ref.read(bookingRepositoryProvider).routePolyline(from.$1, from.$2, to.$1, to.$2);
      if (mounted) setState(() => _route = r);
    } catch (_) {}
  }

  Future<void> _cancel(Booking b) async {
    final l = context.l10n;
    final reason = await showModalBottomSheet<CancelReason>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(l.cancelReasonTitle, style: Theme.of(ctx).textTheme.titleMedium),
            ),
            for (final r in CancelReason.values)
              ListTile(title: Text(r.label(l)), onTap: () => Navigator.pop(ctx, r)),
          ],
        ),
      ),
    );
    if (reason == null || !mounted) return;
    await guarded(context, () => ref.read(bookingRepositoryProvider).cancelBooking(b.id, reason));
  }

  Future<void> _share(Booking b) async {
    final l = context.l10n;
    final contacts = ref.read(emergencyContactsProvider).value ?? const [];
    final link = b.pickup.mapsLink;
    final text = l.shareMessage(b.status.label(l), b.pickup.displayName, link) +
        (b.driver != null ? ' · ${b.driver!.name} ${b.driver!.phone} ${b.driver!.ambulanceRegistration}' : '');
    if (contacts.isNotEmpty) {
      await sendSms(contacts.map((c) => c.phone).toList(), text);
    } else {
      await SharePlus.instance.share(ShareParams(text: text));
    }
  }

  Future<void> _rate(Booking b) async {
    final l = context.l10n;
    var stars = 5;
    final comment = TextEditingController();
    final submit = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(ctx).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.rateTrip, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      iconSize: 40,
                      onPressed: () => set(() => stars = i),
                      icon: Icon(i <= stars ? Icons.star_rounded : Icons.star_outline_rounded, color: AppColors.medium),
                    ),
                ],
              ),
              TextField(controller: comment, maxLength: 500, maxLines: 2, decoration: InputDecoration(labelText: l.rateComment)),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.submit)),
            ],
          ),
        ),
      ),
    );
    if (submit != true || !mounted) return;
    final ok = await guarded(context, () => ref.read(bookingRepositoryProvider).rateTrip(b.id, stars, comment.text.trim()));
    if (ok && mounted) showSnack(context, l.thanksForRating);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final async = ref.watch(bookingProvider(widget.bookingId));
    return async.when(
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorView(error: e, onRetry: () => ref.invalidate(bookingProvider(widget.bookingId)))),
      data: (b) {
        if (b == null) return Scaffold(appBar: AppBar(), body: EmptyState(icon: Icons.search_off, message: l.somethingWentWrong));
        final driverLoc = b.driverId != null && b.status.hasDriver && b.status.isActive
            ? ref.watch(driverLiveLocationProvider(b.driverId!)).value
            : null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _syncLocationSharing(b);
          _syncRoute(b, driverLoc);
          if (b.status == BookingStatus.completed && !b.rated && !_ratingShown) {
            _ratingShown = true;
            _rate(b);
          }
        });
        return _buildScaffold(context, b, driverLoc);
      },
    );
  }

  Widget _buildScaffold(BuildContext context, Booking b, LiveLocation? driverLoc) {
    final l = context.l10n;
    final locale = ref.watch(localeProvider).languageCode;
    final pins = <MapPin>[
      MapPin(id: 'pickup', lat: b.pickup.lat, lng: b.pickup.lng, kind: PinKind.pickup, title: l.pickup),
      if (b.destination != null)
        MapPin(id: 'dest', lat: b.destination!.lat, lng: b.destination!.lng, kind: PinKind.destination, title: l.destination),
      if (driverLoc != null)
        MapPin(
          id: 'driver',
          lat: driverLoc.lat,
          lng: driverLoc.lng,
          kind: PinKind.ambulance,
          title: b.driver?.ambulanceRegistration,
          rotation: driverLoc.heading ?? 0,
        ),
    ];

    int? etaMin;
    if (driverLoc != null && b.status.index < BookingStatus.pickedUp.index) {
      etaMin = GeoMath.approxEtaMinutes(GeoMath.haversineKm(driverLoc.lat, driverLoc.lng, b.pickup.lat, b.pickup.lng));
    } else if (driverLoc != null && b.destination != null && b.status == BookingStatus.pickedUp) {
      etaMin = GeoMath.approxEtaMinutes(
          GeoMath.haversineKm(driverLoc.lat, driverLoc.lng, b.destination!.lat, b.destination!.lng));
    } else if (b.status == BookingStatus.accepted) {
      etaMin = b.driverEta?.minutes;
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Expanded(child: Text(b.status.labelFor(l, ride: b.isRide, delivery: b.isDelivery))),
          if (b.isRide)
            ServiceBadge(b)
          else
            ConditionBadge(b.condition),
        ]),
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.38,
            child: MapView(pins: pins, encodedRoute: _route),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                if (b.status == BookingStatus.searching || b.status == BookingStatus.driverAssigned)
                  _SearchingCard(booking: b),
                if (b.status == BookingStatus.cancelled) _CancelledCard(booking: b),
                if (b.driver != null && b.status.hasDriver) ...[
                  _DriverCard(driver: b.driver!, etaMinutes: b.status.isActive ? etaMin : null, ride: b.isRide, delivery: b.isDelivery),
                  const SizedBox(height: 14),
                ],
                if (b.status.hasDriver) ...[
                  AppCard(child: StatusTimeline(booking: b)),
                  const SizedBox(height: 14),
                ],
                if (b.isDelivery) ...[
                  AppCard(child: DeliverySummary(booking: b)),
                  const SizedBox(height: 14),
                ],
                AppCard(
                  child: Column(
                    children: [
                      PlaceTile(icon: Icons.my_location, color: AppColors.red, label: l.pickup, place: b.pickup),
                      const SizedBox(height: 10),
                      PlaceTile(
                        icon: b.isRide ? Icons.place : Icons.local_hospital,
                        color: AppColors.navy,
                        label: b.isRide ? l.dropLocation : l.destination,
                        place: b.destination,
                      ),
                      if (b.fareEstimate != null) ...[
                        const Divider(height: 24),
                        InfoRow(
                          icon: Icons.payments_outlined,
                          label: '${l.estimatedFare} · ${l.cashPayment}',
                          value: b.paymentStatus == 'collected' && b.paymentAmount != null
                              ? l.paid('NPR ${Fmt.npr(b.paymentAmount!, locale: locale)}')
                              : b.isRide
                                  ? Fmt.npr(b.fareEstimate!.amount, locale: locale)
                                  : l.fareRange(Fmt.npr(b.fareEstimate!.low, locale: locale), Fmt.npr(b.fareEstimate!.high, locale: locale)),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (b.status.isActive) ...[
                  OutlinedButton.icon(
                    onPressed: () => _share(b),
                    icon: const Icon(Icons.share_location),
                    label: Text(l.shareTrip),
                  ),
                  const SizedBox(height: 10),
                  if (b.isCritical) ...[const EmergencyCallCard(compact: true), const SizedBox(height: 10)],
                  if (b.status.patientCanCancel)
                    TextButton.icon(
                      key: const Key('cancel-booking'),
                      style: TextButton.styleFrom(foregroundColor: AppColors.redDark),
                      onPressed: () => _cancel(b),
                      icon: const Icon(Icons.close),
                      label: Text(l.cancelRequest),
                    ),
                ],
                if (b.status == BookingStatus.completed && !b.rated)
                  FilledButton(onPressed: () => _rate(b), child: Text(l.rateTrip)),
                if (!b.status.isActive)
                  TextButton(
                    onPressed: () => context.push('${Routes.support}?bookingId=${b.id}'),
                    child: Text(l.reportProblem),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchingCard extends StatelessWidget {
  const _SearchingCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final radius = booking.searchRadiusKm;
    final ride = booking.isRide;
    return AppCard(
      color: ride ? AppColors.background : booking.condition.softColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(strokeWidth: 3, color: ride ? AppColors.navy : booking.condition.color),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(booking.status.labelFor(l, ride: ride), style: Theme.of(context).textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 10),
          if (radius != null) Text(l.searchingDetail(Fmt.km(radius))),
          const SizedBox(height: 4),
          Text(booking.isDelivery ? l.deliverySearchingNoneYet : ride ? l.rideSearchingNoneYet : l.searchingNoneYet, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
          if (booking.isCritical) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.redDark),
              onPressed: () => callNumber(context, AppConfig.ambulanceEmergencyNumber),
              icon: const Icon(Icons.call),
              label: Text(l.call102),
            ),
          ],
        ],
      ),
    );
  }
}

class _CancelledCard extends StatelessWidget {
  const _CancelledCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        color: booking.noDriverAvailable ? AppColors.redSoft : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.statusCancelled, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(booking.noDriverAvailable
                ? (booking.isDelivery ? l.noCourierFound : booking.isRide ? l.noRiderFound : l.noDriverFound)
                : (booking.cancelledBy == 'system' ? l.cancelledBySystem : '')),
            if (booking.noDriverAvailable && booking.isRide) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  final base = booking.isDelivery ? Routes.delivery : Routes.ride;
                  context.pushReplacement(
                    booking.rideVehicle == null ? base : '$base?vehicle=${booking.rideVehicle!.wire}',
                  );
                },
                icon: const Icon(Icons.refresh),
                label: Text(l.tryAgain),
              ),
            ],
            if (booking.noDriverAvailable && !booking.isRide) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => callNumber(context, AppConfig.ambulanceEmergencyNumber),
                icon: const Icon(Icons.call),
                label: Text(l.call102),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({required this.driver, this.etaMinutes, this.ride = false, this.delivery = false});
  final AssignedDriver driver;
  final int? etaMinutes;
  final bool ride;
  final bool delivery;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.redSoft,
                backgroundImage: driver.photoUrl != null ? NetworkImage(driver.photoUrl!) : null,
                child: driver.photoUrl == null ? const Icon(Icons.person, color: AppColors.red) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(delivery ? l.yourCourier : ride ? l.yourRider : l.yourDriver, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                    Text(driver.name, style: Theme.of(context).textTheme.titleMedium),
                    Row(
                      children: [
                        if (driver.rating != null && driver.rating! > 0) ...[
                          const Icon(Icons.star_rounded, size: 16, color: AppColors.medium),
                          Text(driver.rating!.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            [
                              driver.ambulanceRegistration,
                              if (ride) ...[driver.vehicleKind.label(l), ?driver.ambulanceModel]
                              else if (driver.ambulanceType != null) driver.ambulanceType!.label(l),
                            ].join(' · '),
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (etaMinutes != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  const Icon(Icons.schedule, size: 18, color: AppColors.navy),
                  const SizedBox(width: 8),
                  Text(l.etaApprox(etaMinutes!), style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('call-driver'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.navy),
            onPressed: () => callNumber(context, driver.phone),
            icon: const Icon(Icons.call),
            label: Text(l.callDriver),
          ),
        ],
      ),
    );
  }
}
