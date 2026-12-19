import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/profile.dart';
import '../services/app_state.dart';
import '../theme.dart';
import 'register_screen.dart';

class SettingsScreen extends StatelessWidget {
  final AppState state;
  const SettingsScreen({super.key, required this.state});

  Future<void> _text(BuildContext context, String title, String? current,
      void Function(String) save, {bool pin = false, String? hint}) async {
    final ctrl = TextEditingController(text: current);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          obscureText: pin,
          maxLength: pin ? 6 : 60,
          keyboardType: pin ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.s.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: Text(state.s.t('save'))),
        ],
      ),
    );
    if (v != null) save(v);
  }

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final st = state.settings;
    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(title: Text(s.t('settings'))),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 32), children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.translate),
            title: Text(s.t('language')),
            trailing: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'ne', label: Text('नेपाली')),
                ButtonSegment(value: 'en', label: Text('EN')),
              ],
              selected: {st.language},
              onSelectionChanged: (v) => state.updateSettings((x) => x.language = v.first),
            ),
          ),
        ),
        if (state.profile != null) _ProfileCard(state: state, profile: state.profile!),
        Card(
          child: ListTile(
            leading: const Icon(Icons.record_voice_over),
            title: Text(s.t('custom_phrase')),
            subtitle: Text((st.customPhrase ?? '').isEmpty ? s.t('custom_phrase_hint') : '••••••'),
            onTap: () => _text(context, s.t('custom_phrase'), st.customPhrase,
                (v) => state.updateSettings((x) => x.customPhrase = v), hint: s.t('custom_phrase_hint')),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.pin),
            title: Text(s.t('safe_pin')),
            subtitle: Text((st.safePin ?? '').isEmpty ? '—' : '••••'),
            onTap: () => _text(context, s.t('safe_pin'), null,
                (v) => state.updateSettings((x) => x.safePin = v), pin: true),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.visibility_off),
            title: Text(s.t('duress_pin')),
            subtitle: Text((st.duressPin ?? '').isEmpty ? '—' : '••••'),
            onTap: () => _text(context, s.t('duress_pin'), null, (v) {
              if (v.isNotEmpty && v == st.safePin) return; // must differ from safe PIN
              state.updateSettings((x) => x.duressPin = v);
            }, pin: true),
          ),
        ),
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.vibration),
            title: Text(s.t('shake_sos')),
            value: st.shakeSos,
            onChanged: (v) => state.updateSettings((x) => x.shakeSos = v),
          ),
        ),
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.call),
            title: Text(s.t('auto_call')),
            value: st.autoCallFirstContact,
            onChanged: (v) => state.updateSettings((x) => x.autoCallFirstContact = v),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${s.t('countdown')}: ${st.countdownSeconds}'),
              Slider(
                value: st.countdownSeconds.toDouble(),
                min: 3,
                max: 15,
                divisions: 12,
                onChanged: (v) => state.updateSettings((x) => x.countdownSeconds = v.round()),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          color: C.card2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.lock_outline, color: C.pink),
              const SizedBox(height: 6),
              Text(s.t('privacy_note')),
              const SizedBox(height: 6),
              Text(s.t('voice_limit'), style: const TextStyle(color: C.text2)),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: C.sos, minimumSize: const Size.fromHeight(52)),
          icon: const Icon(Icons.delete_forever),
          label: Text(s.t('delete_data')),
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(s.t('delete_data')),
                content: Text(s.ne
                    ? 'सम्पर्क, सेटिङ, इतिहास र सर्भरमा भएका खबर सबै स्थायी रूपमा मेटिन्छन्।'
                    : 'Contacts, settings, history and server alerts will be permanently deleted.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('cancel'))),
                  FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: C.sos),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(s.t('delete'))),
                ],
              ),
            );
            if (ok == true) await state.deleteAllData();
          },
        ),
        const SizedBox(height: 16),
        const Center(child: Text('GPVC v0.1.0 (MVP)', style: TextStyle(color: C.text2))),
      ]),
    );
  }
}


class _ProfileCard extends StatelessWidget {
  final AppState state;
  final Profile profile;
  const _ProfileCard({required this.state, required this.profile});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final p = profile;
    String cls(String c) => switch (c) {
          'nursery' => 'Nursery',
          'lkg' => 'LKG',
          'ukg' => 'UKG',
          'bachelor' => s.t('bachelor'),
          'master' => s.t('master'),
          'none' => s.t('not_studying'),
          _ => '${s.ne ? 'कक्षा' : 'Class'} $c',
        };
    final dob = p.dob == null
        ? ''
        : '${p.dob!.year}-${p.dob!.month.toString().padLeft(2, '0')}-${p.dob!.day.toString().padLeft(2, '0')}';
    final rows = <List<String>>[
      [s.t('phone'), p.phone + (p.phoneVerified ? ' ✓' : ' (${s.t('not_verified')})')],
      [s.t('gender'), s.t('g_${p.gender}')],
      [s.t('dob'), dob],
      ['${s.t('father')} / ${s.t('mother')}', [p.father, p.mother].where((e) => e.isNotEmpty).join(' / ')],
      ['${s.t('brothers')} / ${s.t('sisters')}', '${p.brothers} / ${p.sisters}'],
      [s.t('order'), '${p.birthOrder}'],
      [s.t('perm_addr'), p.permanent.text(state.provinceName)],
      [s.t('cur_addr'), p.livingAt.text(state.provinceName)],
      [s.t('class'), cls(p.classLevel)],
      [s.t('school'), p.school],
      [s.t('prev_school'), p.previousSchools],
      [s.t('doc_type'), s.t('doc_${p.documentType}') + (p.familyVideoSubmitted ? ' + video' : '')],
    ].where((r) => r[1].trim().isNotEmpty).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: C.card2,
              backgroundImage: p.photoBase64 == null ? null : MemoryImage(base64Decode(p.photoBase64!)),
              child: p.photoBase64 == null ? const Icon(Icons.person) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Text([if (p.age != null) '${p.age} ${s.t('years')}', cls(p.classLevel)].join(' · '),
                    style: const TextStyle(color: C.text2)),
                Text(s.t('locked_note'), style: const TextStyle(color: C.ok, fontSize: 13)),
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          ...rows.map((r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 120, child: Text(r[0], style: const TextStyle(color: C.text2, fontSize: 13))),
                  Expanded(child: Text(r[1])),
                ]),
              )),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => RegisterScreen(state: state, edit: p))),
                child: Text(s.t('edit_profile')),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton(onPressed: state.lock, child: Text(s.t('lock_now')))),
          ]),
        ]),
      ),
    );
  }
}
