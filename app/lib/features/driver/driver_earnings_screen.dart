import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../session/session_providers.dart';
import 'driver_trips_screen.dart';

/// Cash recorded by the driver per completed trip (no online payments yet).
class DriverEarningsScreen extends ConsumerWidget {
  const DriverEarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = ref.watch(localeProvider).languageCode;
    final driver = ref.watch(driverProfileProvider).value;
    final trips = ref.watch(driverHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.earnings)),
      body: trips.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e),
        data: (list) {
          final completed = list.where((b) => b.status == BookingStatus.completed).toList();
          final now = DateTime.now();
          double sumSince(DateTime since) => completed
              .where((b) => b.paymentStatus == 'collected' && (b.createdAt?.isAfter(since) ?? false))
              .fold(0.0, (s, b) => s + (b.paymentAmount ?? 0));
          final today = sumSince(DateTime(now.year, now.month, now.day));
          final month = sumSince(DateTime(now.year, now.month));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                color: AppColors.navy,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.cashCollected, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 6),
                    Text(
                      'Rs ${Fmt.npr(driver?.totalCashCollected ?? 0, locale: locale)}',
                      style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text('${l.completedTrips}: ${driver?.completedTrips ?? completed.length}', style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: StatTile(label: l.earningsToday, value: 'Rs ${Fmt.npr(today, locale: locale)}', icon: Icons.today)),
                  const SizedBox(width: 10),
                  Expanded(child: StatTile(label: l.earningsMonth, value: 'Rs ${Fmt.npr(month, locale: locale)}', icon: Icons.calendar_month)),
                ],
              ),
              const SizedBox(height: 16),
              SectionTitle(l.trips),
              if (completed.isEmpty) EmptyState(icon: Icons.payments_outlined, message: l.noBookings),
              for (final b in completed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      title: Text(b.destination?.displayName ?? b.pickup.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(Fmt.dateTime(b.createdAt, locale: locale)),
                      trailing: Text(
                        b.paymentStatus == 'collected' && b.paymentAmount != null ? 'Rs ${Fmt.npr(b.paymentAmount!, locale: locale)}' : '—',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
