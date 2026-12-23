import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/booking_widgets.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/map_view.dart';
import '../../data/models/models.dart';
import '../../data/repositories/booking_repository.dart';
import '../../data/repositories/driver_repository.dart';
import '../../routing/app_router.dart';
import '../session/session_providers.dart';
import 'driver_location_controller.dart';

/// Patient's live location, readable only by the assigned driver.
final patientLiveLocationProvider = StreamProvider.autoDispose.family<LiveLocation?, String>(
  (ref, bookingId) => ref.watch(bookingRepositoryProvider).watchPatientLocation(bookingId),
);

class DriverTripScreen extends ConsumerWidget {
  const DriverTripScreen({super.key, required this.bookingId});
  final String bookingId;

  Future<void> _advance(BuildContext context, WidgetRef ref, Booking b) async {
    final next = b.status.nextStepFor(ride: b.isRide);
    if (next == null) return;
    final l = context.l10n;
    if (next == BookingStatus.completed) {
      final ok = await confirmDialog(context, title: l.markCompleted, body: l.tripDetails, confirmLabel: l.markCompleted);
      if (!ok || !context.mounted) return;
    }
    final done = await guarded(context, () => ref.read(driverRepositoryProvider).updateTripStatus(b.id, next));
    if (done) HapticFeedback.mediumImpact();
    if (done && next == BookingStatus.completed && context.mounted) await _collectCash(context, ref, b);
  }

