import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/common.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/driver_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/services/push_service.dart';
import '../../routing/app_router.dart';
import '../session/session_providers.dart';

const _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _bloodGroup;
  bool _loaded = false;
  bool _uploading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _changePhoto(String uid) async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 80);
    if (file == null || !mounted) return;
    setState(() => _uploading = true);
    await guarded(context, () async {
      final url = await ref.read(driverRepositoryProvider).uploadProfilePhoto(uid, File(file.path));
      await ref.read(userRepositoryProvider).updateProfile(uid, photoUrl: url);
    });
    if (mounted) setState(() => _uploading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final user = ref.watch(appUserProvider).value;
    final patient = ref.watch(patientProfileProvider).value;
    if (user == null) return const Scaffold(body: LoadingView());
    if (!_loaded) {
      _loaded = true;
      _name.text = user.displayName ?? '';
      _email.text = user.email ?? '';
      _bloodGroup = patient?.bloodGroup;
    }
    final isPatient = user.role == UserRole.patient;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.profile),
        actions: [IconButton(onPressed: () => context.push(Routes.settings), icon: const Icon(Icons.settings_outlined))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.redSoft,
                    backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
                    child: user.photoUrl == null ? const Icon(Icons.person, size: 48, color: AppColors.red) : null,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: IconButton.filled(
                      onPressed: _uploading ? null : () => _changePhoto(user.uid),
                      icon: _uploading
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.camera_alt, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            InfoRow(icon: Icons.phone_iphone, label: l.phone, value: user.phone, trailing: const Icon(Icons.verified, color: AppColors.success)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l.displayName),
              validator: (v) => Validators.requiredText(v, min: 2, max: 80, message: l.required),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: l.emailOptional),
              validator: (v) => (v ?? '').trim().isEmpty || Validators.isValidEmail(v!) ? null : l.email,
            ),
            if (isPatient) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _bloodGroup,
                decoration: InputDecoration(labelText: '${l.bloodGroup} (${l.optional})'),
                items: [for (final g in _bloodGroups) DropdownMenuItem(value: g, child: Text(g))],
                onChanged: (v) => setState(() => _bloodGroup = v),
              ),
            ],
            const SizedBox(height: 20),
            BusyButton(
              label: l.save,
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                final ok = await guarded(context, () async {
                  await ref.read(userRepositoryProvider).updateProfile(user.uid, displayName: _name.text, email: _email.text);
                  if (isPatient) await ref.read(userRepositoryProvider).updatePatientMedical(user.uid, bloodGroup: _bloodGroup);
                });
                if (ok && context.mounted) showSnack(context, l.profileSaved);
              },
            ),
            const SizedBox(height: 24),
            if (isPatient)
              ListTile(
                leading: const Icon(Icons.contacts_outlined),
                title: Text(l.emergencyContacts),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.contacts),
              ),
            if (!isPatient)
              ListTile(
                leading: const Icon(Icons.assignment_ind_outlined),
                title: Text(l.driverRegistration),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.driverRegister),
              ),
            ListTile(
              leading: const Icon(Icons.support_agent),
              title: Text(l.support),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.support),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.redDark),
              title: Text(l.signOut, style: const TextStyle(color: AppColors.redDark)),
              onTap: () => signOutFlow(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever_outlined, color: AppColors.redDark),
              title: Text(l.deleteAccount, style: const TextStyle(color: AppColors.redDark)),
              onTap: () => deleteAccountFlow(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

/// Signs out after confirming; refuses while a driver is online with an active trip.
Future<void> signOutFlow(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  if (!await confirmDialog(context, title: l.signOut, body: l.signOutConfirm, confirmLabel: l.signOut)) return;
  final user = ref.read(appUserProvider).value;
  if (user?.role == UserRole.driver) {
    final presence = ref.read(driverPresenceProvider).value;
    if (presence?.online == true) {
      if (!context.mounted) return;
      final ok = await guarded(context, () => ref.read(driverRepositoryProvider).setAvailability(online: false));
      if (!ok) return;
    }
  }
  if (user != null) await ref.read(pushServiceProvider).unregisterUser(user.uid);
  await ref.read(authRepositoryProvider).signOut();
}

/// Deletes the account after a clear warning, then signs out locally.
Future<void> deleteAccountFlow(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final yes = await confirmDialog(
    context,
    title: l.deleteAccount,
    body: l.deleteAccountConfirm,
    confirmLabel: l.deleteAccount,
    destructive: true,
  );
  if (!yes || !context.mounted) return;
  final user = ref.read(appUserProvider).value;
  final ok = await guarded(context, () => ref.read(userRepositoryProvider).deleteAccount());
  if (!ok) return;
  if (context.mounted) showSnack(context, l.accountDeleted);
  if (user != null) {
    try {
      await ref.read(pushServiceProvider).unregisterUser(user.uid);
    } catch (_) {
      // The user document is already gone; nothing left to unregister.
    }
  }
  await ref.read(authRepositoryProvider).signOut();
}
