import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/common.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../session/session_providers.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(appUserProvider);
    final user = ref.watch(authUserProvider).value;
    final error = profile.hasError && !profile.isLoading ? profile.error : null;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AmbulinkLogo(size: 96),
                const SizedBox(height: 20),
                const AmbulinkWordmark(size: 32),
                const SizedBox(height: 6),
                Text(context.l10n.tagline, style: const TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: 40),
                if (error == null)
                  const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3))
                else ...[
                  ErrorView(
                    error: error,
                    onRetry: () async {
                      if (user != null) {
                        await user.getIdToken(true);
                        await ref.read(userRepositoryProvider).ensureUserDoc(
                              user,
                              language: ref.read(localeProvider).languageCode,
                            );
                      }
                      ref.invalidate(appUserProvider);
                    },
                  ),
                  TextButton(
                    onPressed: () => ref.read(authRepositoryProvider).signOut(),
                    child: Text(context.l10n.signOut),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
