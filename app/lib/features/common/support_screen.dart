import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/booking_widgets.dart';
import '../../core/widgets/common.dart';
import '../../data/repositories/user_repository.dart';
import '../session/session_providers.dart';

/// Complaints / problem reports, stored in `complaints` for admins to manage.
class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key, this.bookingId});
  final String? bookingId;

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  ComplaintCategory _category = ComplaintCategory.service;
  final _message = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final user = ref.watch(appUserProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.support)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const EmergencyCallCard(compact: true),
            const SizedBox(height: 12),
            if (AppConfig.supportPhone.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => callNumber(context, AppConfig.supportPhone),
                icon: const Icon(Icons.call),
                label: Text(l.callNumber(AppConfig.supportPhone)),
              ),
            if (AppConfig.supportEmail.isNotEmpty) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => launchUrl(Uri(scheme: 'mailto', path: AppConfig.supportEmail)),
                icon: const Icon(Icons.email_outlined),
                label: Text(AppConfig.supportEmail),
              ),
            ],
            const SizedBox(height: 20),
            SectionTitle(l.reportProblem),
            DropdownButtonFormField<ComplaintCategory>(
              initialValue: _category,
              decoration: InputDecoration(labelText: l.complaintCategory),
              items: [for (final c in ComplaintCategory.values) DropdownMenuItem(value: c, child: Text(c.label(l)))],
              onChanged: (c) => setState(() => _category = c ?? ComplaintCategory.other),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _message,
              maxLines: 5,
              maxLength: 2000,
              decoration: InputDecoration(labelText: l.complaintMessage, alignLabelWithHint: true),
              validator: (v) => Validators.requiredText(v, min: 5, max: 2000, message: l.required),
            ),
            BusyButton(
              label: l.submit,
              onPressed: user == null
                  ? null
                  : () async {
                      if (!_formKey.currentState!.validate()) return;
                      final ok = await guarded(
                        context,
                        () => ref.read(userRepositoryProvider).submitComplaint(
                              uid: user.uid,
                              role: user.role,
                              category: _category,
                              message: _message.text,
                              bookingId: widget.bookingId,
                            ),
                      );
                      if (ok && context.mounted) {
                        showSnack(context, l.complaintSent);
                        context.pop();
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }
}
