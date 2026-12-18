import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../theme.dart';

class HistoryScreen extends StatelessWidget {
  final AppState state;
  const HistoryScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final h = state.history;
    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(title: Text(s.t('history'))),
      body: h.isEmpty
          ? Center(child: Text(s.t('empty_history')))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: h.length,
              itemBuilder: (_, i) {
                final r = h[i];
                final color = switch (r.status) {
                  'active' => C.sos,
                  'acknowledged' => C.warn,
                  'resolved_safe' => C.ok,
                  _ => C.text2,
                };
                final d = r.createdAt.toLocal();
                final when =
                    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
                    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
                return Card(
                  child: ListTile(
                    leading: Icon(Icons.circle, color: color, size: 14),
                    title: Text('${r.trigger.replaceAll('_', ' ').toUpperCase()} · ${r.risk.toUpperCase()}'),
                    subtitle: Text([
                      when,
                      r.status.replaceAll('_', ' '),
                      if (r.smsFallbackUsed) 'SMS',
                      if (r.acknowledgedBy.isNotEmpty) '✓ ${r.acknowledgedBy.join(', ')}',
                    ].join(' · ')),
                  ),
                );
              },
            ),
    );
  }
}
