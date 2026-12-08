import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/actions.dart';
import '../../core/widgets/common.dart';
import '../../data/models/models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../session/session_providers.dart';

const _maxContacts = 5;

class EmergencyContactsScreen extends ConsumerWidget {
  const EmergencyContactsScreen({super.key});

  Future<void> _edit(BuildContext context, WidgetRef ref, [EmergencyContact? c]) async {
    final l = context.l10n;
    final uid = ref.read(authUserProvider).value?.uid;
    if (uid == null) return;
    final name = TextEditingController(text: c?.name);
    final phone = TextEditingController(text: c?.phone);
    final relation = TextEditingController(text: c?.relation);
    final formKey = GlobalKey<FormState>();
    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(c == null ? l.addContact : l.edit),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l.contactName),
                validator: (v) => Validators.requiredText(v, max: 80, message: l.required),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: l.phone, hintText: l.mobileHint),
                validator: (v) => Validators.normalizePhone(v ?? '') == null ? l.invalidPhone : null,
              ),
              const SizedBox(height: 10),
              TextFormField(controller: relation, decoration: InputDecoration(labelText: '${l.relation} (${l.optional})')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (save != true || !context.mounted) return;
    await guarded(
      context,
      () => ref.read(userRepositoryProvider).saveContact(
            uid,
            id: c?.id,
            name: name.text,
            phone: Validators.normalizePhone(phone.text)!,
            relation: relation.text,
          ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(emergencyContactsProvider);
    final count = async.value?.length ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text(l.emergencyContacts)),
      floatingActionButton: count >= _maxContacts
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _edit(context, ref),
              icon: const Icon(Icons.person_add_alt),
              label: Text(l.addContact),
            ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e),
        data: (list) => list.isEmpty
            ? EmptyState(icon: Icons.contacts_outlined, message: l.noContacts)
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final c in list) ...[
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: ListTile(
                        leading: const CircleAvatar(backgroundColor: AppColors.redSoft, child: Icon(Icons.person, color: AppColors.red)),
                        title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text([c.phone, if (c.relation != null) c.relation!].join(' · ')),
                        onTap: () => _edit(context, ref, c),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.call), onPressed: () => callNumber(context, c.phone)),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                final uid = ref.read(authUserProvider).value?.uid;
                                if (uid == null) return;
                                if (await confirmDialog(context, title: l.delete, body: c.name, destructive: true) && context.mounted) {
                                  await guarded(context, () => ref.read(userRepositoryProvider).deleteContact(uid, c.id));
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (count >= _maxContacts)
                    Text(l.maxContacts, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
                ],
              ),
      ),
    );
  }
}
