import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/common.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routing/app_router.dart';
import 'otp_screen.dart';

/// Mobile number field + "Send code" button. Used for sign-in and for linking
/// a phone to a Google account.
class PhoneForm extends ConsumerStatefulWidget {
  const PhoneForm({super.key, required this.link});
  final bool link;

  @override
  ConsumerState<PhoneForm> createState() => _PhoneFormState();
}

class _PhoneFormState extends ConsumerState<PhoneForm> {
  final _ctrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    final phone = Validators.normalizePhone(_ctrl.text)!;
    final repo = ref.read(authRepositoryProvider);
    await guarded(context, () async {
      final result = await repo.startPhoneVerification(phone, link: widget.link);
      if (!mounted) return;
      if (result is CodeSent) {
        context.push(
          Routes.otp,
          extra: OtpArgs(
            phone: phone,
            verificationId: result.verificationId,
            resendToken: result.resendToken,
            link: widget.link,
          ),
        );
      }
      // AutoVerified: the router redirects automatically once the user changes.
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const Key('phone-field'),
            controller: _ctrl,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')), LengthLimitingTextInputFormatter(16)],
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 1),
            decoration: InputDecoration(
              labelText: l.mobileNumber,
              hintText: l.mobileHint,
              prefixIcon: const Padding(
                padding: EdgeInsets.only(left: 16, right: 8),
                child: Text('🇳🇵  ${AppConfig.defaultDialCode}',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            ),
            validator: (v) => Validators.normalizePhone(v ?? '') == null ? l.invalidPhone : null,
            onFieldSubmitted: (_) => _send(),
          ),
          const SizedBox(height: 16),
          BusyButton(key: const Key('send-otp'), label: l.sendOtp, onPressed: _send),
        ],
      ),
    );
  }
}
