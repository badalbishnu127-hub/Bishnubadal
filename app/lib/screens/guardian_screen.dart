import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../services/sms_fallback.dart';
import '../theme.dart';

class GuardianScreen extends StatefulWidget {
  final AppState state;
  const GuardianScreen({super.key, required this.state});

  @override
  State<GuardianScreen> createState() => _GuardianScreenState();
}

class _GuardianScreenState extends State<GuardianScreen> {
  final _code = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.state.refreshGuardian();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _link() async {
    final s = widget.state.s;
    if (_code.text.trim().length < 6) return;
    setState(() => _busy = true);
    final name = await widget.state.acceptGuardianCode(_code.text);
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(name == null ? s.t('guardian_bad') : '${s.t('guardian_linked')} $name'),
    ));
    if (name != null) _code.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final st = widget.state;
        final s = st.s;
        return Scaffold(
          backgroundColor: C.bg,
          appBar: AppBar(title: Text(s.t('guardian'))),
          body: RefreshIndicator(
            onRefresh: st.refreshGuardian,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Text(s.t('guardian_sub'), style: const TextStyle(color: C.text2)),
              const SizedBox(height: 14),
              ...st.guardianAlerts.map((a) => _AlertCard(state: st, a: a)),
              if (st.protectingCount > 0 && st.guardianAlerts.isEmpty)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.verified_user, color: C.ok),
                    title: Text(s.t('guardian_none')),
                    subtitle: Text('${s.t('protecting')}: ${st.protectingCount}'),
                  ),
                ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(s.t('guardian_enter'), style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _code,
                      textCapitalization: TextCapitalization.characters,
                      maxLength: 6,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 28, letterSpacing: 8, fontWeight: FontWeight.w800),
                      decoration: const InputDecoration(hintText: 'ABC234', counterText: ''),
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: _busy || !st.api.configured ? null : _link,
                      child: _busy
                          ? const SizedBox(
                              width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(s.t('guardian_link')),
                    ),
                    if (!st.api.configured)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(s.t('needs_server'), style: const TextStyle(color: C.warn)),
                      ),
                  ]),
                ),
              ),
            ]),
          ),
        );
      },
    );
  }
}

class _AlertCard extends StatelessWidget {
  final AppState state;
  final Map<String, dynamic> a;
  const _AlertCard({required this.state, required this.a});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final loc = a['last_location'] as Map<String, dynamic>?;
    final lat = (loc?['lat'] as num?)?.toDouble();
    final lng = (loc?['lng'] as num?)?.toDouble();
    final acc = (loc?['accuracy_m'] as num?)?.round();
    final batt = loc?['battery_pct'];
    final mine = a['i_acknowledged'] == true;
    return Card(
      color: C.sosDeep,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.warning_amber_rounded, size: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Text('${a['owner_name']} — ${s.t('guardian_alert')}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
          ]),
          const SizedBox(height: 6),
          Text('${s.t('risk')}: ${a['risk']} · ${a['status']}'
              '${acc != null ? ' · GPS ±$acc m' : ''}${batt != null ? ' · 🔋 $batt%' : ''}'),
          if ((a['acknowledged_by'] as List?)?.isNotEmpty == true)
            Text('✓ ${(a['acknowledged_by'] as List).join(', ')}'),
          const SizedBox(height: 12),
          if (lat != null && lng != null)
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: C.sosDeep),
              onPressed: () => SmsFallback.openLink(
                  'https://maps.google.com/?q=${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}'),
              icon: const Icon(Icons.map),
              label: Text(s.t('open_map')),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: C.ok, foregroundColor: Colors.black),
            onPressed: mine ? null : () => state.ackGuardianAlert(a['id'] as String),
            icon: const Icon(Icons.directions_run),
            label: Text(mine ? s.t('you_responded') : s.t('i_am_coming')),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                  onPressed: () => SmsFallback.call('100'), child: Text(s.t('call_police'))),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                  onPressed: () => SmsFallback.call('1145'), child: Text(s.t('call_women'))),
            ),
          ]),
        ]),
      ),
    );
  }
}
