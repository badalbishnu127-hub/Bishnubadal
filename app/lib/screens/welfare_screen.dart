import 'package:flutter/material.dart';

import '../data/helplines.dart';
import '../services/app_state.dart';
import '../services/sms_fallback.dart';
import '../theme.dart';

class WelfareScreen extends StatelessWidget {
  final AppState state;
  const WelfareScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(title: Text(s.t('welfare'))),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        Text(s.t('verified_helplines'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: C.pink)),
        const SizedBox(height: 8),
        ...nepalHelplines.map((h) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: C.sos.withValues(alpha: 0.2),
                  child: const Icon(Icons.call, color: C.sos),
                ),
                title: Text(s.ne ? h.ne : h.en),
                subtitle: Text(h.number,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                trailing: IconButton(
                  icon: const Icon(Icons.info_outline, size: 20),
                  tooltip: s.t('source'),
                  onPressed: () => SmsFallback.openLink(h.source),
                ),
                onTap: () => SmsFallback.call(h.number),
              ),
            )),
        const SizedBox(height: 16),
        ...welfareTopics.map((w) => Card(
              child: ExpansionTile(
                shape: const Border(),
                title: Text(s.ne ? w.titleNe : w.titleEn,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Text(s.ne ? w.bodyNe : w.bodyEn),
                  if (w.link != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => SmsFallback.openLink(w.link!),
                        icon: const Icon(Icons.open_in_new, size: 18),
                        label: Text(w.link!),
                      ),
                    ),
                ],
              ),
            )),
      ]),
    );
  }
}
