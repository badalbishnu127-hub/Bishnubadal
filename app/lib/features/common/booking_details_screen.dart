import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/booking_widgets.dart';
import '../../core/widgets/common.dart';
import '../../routing/app_router.dart';
import '../session/session_providers.dart';

/// Read-only details of a past booking (patients and drivers).
class BookingDetailsScreen extends ConsumerWidget {
  const BookingDetailsScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = ref.watch(localeProvider).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l.tripDetails)),
      body: ref.watch(bookingProvider(bookingId)).when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(error: e),
            data: (b) {
              if (b == null) return EmptyState(icon: Icons.search_off, message: l.somethingWentWrong);
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(children: [ServiceBadge(b), const SizedBox(width: 8), StatusChip(b.status, ride: b.isRide, delivery: b.isDelivery)]),
                  const SizedBox(height: 14),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InfoRow(icon: Icons.schedule, label: l.requestedAt, value: Fmt.dateTime(b.createdAt, locale: locale)),
                        CaseSummary(booking: b),
                        const SizedBox(height: 10),
                        PlaceTile(icon: Icons.my_location, color: AppColors.red, label: l.pickup, place: b.pickup),
                        const SizedBox(height: 10),
                        PlaceTile(
                          icon: b.isRide ? Icons.place : Icons.local_hospital,
                          color: AppColors.navy,
                          label: b.isRide ? l.dropLocation : l.destination,
                          place: b.destination,
                        ),
                        if (b.driver != null) ...[
                          const Divider(height: 24),
                          InfoRow(icon: Icons.person, label: l.yourDriver, value: b.driver!.name),
                          InfoRow(icon: Icons.airport_shuttle, label: l.vehicle, value: b.driver!.ambulanceRegistration),
                        ],
                        const Divider(height: 24),
                        InfoRow(
                          icon: Icons.payments_outlined,
                          label: l.fare,
                          value: b.paymentStatus == 'collected' && b.paymentAmount != null
                              ? l.paid('Rs ${Fmt.npr(b.paymentAmount!, locale: locale)}')
                              : (b.fareEstimate == null
                                  ? '—'
                                  : b.isRide
                                      ? 'Rs ${Fmt.npr(b.fareEstimate!.amount, locale: locale)}'
                                      : l.fareRange(Fmt.npr(b.fareEstimate!.low, locale: locale), Fmt.npr(b.fareEstimate!.high, locale: locale))),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (b.status.hasDriver) AppCard(child: StatusTimeline(booking: b)),
                  if (b.status == BookingStatus.cancelled)
                    AppCard(child: Text('${l.statusCancelled}${b.noDriverAvailable ? ' — ${l.noDriverFound}' : ''}')),
                  const SizedBox(height: 14),
                  TextButton(
                    onPressed: () => context.push('${Routes.support}?bookingId=${b.id}'),
                    child: Text(l.reportProblem),
                  ),
                ],
              );
            },
          ),
    );
  }
}
