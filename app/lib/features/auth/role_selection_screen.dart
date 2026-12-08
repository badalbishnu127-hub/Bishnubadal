import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/common.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../session/session_providers.dart';

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  UserRole? _role;
  final _name = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _name.text = ref.read(appUserProvider).value?.displayName ?? ref.read(authUserProvider).value?.displayName ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_role == null || !_formKey.currentState!.validate()) return;
    final user = ref.read(authUserProvider).value;
    if (user == null) return;
    await guarded(context, () => ref.read(userRepositoryProvider).chooseRole(user, _role!, displayName: _name.text));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget option(UserRole role, IconData icon, String title, String desc) {
      final selected = _role == role;
      return InkWell(
        key: Key('role-${role.wire}'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => setState(() => _role = role),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: selected ? AppColors.redSoft : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? AppColors.red : AppColors.border, width: selected ? 2 : 1),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: selected ? AppColors.red : AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: selected ? Colors.white : AppColors.navy, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(desc, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const AmbulinkWordmark(size: 20),
        actions: [TextButton(onPressed: () => ref.read(authRepositoryProvider).signOut(), child: Text(l.signOut))],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(l.chooseRoleTitle, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 20),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l.fullName),
                validator: (v) => Validators.requiredText(v, min: 2, max: 80, message: l.required),
              ),
              const SizedBox(height: 20),
              option(UserRole.patient, Icons.personal_injury_outlined, l.rolePatient, l.rolePatientDesc),
              const SizedBox(height: 12),
              option(UserRole.driver, Icons.airport_shuttle, l.roleDriver, l.roleDriverDesc),
              const SizedBox(height: 16),
              Text(l.roleIsPermanent, style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
              const SizedBox(height: 20),
              BusyButton(
                key: const Key('role-continue'),
                label: l.continueLabel,
                onPressed: _role == null ? null : _continue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