  Future<void> _collectCash(BuildContext context, WidgetRef ref, Booking b) async {
    final l = context.l10n;
    final ctrl = TextEditingController(text: b.fareEstimate?.amount.round().toString() ?? '');
    final formKey = GlobalKey<FormState>();
    final amount = await showDialog<double>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(l.cashCollection),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            decoration: InputDecoration(labelText: l.amountReceived, prefixText: 'Rs '),
            validator: (v) {
              final n = double.tryParse(v ?? '');
              return n == null || n < 0 || n > 1000000 ? l.required : null;
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, double.parse(ctrl.text));
            },
            child: Text(l.recordPayment),
          ),
        ],
      ),
    );
    if (amount == null || !context.mounted) return;
    await guarded(context, () => ref.read(driverRepositoryProvider).confirmCashPayment(b.id, amount));
  }

  Future<void> _withdraw(BuildContext context, WidgetRef ref, Booking b) async {
    final l = context.l10n;
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.withdraw),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.withdrawConfirm),
            const SizedBox(height: 12),
            TextField(controller: reason, maxLength: 300, decoration: InputDecoration(labelText: l.withdrawReason)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(96, 44), backgroundColor: AppColors.redDark),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.confirm),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final done = await guarded(context, () => ref.read(driverRepositoryProvider).withdraw(b.id, reason.text.trim()));
    if (done && context.mounted) context.go(Routes.driverHome);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(bookingProvider(bookingId));
    return async.when(
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorView(error: e)),
      data: (b) {
        if (b == null) return Scaffold(appBar: AppBar(), body: EmptyState(icon: Icons.search_off, message: l.requestTaken));
        final locale = ref.watch(localeProvider).languageCode;
        final beforePickup = b.status.index < BookingStatus.pickedUp.index;
        final patientLoc = b.status.isActive && beforePickup ? ref.watch(patientLiveLocationProvider(b.id)).value : null;
        final me = ref.watch(driverLocationControllerProvider).lastFix;
        final target = beforePickup ? (patientLoc != null ? Place(lat: patientLoc.lat, lng: patientLoc.lng) : b.pickup) : b.destination;
        final next = b.status.nextStepFor(ride: b.isRide);

        final pins = <MapPin>[
          MapPin(id: 'pickup', lat: b.pickup.lat, lng: b.pickup.lng, kind: PinKind.pickup, title: l.pickup),
          if (patientLoc != null)
            MapPin(id: 'patient', lat: patientLoc.lat, lng: patientLoc.lng, kind: PinKind.patient, title: l.patientLocationLive),
          if (b.destination != null)
            MapPin(id: 'dest', lat: b.destination!.lat, lng: b.destination!.lng, kind: PinKind.destination, title: l.destination),
          if (me != null) MapPin(id: 'me', lat: me.latitude, lng: me.longitude, kind: PinKind.ambulance, rotation: me.heading),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Row(children: [
              Expanded(child: Text(b.status.labelFor(l, ride: b.isRide))),
              if (b.isRide)
                Chip(avatar: Icon(b.rideVehicle?.icon ?? Icons.two_wheeler, size: 18), label: Text(b.rideVehicle?.label(l) ?? ''))
              else
                ConditionBadge(b.condition),
            ]),
          ),
          body: Column(
            children: [
              const OfflineBanner(),
              SizedBox(height: MediaQuery.sizeOf(context).height * 0.36, child: MapView(pins: pins, showMyLocation: true)),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    if (b.status == BookingStatus.cancelled)
                      AppCard(color: AppColors.redSoft, child: Text('${l.statusCancelled}. ${l.requestTaken}')),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: b.isRide ? AppColors.background : AppColors.redSoft,
                                child: Icon(b.isRide ? Icons.person : Icons.personal_injury, color: b.isRide ? AppColors.navy : AppColors.red),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(b.patientName, style: Theme.of(context).textTheme.titleMedium),
                                    Text(b.patientPhone, style: const TextStyle(color: AppColors.textMuted)),
                                  ],
                                ),
                              ),
                              if (b.status.isActive)
                                IconButton.filled(
                                  key: const Key('call-patient'),
                                  style: IconButton.styleFrom(backgroundColor: AppColors.navy),
                                  tooltip: l.callPatient,
                                  onPressed: () => callNumber(context, b.patientPhone),
                                  icon: const Icon(Icons.call, color: Colors.white),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          CaseSummary(booking: b, showRequesterContact: true),
                          if (b.notes.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text('${l.patientNotes}: ${b.notes}', style: const TextStyle(fontStyle: FontStyle.italic)),
                          ],
                          const Divider(height: 24),
                          PlaceTile(icon: Icons.my_location, color: AppColors.red, label: l.pickup, place: b.pickup),
                          if (patientLoc != null)
                            Padding(
                              padding: const EdgeInsets.only(left: 32, top: 4),
                              child: Text('● ${l.patientLocationLive}', style: const TextStyle(color: Color(0xFF7B3FE4), fontSize: 12.5)),
                            ),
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
                                  ? l.paid('Rs ${Fmt.npr(b.paymentAmount!, locale: locale)}')
                                  : b.isRide
                                      ? 'Rs ${Fmt.npr(b.fareEstimate!.amount, locale: locale)}'
                                      : l.fareRange(Fmt.npr(b.fareEstimate!.low, locale: locale), Fmt.npr(b.fareEstimate!.high, locale: locale)),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (b.status.isActive && target != null)
                      OutlinedButton.icon(
                        onPressed: () => openNavigation(target.lat, target.lng),
                        icon: const Icon(Icons.navigation_outlined),
                        label: Text(beforePickup ? l.navigateToPickup : l.navigateToDestination),
                      ),
                    if (b.status.isActive && target == null)
                      Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l.noDestination, textAlign: TextAlign.center)),
                    const SizedBox(height: 10),
                    if (next != null)
                      BusyButton(
                        key: const Key('advance-status'),
                        label: next.driverActionFor(l, ride: b.isRide),
                        icon: Icons.arrow_forward,
                        color: next == BookingStatus.completed ? AppColors.success : AppColors.red,
                        onPressed: () => _advance(context, ref, b),
                      ),
                    if (b.status == BookingStatus.pickedUp && !b.isRide) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () async {
                          final ok = await confirmDialog(context, title: l.markCompleted, body: l.tripDetails);
                          if (!ok || !context.mounted) return;
                          final done = await guarded(
                            context,
                            () => ref.read(driverRepositoryProvider).updateTripStatus(b.id, BookingStatus.completed),
                          );
                          if (done && context.mounted) await _collectCash(context, ref, b);
                        },
                        child: Text(l.markCompleted),
                      ),
                    ],
                    if (b.status == BookingStatus.completed && b.paymentStatus != 'collected')
                      FilledButton.icon(
                        onPressed: () => _collectCash(context, ref, b),
                        icon: const Icon(Icons.payments),
                        label: Text(l.recordPayment),
                      ),
                    const SizedBox(height: 14),
                    if (b.status.hasDriver) AppCard(child: StatusTimeline(booking: b)),
                    if (b.status.driverCanWithdraw) ...[
                      const SizedBox(height: 10),
                      TextButton.icon(
                        style: TextButton.styleFrom(foregroundColor: AppColors.redDark),
                        onPressed: () => _withdraw(context, ref, b),
                        icon: const Icon(Icons.report_problem_outlined),
                        label: Text(l.withdraw),
                      ),
                    ],
                    if (!b.status.isActive)
                      TextButton(onPressed: () => context.go(Routes.driverHome), child: Text(l.home)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
