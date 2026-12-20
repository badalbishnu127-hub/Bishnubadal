import 'dart:math' as math;

import 'stats.dart';

/// Ek table data. Sabai value number (double) ma rakhinchha; khali = null.
/// Text column lai number code ma badalinchha (category encoding).
class Dataset {
  Dataset(this.name, this.columns, this.rows, {this.note = ''});

  final String name;
  final List<String> columns;
  final List<List<double?>> rows;
  final String note;

  int get nRows => rows.length;

  List<double> values(int j) => [
        for (final r in rows)
          if (r[j] != null) r[j]!
      ];

  int get missing =>
      rows.fold(0, (s, r) => s + r.where((v) => v == null).length);

  int missingIn(int j) => rows.where((r) => r[j] == null).length;

  int get duplicates {
    final seen = <String>{};
    var d = 0;
    for (final r in rows) {
      if (!seen.add(r.join('|'))) d++;
    }
    return d;
  }

  Dataset copy() => Dataset(
      name, List.of(columns), [for (final r in rows) List.of(r)],
      note: note);

  // ---------------- CSV ----------------
  static Dataset fromCsv(String name, String text) {
    final lines = text
        .replaceAll('\r', '')
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (lines.length < 2) {
      throw const FormatException('CSV ma header ra kamti ma 1 row chahinchha');
    }
    List<String> split(String l) {
      final out = <String>[];
      final cur = StringBuffer();
      var q = false;
      for (final c in l.split('')) {
        if (c == '"') {
          q = !q;
        } else if (c == ',' && !q) {
          out.add(cur.toString().trim());
          cur.clear();
        } else {
          cur.write(c);
        }
      }
      out.add(cur.toString().trim());
      return out;
    }

    final head = split(lines.first);
    final raw = lines.skip(1).take(20000).map(split).toList();
    bool isNa(String? v) =>
        v == null || v.isEmpty || RegExp(r'^(na|nan|null)$', caseSensitive: false).hasMatch(v);
    final numeric = List.generate(head.length, (j) {
      return raw.every((r) => j >= r.length || isNa(r[j]) || double.tryParse(r[j]) != null);
    });
    final maps = List.generate(head.length, (_) => <String, int>{});
    final rows = raw.map((r) {
      return List<double?>.generate(head.length, (j) {
        final v = j < r.length ? r[j] : null;
        if (isNa(v)) return null;
        if (numeric[j]) return double.parse(v!);
        return maps[j].putIfAbsent(v!, () => maps[j].length).toDouble();
      });
    }).toList();
    final cats = [for (var j = 0; j < head.length; j++) if (!numeric[j]) head[j]];
    return Dataset(name, head, rows,
        note: cats.isEmpty ? '' : 'Text column → number code: ${cats.join(', ')}');
  }

  // ---------------- Sample data (sikna ko lagi) ----------------
  static Dataset sample(String kind) {
    final rnd = math.Random(kind == 'house' ? 11 : 23);
    double gauss() {
      final u = math.max(rnd.nextDouble(), 1e-9), v = rnd.nextDouble();
      return math.sqrt(-2 * math.log(u)) * math.cos(2 * math.pi * v);
    }

    double r1(double x) => (x * 10).roundToDouble() / 10;
    final rows = <List<double?>>[];
    late List<String> cols;
    late String name;
    if (kind == 'house') {
      name = 'Ghar ko mol';
      cols = ['area_sqft', 'rooms', 'age_years', 'distance_km', 'price_lakh'];
      for (var i = 0; i < 220; i++) {
        final a = (600 + rnd.nextDouble() * 2400).roundToDouble();
        final ro = math.max(1, (a / 600 + gauss() * .7).round()).toDouble();
        final ag = (rnd.nextDouble() * 30).roundToDouble();
        final d = r1(.5 + rnd.nextDouble() * 14);
        final p = r1(20 + a * .045 + ro * 6 - ag * .9 - d * 3.2 + gauss() * 12);
        rows.add([a, ro, ag, d, math.max(10.0, p)]);
      }
    } else {
      name = 'Student pass/fail';
      cols = ['study_hours', 'attendance_pct', 'sleep_hours', 'prev_score', 'pass'];
      for (var i = 0; i < 240; i++) {
        final s = r1(rnd.nextDouble() * 8);
        final at = (50 + rnd.nextDouble() * 50).roundToDouble();
        final sl = r1(4 + rnd.nextDouble() * 5);
        final pv = (30 + rnd.nextDouble() * 65).roundToDouble();
        final z = -9 + s * .9 + at * .06 + (sl > 6 ? .8 : -.6) + pv * .035 + gauss() * .9;
        rows.add([s, at, sl, pv, z > 0 ? 1.0 : 0.0]);
      }
    }
    for (final r in rows) {
      for (var j = 0; j < cols.length - 1; j++) {
        if (rnd.nextDouble() < .04) r[j] = null;
      }
    }
    return Dataset(name, cols, rows, note: 'Sample (synthetic) data — sikna ko lagi');
  }

  // ---------------- Cleaning ----------------
  /// method: 'mean' | 'median' | 'drop'. Returns message.
  (Dataset, String) cleaned(String method) {
    var rs = [for (final r in rows) List.of(r)];
    final before = rs.length;
    var filled = 0;
    if (method == 'drop') {
      rs = rs.where((r) => r.every((v) => v != null)).toList();
    } else {
      final fill = [
        for (var j = 0; j < columns.length; j++)
          method == 'mean' ? mean(values(j)) : median(values(j))
      ];
      for (final r in rs) {
        for (var j = 0; j < r.length; j++) {
          if (r[j] == null) {
            r[j] = fill[j];
            filled++;
          }
        }
      }
    }
    final mid = rs.length;
    final seen = <String>{};
    rs = rs.where((r) => seen.add(r.join('|'))).toList();
    final msg = method == 'drop'
        ? '${before - mid} row hatayo, ${mid - rs.length} duplicate hatayo.'
        : '$filled khali value bharyo, ${mid - rs.length} duplicate hatayo.';
    return (Dataset(name, columns, rs, note: note), msg);
  }
}
