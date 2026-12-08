import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/failure.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/common.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routing/app_router.dart';
import 'phone_form.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            const AmbulinkLogo(size: 56),
            const SizedBox(height: 20),
            Text(l.loginTitle, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(l.loginSubtitle, style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 28),
            const PhoneForm(link: false),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(l.orDivider, style: const TextStyle(color: AppColors.textMuted)),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 24),
            BusyButton(
              key: const Key('google-sign-in'),
              outlined: true,
              icon: Icons.account_circle_outlined,
              label: l.continueWithGoogle,
              onPressed: () async {
                try {
                  await ref.read(authRepositoryProvider).signInWithGoogle();
                } on AppFailure catch (e) {
                  if (e.code != 'cancelled' && context.mounted) showSnack(context, e.message, error: true);
                }
              },
            ),
            const SizedBox(height: 10),
            Text(l.googleNeedsPhone, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
            const SizedBox(height: 20),
            Center(
              child: TextButton(
                onPressed: () => context.push(Routes.recovery),
                child: Text(l.troubleSigningIn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
