import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../core/dataset.dart';
import '../../core/remote/backend.dart';
import '../../core/stats.dart';
import '../widgets.dart';

class DataScreen extends StatelessWidget {
  const DataScreen({super.key, required this.state});
  final AppState state;

  Future<void> _pasteCsv(BuildContext context) async {
    final ctl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(state.tr('CSV paste garnus', 'Paste CSV')),
        content: SizedBox(
          width: 500,
          child: TextField(
            controller: ctl,
            maxLines: 12,
            decoration: const InputDecoration(
              hintText: 'col1,col2,target\n1,2,3\n4,5,6',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(state.tr('Radda', 'Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(c, ctl.text), child: const Text('Load')),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty) return;
    try {
      state.load(Dataset.fromCsv('Pasted data', text));
    } catch (e) {
      if (context.mounted) _snack(context, 'CSV error: $e');
    }
  }

  Future<void> _urlCsv(BuildContext context) async {
    final ctl = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(state.tr('CSV link bata load', 'Load CSV from link')),
        content: TextField(
          controller: ctl,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            hintText: 'https://.../data.csv',
            helperText: 'Google Sheets: File → Share → Publish to web → CSV',
            helperMaxLines: 2,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(state.tr('Radda', 'Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(c, ctl.text.trim()), child: const Text('Load')),
        ],
      ),
    );
    if (url == null || url.isEmpty) return;
    try {
      state.load(await RemoteBackend.loadCsvFromUrl(url));
    } catch (e) {
      if (context.mounted) _snack(context, 'Load error: $e');
    }
  }

  void _snack(BuildContext c, String m) =>
      ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final d = state.data;
    return AppPage(children: [
      Heading(state.tr('1. Data load garnus', '1. Load data'),
          sub: state.tr('Sample data, aafno CSV paste, wa CSV link (Google Sheets pani).',
              'Sample data, paste your CSV, or a CSV link (Google Sheets too).')),
      Wrap(spacing: 8, runSpacing: 8, children: [
        FilledButton.tonal(
            onPressed: () => state.load(Dataset.sample('house')),
            child: Text(state.tr('Ghar ko mol', 'House price'))),
        FilledButton.tonal(
            onPressed: () => state.load(Dataset.sample('student')),
            child: Text(state.tr('Student pass/fail', 'Student pass/fail'))),
        OutlinedButton.icon(
            onPressed: () => _pasteCsv(context),
            icon: const Icon(Icons.content_paste),
            label: Text(state.tr('CSV paste', 'Paste CSV'))),
        OutlinedButton.icon(
            onPressed: () => _urlCsv(context),
            icon: const Icon(Icons.link),
            label: Text(state.tr('CSV link', 'CSV link'))),
      ]),
      if (d != null) ...[
        const SizedBox(height: 16),
        Text('${d.name}${d.note.isEmpty ? '' : ' — ${d.note}'}',
            style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 10, children: [
          StatTile('Row', '${d.nRows}'),
          StatTile('Column', '${d.columns.length}'),
          StatTile(state.tr('Khali value', 'Missing'), '${d.missing}', highlight: d.missing > 0),
          StatTile('Duplicate', '${d.duplicates}', highlight: d.duplicates > 0),
        ]),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowHeight: 40,
            dataRowMinHeight: 34,
            dataRowMaxHeight: 38,
            columns: [
              const DataColumn(label: Text('#')),
              for (final c in d.columns) DataColumn(label: Text(c), numeric: true),
            ],
            rows: [
              for (var i = 0; i < d.rows.length && i < 15; i++)
                DataRow(cells: [
                  DataCell(Text('${i + 1}')),
                  for (final v in d.rows[i])
                    DataCell(v == null
                        ? Text(state.tr('khali', 'empty'),
                            style: TextStyle(color: Theme.of(context).colorScheme.error))
                        : Text(fmt(v))),
                ]),
            ],
          ),
        ),
      ],
    ]);
  }
}
