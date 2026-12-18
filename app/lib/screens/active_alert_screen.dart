import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../services/sms_fallback.dart';
import '../theme.dart';

class ActiveAlertScreen extends StatelessWidget {
  final AppState state;
  const ActiveAlertScreen({super.key, required this.state});

  Future<void> _end(BuildContext context, {bool falseAlarm = false}) async {
    final s = state.s;
    final needsPin = (state.settings.safePin ?? '').isNotEmpty;
    String pin = '';
    if (needsPin) {
      final ctrl = TextEditingController();
      final entered = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(s.t('enter_pin')),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.t('cancel'))),
            FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('OK')),
          ],
        ),
      );
      if (entered == null) return;
      pin = entered;
    }
    final r = await state.endAlert(pin, falseAlarm: falseAlarm);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(r == 'wrong' ? s.t('wrong_pin') : s.t('cancelled')),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final rec = state.active;
    final fix = state.location.last;
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [C.sos, C.sosDeep]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.t('alert_active'),
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(rec?.sentOnline == true ? s.t('alert_sent') : s.t('offline')),
              if (fix != null) ...[
                const SizedBox(height: 8),
                Text('GPS ±${fix.accuracyM?.round() ?? '?'} m'
                    '${fix.batteryPct != null ? ' · 🔋 ${fix.batteryPct}%' : ''}'
                    ' · ${fix.network ?? ''}'),
              ],
            ]),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.t('contacts'), style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                if (rec != null && rec.acknowledgedBy.isNotEmpty)
                  ...rec.acknowledgedBy.map((n) => ListTile(
                        leading: const Icon(Icons.check_circle, color: C.ok),
                        title: Text(n),
                        subtitle: Text(s.t('responding')),
                      ))
                else
                  Text(s.t('nobody_yet'), style: const TextStyle(color: C.text2)),
                ...state.contacts.map((c) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(c.name),
                      subtitle: Text(c.phone),
                      trailing: IconButton.filledTonal(
                        icon: const Icon(Icons.call),
                        onPressed: () => SmsFallback.call(c.phone),
                      ),
                    )),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: state.resendSms,
            icon: const Icon(Icons.sms),
            label: Text(s.t('alert_sms')),
          ),
          const SizedBox(height: 10),
          if (fix != null)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: () => SmsFallback.openLink(fix.mapLink),
              icon: const Icon(Icons.map_outlined),
              label: Text(s.t('location')),
            ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: FilledButton.tonal(
                  onPressed: () => SmsFallback.call('100'), child: Text(s.t('call_police'))),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.tonal(
                  onPressed: () => SmsFallback.call('1145'), child: Text(s.t('call_women'))),
            ),
          ]),
          const SizedBox(height: 28),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.ok, foregroundColor: Colors.black),
            onPressed: () => _end(context),
            child: Text(s.t('im_safe')),
          ),
          TextButton(
            onPressed: () => _end(context, falseAlarm: true),
            child: Text(s.ne ? 'गल्तीले थिचियो (False alarm)' : 'It was a false alarm'),
          ),
        ]),
      ),
    );
  }
}
