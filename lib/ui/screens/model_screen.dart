import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../core/ml/model.dart';
import '../../core/ml/trainer.dart';
import '../../core/stats.dart';
import '../charts.dart';
import '../widgets.dart';

class ModelScreen extends StatefulWidget {
  const ModelScreen({super.key, required this.state});
  final AppState state;

  @override
  State<ModelScreen> createState() => _ModelScreenState();
}

class _ModelScreenState extends State<ModelScreen> {
  final Map<int, TextEditingController> _inputs = {};
  String? _prediction;

  @override
  void dispose() {
    for (final c in _inputs.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _ctl(int j, double def) =>
      _inputs.putIfAbsent(j, () => TextEditingController(text: fmt(def)));

  @override
  Widget build(BuildContext context) {
    final s = widget.state, d = s.data;
    if (d == null) return const SizedBox();
    final r = s.result;
    final isClass = s.task == TaskType.classification;

    return AppPage(children: [
      Heading(s.tr('4–5. Model train ra evaluate', '4–5. Train & evaluate'),
          sub: isClass
              ? s.tr('Target ma thorai category matra → Classification (jasto: pass/fail).',
                  'Target has few categories → Classification.')
              : s.tr('Target number ho → Regression (jasto: mol).', 'Target is a number → Regression.')),
      Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(s.tr('Target:', 'Target:')),
        DropdownButton<int>(
          value: s.target,
          onChanged: (v) {
            if (v == null) return;
            _inputs.clear();
            _prediction = null;
            s.setTarget(v);
          },
          items: [
            for (var j = 0; j < d.columns.length; j++)
              DropdownMenuItem(value: j, child: Text(d.columns[j]))
          ],
        ),
        Text(s.tr('Algorithm:', 'Algorithm:')),
        DropdownButton<String>(
          value: s.algoId,
          onChanged: (v) => s.setAlgo(v ?? s.algoId),
          items: [for (final a in s.algos) DropdownMenuItem(value: a.id, child: Text(a.name))],
        ),
      ]),
      Row(children: [
        Text('Test ${s.testPct.round()}%'),
        Expanded(
          child: Slider(
              value: s.testPct, min: 10, max: 40, divisions: 6, onChanged: s.setTestPct),
        ),
      ]),
      FilledButton.icon(
        onPressed: s.busy
            ? null
            : () {
                _prediction = null;
                s.runTraining();
              },
        icon: s.busy
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.play_arrow),
        label: Text(s.tr('Train garnus', 'Train')),
      ),
      if (s.message != null)
        Padding(padding: const EdgeInsets.only(top: 10), child: Text(s.message!)),
      if (s.remoteResult != null) _remoteCard(context, s),
      if (r != null) ..._result(context, s, r),
    ]);
  }

  Widget _remoteCard(BuildContext context, AppState s) {
    final m = s.remoteResult!;
    return Card(
      color: mintBg(context),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(m.entries.map((e) => '${e.key}: ${e.value}').join('\n')),
      ),
    );
  }

  Color mintBg(BuildContext c) => Theme.of(c).colorScheme.primaryContainer;

  List<Widget> _result(BuildContext context, AppState s, TrainResult r) {
    final t = Theme.of(context).textTheme;
    if (r.task == TaskType.clustering) {
      final p = r.prep;
      final sizes = [for (var g = 0; g < 3; g++) r.clusters!.where((c) => c == g).length];
      return [
        const SizedBox(height: 16),
        Card(
          color: mintBg(context),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Text(
              s.tr('K-Means le data lai 3 group ma baadyo: ${sizes.join(' / ')} row. Target bina pattern khojchha (customer segment jasto).',
                  'K-Means split the data into 3 groups: ${sizes.join(' / ')} rows.'),
              style: t.titleMedium,
            ),
          ),
        ),
        Text('${p.names[0]} vs ${p.names.length > 1 ? p.names[1] : p.names[0]}'),
        SizedBox(
          height: 260,
          child: CustomPaint(
            painter: ScatterPainter(
              [for (final x in p.raw) x[0]],
              [for (final x in p.raw) x[p.names.length > 1 ? 1 : 0]],
              Theme.of(context).colorScheme.primary,
              t.bodyMedium?.color ?? Colors.grey,
              groups: r.clusters,
            ),
          ),
        ),
      ];
    }

    final isClass = r.task == TaskType.classification;
    final imp = r.importance;
    final maxImp = imp == null || imp.isEmpty ? 1.0 : imp.reduce((a, b) => a > b ? a : b);
    final order = List.generate(r.prep.names.length, (i) => i);
    if (imp != null) order.sort((a, b) => imp[b].compareTo(imp[a]));

    return [
      const SizedBox(height: 16),
      Card(
        color: mintBg(context),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(isClass
                ? s.tr('Accuracy (test data, ${r.testCount} row)', 'Accuracy (test, ${r.testCount} rows)')
                : s.tr('R² score (test data)', 'R² score (test data)')),
            Text('${(r.testScore * 100).toStringAsFixed(1)}%',
                style: t.displayMedium?.copyWith(fontWeight: FontWeight.w800)),
            Text('Train: ${(r.trainScore * 100).toStringAsFixed(1)}%'
                '${r.mae != null ? '   MAE: ±${fmt(r.mae)}' : ''}'),
            if (r.overfitting)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  s.tr('⚠ Train ra test ma dherai farak → overfitting! Model simple banaunus.',
                      '⚠ Big gap between train and test → overfitting!'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w600),
                ),
              ),
          ]),
        ),
      ),
      if (r.confusion != null && r.labels != null) ...[
        const SizedBox(height: 12),
        Text('Confusion matrix (${s.tr('thado = sahi, terso = predict', 'rows = actual, cols = predicted')})',
            style: t.titleSmall),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(columns: [
            const DataColumn(label: Text('')),
            for (final l in r.labels!) DataColumn(label: Text('→ ${fmt(l)}'), numeric: true),
          ], rows: [
            for (var i = 0; i < r.labels!.length; i++)
              DataRow(cells: [
                DataCell(Text(fmt(r.labels![i]))),
                for (final v in r.confusion![i]) DataCell(Text('$v')),
              ]),
          ]),
        ),
      ],
      const SizedBox(height: 12),
      Text(s.tr('Kun feature kati mahattwapurna', 'Feature importance'), style: t.titleMedium),
      if (imp == null)
        Text(s.tr('KNN le importance dindaina — najik ka 5 example herera nirnaya garchha.',
            'KNN gives no importance — it decides from the 5 nearest examples.'))
      else
        for (final i in order) BarRow(r.prep.names[i], maxImp == 0 ? 0 : imp[i] / maxImp),
      const Divider(height: 32),
      Text(s.tr('Naya data ma prediction', 'Predict on new data'), style: t.titleMedium),
      const SizedBox(height: 8),
      Wrap(spacing: 10, runSpacing: 10, children: [
        for (var k = 0; k < r.prep.names.length; k++)
          SizedBox(
            width: 160,
            child: TextField(
              controller: _ctl(k, r.prep.fill[k]),
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: InputDecoration(labelText: r.prep.names[k], border: const OutlineInputBorder()),
            ),
          ),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        FilledButton(
          onPressed: () {
            final x = [
              for (var k = 0; k < r.prep.names.length; k++)
                double.tryParse(_inputs[k]?.text ?? '') ?? r.prep.fill[k]
            ];
            setState(() => _prediction = '${d0(s)} = ${fmt(r.predictRaw(x))}');
          },
          child: const Text('Predict'),
        ),
        const SizedBox(width: 12),
        if (_prediction != null)
          Expanded(child: Text(_prediction!, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700))),
      ]),
    ];
  }

  String d0(AppState s) => s.data!.columns[s.target];
}
