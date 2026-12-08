import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/booking_widgets.dart';
import '../../core/widgets/common.dart';
import '../../data/models/models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/booking_repository.dart';
import '../../routing/app_router.dart';

final driverHistoryProvider = StreamProvider.autoDispose<List<Booking>>((ref) {
  final uid = ref.watch(authUserProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(bookingRepositoryProvider).driverHistory(uid);
});

class DriverTripsScreen extends ConsumerWidget {
  const DriverTripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.trips)),
      body: ref.watch(driverHistoryProvider).when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(driverHistoryProvider)),
            data: (list) => list.isEmpty
                ? EmptyState(icon: Icons.route_outlined, message: l.noBookings)
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => BookingListTile(
                      booking: list[i],
                      onTap: () => context.push(
                        list[i].status.isActive ? Routes.driverTrip(list[i].id) : Routes.bookingDetails(list[i].id),
                      ),
                    ),
                  ),
          ),
    );
  }
}
