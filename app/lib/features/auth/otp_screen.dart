import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/common.dart';
import '../../data/repositories/auth_repository.dart';

class OtpArgs {
  const OtpArgs({required this.phone, required this.verificationId, this.resendToken, this.link = false});
  final String phone;
  final String verificationId;
  final int? resendToken;
  final bool link;
}

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.args});
  final OtpArgs args;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _ctrl = TextEditingController();
  late String _verificationId = widget.args.verificationId;
  late int? _resendToken = widget.args.resendToken;
  Timer? _timer;
  int _seconds = 45;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_seconds <= 1) t.cancel();
      setState(() => _seconds = _seconds > 0 ? _seconds - 1 : 0);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final l = context.l10n;
    if (!Validators.isValidOtp(_ctrl.text)) {
      showSnack(context, l.invalidOtp, error: true);
      return;
    }
    await guarded(context, () async {
      await ref.read(authRepositoryProvider).confirmOtp(_verificationId, _ctrl.text, link: widget.args.link);
      // The router redirects once the auth state updates.
    });
  }

  Future<void> _resend() async {
    await guarded(context, () async {
      final r = await ref
          .read(authRepositoryProvider)
          .startPhoneVerification(widget.args.phone, link: widget.args.link, resendToken: _resendToken);
      if (r is CodeSent) {
        _verificationId = r.verificationId;
        _resendToken = r.resendToken;
      }
      _startTimer();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            Text(l.otpTitle, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(l.otpSubtitle(widget.args.phone), style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 28),
            TextField(
              key: const Key('otp-field'),
              controller: _ctrl,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              textAlign: TextAlign.center,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(fontSize: 28, letterSpacing: 12, fontWeight: FontWeight.w700),
              decoration: InputDecoration(hintText: '••••••', counterText: '', labelText: l.otpHint),
              onChanged: (v) {
                if (v.length == 6) _verify();
              },
            ),
            const SizedBox(height: 20),
            BusyButton(key: const Key('verify-otp'), label: l.verify, onPressed: _verify),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(onPressed: () => Navigator.of(context).maybePop(), child: Text(l.changeNumber)),
                TextButton(
                  onPressed: _seconds > 0 ? null : _resend,
                  child: Text(_seconds > 0 ? l.resendIn(_seconds) : l.resendCode),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
