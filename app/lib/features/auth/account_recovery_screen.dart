import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/common.dart';
import '../../data/repositories/user_repository.dart';

class AccountRecoveryScreen extends ConsumerStatefulWidget {
  const AccountRecoveryScreen({super.key});

  @override
  ConsumerState<AccountRecoveryScreen> createState() => _AccountRecoveryScreenState();
}

class _AccountRecoveryScreenState extends ConsumerState<AccountRecoveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _registered = TextEditingController();
  final _contact = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _details = TextEditingController();
  String? _reference;

  @override
  void dispose() {
    for (final c in [_registered, _contact, _name, _email, _details]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await guarded(context, () async {
      final ref0 = await ref.read(userRepositoryProvider).requestAccountRecovery(
            registeredPhone: Validators.normalizePhone(_registered.text)!,
            contactPhone: Validators.normalizePhone(_contact.text)!,
            fullName: _name.text.trim(),
            email: _email.text.trim(),
            details: _details.text.trim(),
          );
      setState(() => _reference = ref0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    String? phoneValidator(String? v) => Validators.normalizePhone(v ?? '') == null ? l.invalidPhone : null;
    return Scaffold(
      appBar: AppBar(title: Text(l.recoveryTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(l.recoveryIntro, style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 16),
            for (final (icon, text) in [
              (Icons.phone_android, l.recoveryLostGoogle),
              (Icons.account_circle_outlined, l.recoveryLostPhone),
              (Icons.support_agent, l.recoveryLostBoth),
            ]) ...[
              AppCard(child: Row(children: [Icon(icon, color: AppColors.red), const SizedBox(width: 12), Expanded(child: Text(text))])),
              const SizedBox(height: 10),
            ],
            if (AppConfig.supportPhone.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => callNumber(context, AppConfig.supportPhone),
                icon: const Icon(Icons.call),
                label: Text(l.callNumber(AppConfig.supportPhone)),
              ),
            const SizedBox(height: 16),
            if (_reference != null)
              AppCard(
                color: AppColors.normalSoft,
                child: Text(l.recoverySent(_reference!), style: const TextStyle(fontWeight: FontWeight.w600)),
              )
            else
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(controller: _registered, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l.registeredPhone), validator: phoneValidator),
                    const SizedBox(height: 12),
                    TextFormField(controller: _contact, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l.contactPhone), validator: phoneValidator),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _name,
                      decoration: InputDecoration(labelText: l.fullName),
                      validator: (v) => Validators.requiredText(v, min: 2, max: 80, message: l.required),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(labelText: l.emailOptional),
                      validator: (v) => (v ?? '').trim().isEmpty || Validators.isValidEmail(v!) ? null : l.email,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(controller: _details, maxLines: 3, maxLength: 1000, decoration: InputDecoration(labelText: l.details)),
                    const SizedBox(height: 8),
                    BusyButton(label: l.sendRequest, onPressed: _submit),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
