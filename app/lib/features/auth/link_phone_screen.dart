import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/repositories/auth_repository.dart';
import 'phone_form.dart';

/// Shown to users who signed in with Google but have no verified phone yet.
/// The app cannot be used until a phone number is verified and linked.
class LinkPhoneScreen extends ConsumerWidget {
  const LinkPhoneScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final user = ref.watch(authUserProvider).value;
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            child: Text(l.signOut),
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            const Icon(Icons.phonelink_lock, size: 56, color: AppColors.red),
            const SizedBox(height: 16),
            Text(l.linkPhoneTitle, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            if (user?.email != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Chip(avatar: const Icon(Icons.account_circle, size: 18), label: Text(user!.email!)),
              ),
            Text(l.linkPhoneBody, style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 28),
            const PhoneForm(link: true),
          ],
        ),
      ),
    );
  }
}
