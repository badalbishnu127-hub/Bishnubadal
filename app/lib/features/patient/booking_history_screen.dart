import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/booking_widgets.dart';
import '../../core/widgets/common.dart';
import '../../data/models/models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/booking_repository.dart';
import '../../routing/app_router.dart';

final patientHistoryProvider = StreamProvider.autoDispose<List<Booking>>((ref) {
  final uid = ref.watch(authUserProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(bookingRepositoryProvider).patientHistory(uid);
});

class BookingHistoryScreen extends ConsumerWidget {
  const BookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(patientHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.bookingHistory)),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(patientHistoryProvider)),
        data: (list) => list.isEmpty
            ? EmptyState(icon: Icons.history, message: l.noBookings)
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final b = list[i];
                  return BookingListTile(
                    booking: b,
                    onTap: () => context.push(b.status.isActive ? Routes.tracking(b.id) : Routes.bookingDetails(b.id)),
                  );
                },
              ),
      ),
    );
  }
}
