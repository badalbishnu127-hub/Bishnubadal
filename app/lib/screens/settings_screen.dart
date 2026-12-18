import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../theme.dart';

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
        Card(
          child: ListTile(
            leading: const Icon(Icons.badge_outlined),
            title: Text(s.t('my_name')),
            subtitle: Text(st.myName.isEmpty ? '—' : st.myName),
            onTap: () => _text(context, s.t('my_name'), st.myName,
                (v) => state.updateSettings((x) => x.myName = v)),
          ),
        ),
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
