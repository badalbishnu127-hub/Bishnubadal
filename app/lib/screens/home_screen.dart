import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../services/location_service.dart';
import '../services/sms_fallback.dart';
import '../theme.dart';
import '../widgets/sos_button.dart';
import 'guardian_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;
  final void Function(int tab) onOpenTab;
  const HomeScreen({super.key, required this.state, required this.onOpenTab});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final st = state;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Row(children: [
          const Icon(Icons.shield, color: C.sos, size: 30),
          const SizedBox(width: 10),
          const Text('GPVC', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
          const Spacer(),
          if (st.network == 'none')
            const Icon(Icons.cloud_off, color: C.warn)
          else
            const Icon(Icons.cloud_done_outlined, color: C.ok),
        ]),
        Text(s.t('tagline'),
            style: const TextStyle(color: C.pink, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
        if (st.phase == Phase.checkIn) _CheckIn(state: st),
        if (st.guardianAlerts.isNotEmpty)
          Card(
            color: C.sos,
            margin: const EdgeInsets.only(top: 16),
            child: ListTile(
              leading: const Icon(Icons.warning_amber_rounded, size: 32),
              title: Text(s.t('guardian_alert'),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openGuardian(context),
            ),
          ),
        if (st.contacts.isEmpty)
          Card(
            color: C.warn.withValues(alpha: 0.18),
            margin: const EdgeInsets.only(top: 16),
            child: ListTile(
              leading: const Icon(Icons.person_add_alt_1, color: C.warn),
              title: Text(s.t('no_contacts')),
              onTap: () => onOpenTab(1),
            ),
          ),
        const SizedBox(height: 26),
        Center(
          child: SosButton(
            label: s.t('sos_hold'),
            sub: s.t('sos_sub'),
            onTriggered: st.manualSos,
          ),
        ),
        const SizedBox(height: 10),
        Text(s.t('sos_sub'), textAlign: TextAlign.center, style: const TextStyle(color: C.text2)),
        const SizedBox(height: 22),
        _StatusTile(
          icon: Icons.mic,
          title: s.t('voice_protection'),
          value: st.settings.voiceProtection
              ? (st.voiceListening ? s.t('listening') : s.t('on'))
              : s.t('off'),
          good: st.settings.voiceProtection,
          trailing: Switch(
            value: st.settings.voiceProtection,
            onChanged: (v) async {
              final ok = await st.setVoiceProtection(v);
              if (!ok && context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(s.t('no_permission'))));
              }
            },
          ),
          note: st.settings.voiceProtection ? s.t('phrases_help') : null,
        ),
        _StatusTile(
          icon: Icons.psychology_alt_outlined,
          title: s.t('ai_monitoring'),
          value: st.settings.aiMonitoring ? s.t('on') : s.t('off'),
          good: st.settings.aiMonitoring,
          trailing: Switch(
            value: st.settings.aiMonitoring,
            onChanged: (v) => st.setAiMonitoring(v),
          ),
          note: !st.settings.aiMonitoring
              ? null
              : (!st.aiReady
                  ? s.t('ai_unavailable')
                  : (st.lastAudioLabel == null ? null : '${s.t('heard')}: ${st.lastAudioLabel}')),
        ),
        _StatusTile(
          icon: Icons.location_on_outlined,
          title: s.t('location'),
          value: switch (st.locationState) {
            LocationState.ok => s.t('ready'),
            LocationState.unknown => '…',
            _ => s.t('no_permission'),
          },
          good: st.locationState == LocationState.ok,
          trailing: IconButton(icon: const Icon(Icons.refresh), onPressed: st.refreshStatus),
        ),
        _StatusTile(
          icon: Icons.people,
          title: s.t('contacts'),
          value: '${st.contacts.length}',
          good: st.contacts.isNotEmpty,
          trailing: IconButton(
              icon: const Icon(Icons.chevron_right), onPressed: () => onOpenTab(1)),
        ),
        _StatusTile(
          icon: Icons.family_restroom,
          title: s.t('guardian'),
          value: st.protectingCount > 0 ? '${s.t('protecting')}: ${st.protectingCount}' : s.t('guardian_sub'),
          good: st.protectingCount > 0,
          trailing: IconButton(
              icon: const Icon(Icons.chevron_right), onPressed: () => _openGuardian(context)),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: FilledButton.tonalIcon(
              onPressed: () => SmsFallback.call('100'),
              icon: const Icon(Icons.local_police),
              label: Text(s.t('call_police')),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.tonalIcon(
              onPressed: () => SmsFallback.call('1145'),
              icon: const Icon(Icons.support_agent),
              label: Text(s.t('call_women')),
            ),
          ),
        ]),
      ],
    );
  }

  void _openGuardian(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => GuardianScreen(state: state)));
}

class _CheckIn extends StatelessWidget {
  final AppState state;
  const _CheckIn({required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    return Card(
      color: C.warn.withValues(alpha: 0.2),
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Text(s.t('medium_warning'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: OutlinedButton(
                    onPressed: () => state.checkInAnswer(true), child: Text(s.t('im_ok')))),
            const SizedBox(width: 10),
            Expanded(
                child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: C.sos),
                    onPressed: () => state.checkInAnswer(false),
                    child: Text(s.t('need_help')))),
          ]),
        ]),
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  final IconData icon;
  final String title, value;
  final bool good;
  final Widget? trailing;
  final String? note;
  const _StatusTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.good,
    this.trailing,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: (good ? C.ok : C.text2).withValues(alpha: 0.18),
            child: Icon(icon, color: good ? C.ok : C.text2),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(note == null ? value : '$value\n$note'),
          isThreeLine: note != null,
          trailing: trailing,
        ),
      ),
    );
  }
}
