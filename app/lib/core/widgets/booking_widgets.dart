import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/models.dart';
import '../../data/repositories/user_repository.dart';
import '../config/app_config.dart';
import '../constants/enums.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'actions.dart';
import 'common.dart';

/// Three large colour-coded options: Normal (green), Medium (orange), Critical (red).
class ConditionSelector extends StatelessWidget {
  const ConditionSelector({super.key, required this.value, required this.onChanged});
  final PatientCondition value;
  final ValueChanged<PatientCondition> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        for (final c in PatientCondition.values) ...[
          Semantics(
            selected: c == value,
            button: true,
            label: '${c.label(l)}. ${c.description(l)}',
            child: InkWell(
              key: Key('condition-${c.wire}'),
              borderRadius: BorderRadius.circular(16),
              onTap: () => onChanged(c),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: c == value ? c.softColor : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c == value ? c.color : AppColors.border, width: c == value ? 2 : 1),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: c.color, borderRadius: BorderRadius.circular(12)),
                      child: Icon(c.icon, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.label(l).toUpperCase(),
                            style: TextStyle(fontWeight: FontWeight.w800, color: c.color, letterSpacing: 0.6),
                          ),
                          Text(c.description(l), style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                    Icon(
                      c == value ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: c == value ? c.color : AppColors.border,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class ConditionBadge extends StatelessWidget {
  const ConditionBadge(this.condition, {super.key});
  final PatientCondition condition;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: condition.color, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(condition.icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            condition.label(context.l10n).toUpperCase(),
            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }
}

/// Medical vs Accident, side by side.
class CaseTypeSelector extends StatelessWidget {
  const CaseTypeSelector({super.key, required this.value, required this.onChanged});
  final CaseType value;
  final ValueChanged<CaseType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final c in CaseType.values) ...[
          if (c != CaseType.values.first) const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              selected: c == value,
              button: true,
              label: '${c.label(l)}. ${c.description(l)}',
              child: InkWell(
                key: Key('case-${c.wire}'),
                borderRadius: BorderRadius.circular(16),
                onTap: () => onChanged(c),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c == value ? AppColors.redSoft : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c == value ? AppColors.red : AppColors.border, width: c == value ? 2 : 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(c.icon, color: c == value ? AppColors.red : AppColors.navy, size: 28),
                      const SizedBox(height: 6),
                      Text(c.label(l), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
                      Text(c.description(l), style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// How many people are injured (accidents only). The last chip means "this many or more".
class InjuredCountSelector extends StatelessWidget {
  const InjuredCountSelector({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  static const options = [1, 2, 3, 4, 5];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final n in options)
          ChoiceChip(
            key: Key('injured-$n'),
            label: Text(n == options.last ? '$n+' : '$n'),
            selected: value == n,
            selectedColor: AppColors.navy,
            labelStyle: TextStyle(color: value == n ? Colors.white : AppColors.navy, fontWeight: FontWeight.w700),
            showCheckmark: false,
            onSelected: (_) => onChanged(n),
          ),
      ],
    );
  }
}

/// Who needs the ambulance: me, someone I know, or a stranger at the scene.
class RequesterSelector extends StatelessWidget {
  const RequesterSelector({super.key, required this.value, required this.onChanged});
  final RequesterRelation value;
  final ValueChanged<RequesterRelation> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        for (final r in RequesterRelation.values) ...[
          Semantics(
            selected: r == value,
            button: true,
            label: '${r.label(l)}. ${r.description(l)}',
            child: InkWell(
              key: Key('requester-${r.wire}'),
              borderRadius: BorderRadius.circular(14),
              onTap: () => onChanged(r),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: r == value ? AppColors.red : AppColors.border, width: r == value ? 2 : 1),
                ),
                child: Row(
                  children: [
                    Icon(r.icon, color: r == value ? AppColors.red : AppColors.navy),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.label(l), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
                          Text(r.description(l), style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                    Icon(
                      r == value ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: r == value ? AppColors.red : AppColors.border,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

/// One line for drivers/admins: "Accident · 2 injured · Requested by a bystander".
class CaseSummary extends StatelessWidget {
  const CaseSummary({super.key, required this.booking, this.showRequesterContact = false});
  final Booking booking;
  final bool showRequesterContact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final b = booking;
    if (b.isDelivery) return DeliverySummary(booking: b, showReceiver: showRequesterContact);
    if (b.isRide) {
      final v = b.rideVehicle;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(v?.icon ?? Icons.two_wheeler, size: 18, color: AppColors.navy),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              [
                l.rideRequest(v?.label(l) ?? ''),
                if (b.seats > 1) l.passengersCount(b.seats),
                if (b.requestedForOther) '${l.passenger}: ${b.patientName} · ${b.patientPhone}',
                if (b.requestedForOther && showRequesterContact) l.bookedBy('${b.requesterName ?? ''} ${b.requesterPhone ?? ''}'.trim()),
                if (b.fareEstimate != null) 'Rs ${b.fareEstimate!.amount.round()}',
              ].join(' · '),
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy),
            ),
          ),
        ],
      );
    }
    final parts = <String>[
      b.caseType.label(l),
      if (b.isAccident) l.injuredPeople(b.injuredCount),
      if (b.requestedForOther) l.requestedBy(b.requesterRelation.label(l)),
    ];
    final contact = [b.requesterName, b.requesterPhone].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(b.caseType.icon, size: 18, color: b.isAccident ? AppColors.red : AppColors.navy),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(parts.join(' · '), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
              if (showRequesterContact && b.requestedForOther && contact.isNotEmpty)
                Text('${l.requesterLabel}: $contact', style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Condition badge for an ambulance request, vehicle badge for a ride.
class ServiceBadge extends StatelessWidget {
  const ServiceBadge(this.booking, {super.key});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    if (!booking.isRide) return ConditionBadge(booking.condition);
    final v = booking.rideVehicle;
    final delivery = booking.isDelivery;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(delivery ? Icons.inventory_2_outlined : (v?.icon ?? Icons.two_wheeler), size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            (delivery ? '${context.l10n.serviceDelivery} · ${v?.label(context.l10n) ?? ''}' : (v?.label(context.l10n) ?? '')).toUpperCase(),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// Parcel, size, receiver and who pays, for a delivery booking.
class DeliverySummary extends StatelessWidget {
  const DeliverySummary({super.key, required this.booking, this.showReceiver = false});
  final Booking booking;
  final bool showReceiver;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final b = booking;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.inventory_2_outlined, size: 18, color: AppColors.navy),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                [
                  if (b.itemDescription.isNotEmpty) b.itemDescription,
                  if (b.itemValue != null) '${l.itemValue}: Rs ${b.itemValue!.round()}',
                  b.packageSize.label(l),
                  b.rideVehicle?.label(l) ?? '',
                  if (b.fareEstimate != null) 'Rs ${b.fareEstimate!.amount.round()}',
                ].where((s) => s.isNotEmpty).join(' · '),
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 26),
          child: Text(
            '${l.sender}: ${b.senderName ?? b.patientName} · ${b.senderPhone ?? b.patientPhone}',
            style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 26),
          child: Text(
            '${l.receiver}: ${b.receiverName ?? ''}${b.receiverPhone != null ? ' · ${b.receiverPhone}' : ''}'
            ' · ${b.payer == DeliveryPayer.sender ? l.senderPays : l.payerReceiver}',
            style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
          ),
        ),
        if (showReceiver && b.receiverPhone != null)
          Padding(
            padding: const EdgeInsets.only(left: 18),
            child: TextButton.icon(
              onPressed: () => callNumber(context, b.receiverPhone!),
              icon: const Icon(Icons.call, size: 18),
              label: Text(l.callReceiver),
            ),
          ),
      ],
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key, this.ride = false, this.delivery = false});
  final BookingStatus status;
  final bool ride;
  final bool delivery;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      BookingStatus.completed => AppColors.success,
      BookingStatus.cancelled => AppColors.textMuted,
      BookingStatus.searching => AppColors.warning,
      _ => AppColors.info,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(status.labelFor(context.l10n, ride: ride, delivery: delivery), style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}

/// Vertical progress for an accepted trip.
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final current = booking.status;
    final ride = booking.isRide;
    final delivery = booking.isDelivery;
    final steps = ride ? BookingStatus.rideTimeline : BookingStatus.timeline;
    final currentIdx = steps.indexOf(current);
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _TimelineRow(
            label: steps[i].labelFor(l, ride: ride, delivery: delivery),
            time: booking.timeOf(steps[i]),
            done: currentIdx >= i,
            active: currentIdx == i,
            last: i == steps.length - 1,
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.label, required this.time, required this.done, required this.active, required this.last});
  final String label;
  final DateTime? time;
  final bool done;
  final bool active;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final color = done ? AppColors.red : AppColors.border;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: active ? 16 : 12,
                  height: active ? 16 : 12,
                  margin: EdgeInsets.only(top: active ? 2 : 4),
                  decoration: BoxDecoration(
                    color: done ? color : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                ),
                if (!last) Expanded(child: Container(width: 2, color: color)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                        color: done ? AppColors.navy : AppColors.textMuted,
                      ),
                    ),
                  ),
                  if (time != null)
                    Text(
                      TimeOfDay.fromDateTime(time!.toLocal()).format(context),
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Prominent "Call 102" card shown on emergency-related screens.
class EmergencyCallCard extends StatelessWidget {
  const EmergencyCallCard({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppCard(
      color: AppColors.redSoft,
      padding: EdgeInsets.all(compact ? 12 : 16),
      child: Row(
        children: [
          const Icon(Icons.phone_in_talk, color: AppColors.red, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l.emergencyCallFirst,
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.redDark),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            key: const Key('call-102'),
            style: FilledButton.styleFrom(minimumSize: const Size(80, 44)),
            onPressed: () => callNumber(context, AppConfig.ambulanceEmergencyNumber),
            child: const Text('102'),
          ),
        ],
      ),
    );
  }
}

class PlaceTile extends StatelessWidget {
  const PlaceTile({super.key, required this.icon, required this.color, required this.label, required this.place});
  final IconData icon;
  final Color color;
  final String label;
  final Place? place;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
              Text(
                place?.displayName ?? context.l10n.noDestination,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class BookingListTile extends StatelessWidget {
  const BookingListTile({super.key, required this.booking, required this.onTap});
  final Booking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ServiceBadge(booking),
              const SizedBox(width: 8),
              StatusChip(booking.status, ride: booking.isRide, delivery: booking.isDelivery),
              const Spacer(),
              Text(Fmt.dateTime(booking.createdAt, locale: locale),
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
          const SizedBox(height: 12),
          PlaceTile(icon: Icons.my_location, color: AppColors.red, label: context.l10n.pickup, place: booking.pickup),
          if (booking.destination != null) ...[
            const SizedBox(height: 8),
            PlaceTile(
              icon: booking.isRide ? Icons.place : Icons.local_hospital,
              color: AppColors.navy,
              label: booking.isRide ? context.l10n.dropLocation : context.l10n.destination,
              place: booking.destination,
            ),
          ],
        ],
      ),
    );
  }
}

/// Patient mode ⇄ Driver mode switch shown at the top of both home screens.
class ModeSwitch extends ConsumerStatefulWidget {
  const ModeSwitch({super.key, required this.current});
  final UserRole current;

  @override
  ConsumerState<ModeSwitch> createState() => _ModeSwitchState();
}

class _ModeSwitchState extends ConsumerState<ModeSwitch> {
  bool _busy = false;

  Future<void> _switch(UserRole to) async {
    if (to == widget.current || _busy) return;
    setState(() => _busy = true);
    // The router moves to the right home screen as soon as the profile's role changes.
    await guarded(context, () => ref.read(userRepositoryProvider).switchMode(to));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget seg(UserRole r, IconData icon, String text) {
      final on = r == widget.current;
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          label: text,
          child: InkWell(
            key: Key('mode-${r.wire}'),
            borderRadius: BorderRadius.circular(999),
            onTap: _busy ? null : () => _switch(r),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: on ? AppColors.red : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 18, color: on ? Colors.white : AppColors.navy),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      text,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w700, color: on ? Colors.white : AppColors.navy),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          seg(UserRole.patient, Icons.personal_injury_outlined, l.patientMode),
          seg(UserRole.driver, Icons.airport_shuttle, l.driverMode),
        ],
      ),
    );
  }
}
