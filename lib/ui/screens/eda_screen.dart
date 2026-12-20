import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../core/stats.dart';
import '../charts.dart';
import '../widgets.dart';

class EdaScreen extends StatefulWidget {
  const EdaScreen({super.key, required this.state});
  final AppState state;

  @override
  State<EdaScreen> createState() => _EdaScreenState();
}

class _EdaScreenState extends State<EdaScreen> {
  int h = 0, sx = 0, sy = -1;

  Widget _drop(List<String> cols, int value, ValueChanged<int> on) => DropdownButton<int>(
        value: value,
        onChanged: (v) => on(v ?? value),
        items: [for (var j = 0; j < cols.length; j++) DropdownMenuItem(value: j, child: Text(cols[j]))],
      );

  @override
  Widget build(BuildContext context) {
    final s = widget.state, d = s.data;
    if (d == null) return const SizedBox();
    final n = d.columns.length;
    if (h >= n) h = 0;
    if (sx >= n) sx = 0;
    if (sy < 0 || sy >= n) sy = s.target;
    final cs = Theme.of(context).colorScheme;
    final ink = Theme.of(context).textTheme.bodyMedium?.color ?? Colors.grey;

    final pairs = d.rows.where((r) => r[sx] != null && r[sy] != null).toList();
    final xs = [for (final r in pairs) r[sx]!], ys = [for (final r in pairs) r[sy]!];
    final c = xs.length > 2 ? correlation(xs, ys) : 0.0;
    final strength = c.abs() > .6
        ? s.tr('baliyo sambandha', 'strong relation')
        : c.abs() > .3
            ? s.tr('madhyam sambandha', 'moderate relation')
            : s.tr('kamjor sambandha', 'weak relation');

    return AppPage(children: [
      Heading(s.tr('3. EDA — chart le pattern dekhauchha', '3. EDA — charts show patterns')),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('Histogram  '),
              Flexible(child: _drop(d.columns, h, (v) => setState(() => h = v))),
            ]),
            SizedBox(
              height: 230,
              width: double.infinity,
              child: CustomPaint(painter: HistogramPainter(d.values(h), cs.primary, ink)),
            ),
            Text(s.tr('Data kasari phailiyeko chha (distribution).', 'How the data is spread.'),
                style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
              const Text('Scatter  X'),
              _drop(d.columns, sx, (v) => setState(() => sx = v)),
              const Text('Y'),
              _drop(d.columns, sy, (v) => setState(() => sy = v)),
            ]),
            SizedBox(
              height: 240,
              width: double.infinity,
              child: CustomPaint(painter: ScatterPainter(xs, ys, cs.primary, ink)),
            ),
            Text('Correlation = ${c.toStringAsFixed(2)} — $strength '
                '(${c >= 0 ? s.tr('euta badhda arko pani badhchha', 'both rise together') : s.tr('euta badhda arko ghatchha', 'one rises, other falls')}).'),
          ]),
        ),
      ),
    ]);
  }
}
