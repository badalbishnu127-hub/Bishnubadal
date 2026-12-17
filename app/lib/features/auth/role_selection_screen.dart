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
  // Everyone starts in Patient mode; Driver mode is one tap away on the home screen.
  final UserRole _role = UserRole.patient;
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
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(authUserProvider).value;
    if (user == null) return;
    await guarded(context, () => ref.read(userRepositoryProvider).chooseRole(user, _role, displayName: _name.text));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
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
              Text(l.yourNameTitle, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 20),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l.fullName),
                validator: (v) => Validators.requiredText(v, min: 2, max: 80, message: l.required),
              ),
              const SizedBox(height: 20),
              Text(l.modeSwitchHint, style: const TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 20),
              BusyButton(
                key: const Key('role-continue'),
                label: l.continueLabel,
                onPressed: _continue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
