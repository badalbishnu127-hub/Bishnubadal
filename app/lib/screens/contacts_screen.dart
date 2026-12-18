import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../theme.dart';

class ContactsScreen extends StatelessWidget {
  final AppState state;
  const ContactsScreen({super.key, required this.state});

  Future<void> _edit(BuildContext context, [TrustedContact? c]) async {
    final s = state.s;
    final name = TextEditingController(text: c?.name);
    final phone = TextEditingController(text: c?.phone);
    var relation = c?.relation ?? 'family';
    var priority = c?.priority ?? 1;
    final key = GlobalKey<FormState>();
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.card,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Form(
            key: key,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(s.t('add_contact'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              TextFormField(
                controller: name,
                decoration: InputDecoration(labelText: s.t('name')),
                validator: (v) => (v == null || v.trim().isEmpty) ? '!' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: s.t('phone'), hintText: '98XXXXXXXX'),
                validator: (v) {
                  final d = (v ?? '').replaceAll(RegExp(r'[^0-9+]'), '');
                  return d.length < 7 ? '!' : null;
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: relation,
                decoration: InputDecoration(labelText: s.t('relation')),
                items: const [
                  DropdownMenuItem(value: 'family', child: Text('Family / परिवार')),
                  DropdownMenuItem(value: 'friend', child: Text('Friend / साथी')),
                  DropdownMenuItem(value: 'trusted', child: Text('Trusted / विश्वासिलो')),
                  DropdownMenuItem(value: 'organisation', child: Text('Organisation / संस्था')),
                ],
                onChanged: (v) => setSt(() => relation = v ?? 'family'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                value: priority,
                decoration: InputDecoration(labelText: s.t('priority')),
                items: [1, 2, 3]
                    .map((p) => DropdownMenuItem(value: p, child: Text(s.t('priority_$p'))))
                    .toList(),
                onChanged: (v) => setSt(() => priority = v ?? 1),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  if (key.currentState!.validate()) Navigator.pop(ctx, true);
                },
                child: Text(s.t('save')),
              ),
            ]),
          ),
        ),
      ),
    );
    if (saved == true) {
      await state.saveContact(TrustedContact(
        id: c?.id,
        name: name.text.trim(),
        phone: phone.text.trim(),
        relation: relation,
        priority: priority,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(title: Text(s.t('contacts'))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: C.sos,
        onPressed: () => _edit(context),
        icon: const Icon(Icons.person_add),
        label: Text(s.t('add_contact')),
      ),
      body: state.contacts.isEmpty
          ? Center(
              child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(s.t('no_contacts'), textAlign: TextAlign.center),
            ))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              children: state.contacts
                  .map((c) => Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: C.sos.withValues(alpha: 0.2),
                            child: Text('${c.priority}'),
                          ),
                          title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('${c.phone} · ${c.relation}'
                              '${state.linkedContactIds.contains(c.id) ? ' · ✓ ${s.t('linked')}' : ''}'),
                          onTap: () => _edit(context, c),
                          trailing: PopupMenuButton<String>(
                            onSelected: (v) async {
                              if (v == 'delete') {
                                await state.removeContact(c.id);
                              } else if (v == 'invite') {
                                final code = await state.inviteGuardian(c);
                                if (code == null && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(s.t('invite_failed'))));
                                }
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'invite',
                                enabled: state.api.configured,
                                child: Text(s.t('invite_guardian')),
                              ),
                              PopupMenuItem(value: 'delete', child: Text(s.t('delete'))),
                            ],
                          ),
                        ),
                      ))
                  .toList(),
            ),
    );
  }
}
