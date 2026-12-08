import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/common.dart';
import '../../data/repositories/auth_repository.dart';

class SuspendedScreen extends ConsumerWidget {
  const SuspendedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.block, size: 64, color: AppColors.red),
              const SizedBox(height: 16),
              Text(l.accountSuspended, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(l.accountSuspendedBody, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 24),
              if (AppConfig.supportPhone.isNotEmpty)
                OutlinedButton(
                  onPressed: () => callNumber(context, AppConfig.supportPhone),
                  child: Text(l.callNumber(AppConfig.supportPhone)),
                ),
              const SizedBox(height: 8),
              FilledButton(onPressed: () => ref.read(authRepositoryProvider).signOut(), child: Text(l.signOut)),
            ],
          ),
        ),
      ),
    );
  }
}
