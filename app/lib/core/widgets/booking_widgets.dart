import 'package:material_ui/material_ui.dart';

import '../../data/models/models.dart';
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

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final BookingStatus status;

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
      child: Text(status.label(context.l10n), style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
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
    final steps = BookingStatus.timeline;
    final currentIdx = steps.indexOf(current);
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _TimelineRow(
            label: steps[i].label(l),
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
              ConditionBadge(booking.condition),
              const SizedBox(width: 8),
              StatusChip(booking.status),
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
              icon: Icons.local_hospital,
              color: AppColors.navy,
              label: context.l10n.destination,
              place: booking.destination,
            ),
          ],
        ],
      ),
    );
  }
}
