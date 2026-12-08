import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../data/repositories/user_repository.dart';
import '../../routing/app_router.dart';
import '../session/session_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = ref.watch(localeProvider).languageCode;
    final role = ref.watch(appUserProvider).value?.role;
    return Scaffold(
      appBar: AppBar(title: Text(l.notifications)),
      body: ref.watch(notificationsProvider).when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(error: e),
            data: (list) => list.isEmpty
                ? EmptyState(icon: Icons.notifications_none, message: l.noNotifications)
                : ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (_, i) {
                      final n = list[i];
                      return ListTile(
                        tileColor: n.read ? null : AppColors.redSoft.withValues(alpha: 0.5),
                        leading: Icon(
                          n.type == 'booking_offer' ? Icons.emergency : (n.type == 'verification' ? Icons.verified_user : Icons.notifications),
                          color: AppColors.red,
                        ),
                        title: Text(n.title, style: TextStyle(fontWeight: n.read ? FontWeight.w500 : FontWeight.w800)),
                        subtitle: Text('${n.body}\n${Fmt.dateTime(n.createdAt, locale: locale)}'),
                        isThreeLine: true,
                        onTap: () {
                          if (!n.read) ref.read(userRepositoryProvider).markNotificationRead(n.id).ignore();
                          final id = n.bookingId;
                          if (id == null) return;
                          if (role == UserRole.driver) {
                            context.push(n.type == 'booking_offer' ? Routes.driverHome : Routes.bookingDetails(id));
                          } else {
                            context.push(Routes.tracking(id));
                          }
                        },
                      );
                    },
                  ),
          ),
    );
  }
}
