import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../core/stats.dart';
import '../widgets.dart';

class CleanScreen extends StatefulWidget {
  const CleanScreen({super.key, required this.state});
  final AppState state;

  @override
  State<CleanScreen> createState() => _CleanScreenState();
}

class _CleanScreenState extends State<CleanScreen> {
  String method = 'median';

  @override
  Widget build(BuildContext context) {
    final s = widget.state, d = s.data;
    if (d == null) return const SizedBox();
    return AppPage(children: [
      Heading(s.tr('2. Data safa garnus', '2. Clean the data'),
          sub: s.tr('Model le khali value bujhdaina. Bharnu wa hataunu parchha.',
              'Models cannot use missing values. Fill or drop them.')),
      Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        DropdownButton<String>(
          value: method,
          onChanged: (v) => setState(() => method = v ?? method),
          items: [
            DropdownMenuItem(value: 'median', child: Text(s.tr('Median le bhar', 'Fill with median'))),
            DropdownMenuItem(value: 'mean', child: Text(s.tr('Mean le bhar', 'Fill with mean'))),
            DropdownMenuItem(value: 'drop', child: Text(s.tr('Khali row hatau', 'Drop empty rows'))),
          ],
        ),
        FilledButton(onPressed: () => s.clean(method), child: Text(s.tr('Clean garnus', 'Clean'))),
        OutlinedButton(onPressed: s.canUndo ? s.undo : null, child: const Text('Undo')),
      ]),
      if (s.message != null)
        Padding(padding: const EdgeInsets.only(top: 10), child: Text(s.message!)),
      const SizedBox(height: 16),
      for (var j = 0; j < d.columns.length; j++)
        Card(
          child: ListTile(
            title: Text(d.columns[j], style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Builder(builder: (_) {
              final v = d.values(j);
              if (v.isEmpty) return const Text('—');
              v.sort();
              return Text('min ${fmt(v.first)} · max ${fmt(v.last)} · '
                  'mean ${fmt(mean(v))} · median ${fmt(median(v))}');
            }),
            trailing: Text(
              '${s.tr('khali', 'missing')}: ${d.missingIn(j)}',
              style: TextStyle(
                  color: d.missingIn(j) > 0 ? Theme.of(context).colorScheme.error : null),
            ),
          ),
        ),
    ]);
  }
}
