import 'dart:math' as math;

import '../stats.dart';
import 'model.dart';

/// Linear Regression (logistic=false) ra Logistic Regression (logistic=true),
/// gradient descent + L2 regularization.
class LinearModel extends MLModel {
  LinearModel({this.logistic = false});
  final bool logistic;
  late List<double> w;
  double b = 0;

  @override
  void fit(List<List<double>> x, List<double> y) {
    final d = x.first.length;
    w = List.filled(d, 0);
    b = logistic ? 0 : mean(y);
    final lr = logistic ? .3 : .05;
    for (var it = 0; it < 1500; it++) {
      final gw = List<double>.filled(d, 0);
      var gb = 0.0;
      for (var i = 0; i < x.length; i++) {
        final e = _raw(x[i]) - y[i];
        gb += e;
        for (var k = 0; k < d; k++) {
          gw[k] += e * x[i][k];
        }
      }
      b -= lr * gb / x.length;
      for (var k = 0; k < d; k++) {
        w[k] -= lr * (gw[k] / x.length + .001 * w[k]);
      }
    }
  }

  double _raw(List<double> x) {
    var s = b;
    for (var k = 0; k < w.length; k++) {
      s += w[k] * x[k];
    }
    return logistic ? 1 / (1 + math.exp(-s)) : s;
  }

  @override
  double predict(List<double> x) =>
      logistic ? (_raw(x) >= .5 ? 1.0 : 0.0) : _raw(x);

  @override
  List<double>? get importance => [for (final v in w) v.abs()];
}

double _vote(List<double> ys) {
  final c = <double, int>{};
  for (final v in ys) {
    c[v] = (c[v] ?? 0) + 1;
  }
  return (c.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
}

/// K-Nearest Neighbours — najik ka K example herera nirnaya.
class KnnModel extends MLModel {
  KnnModel({required this.regression, this.k = 5});
  final bool regression;
  final int k;
  late List<List<double>> _x;
  late List<double> _y;

  @override
  void fit(List<List<double>> x, List<double> y) {
    _x = x;
    _y = y;
  }

  @override
  double predict(List<double> x) {
    final d = <(double, double)>[];
    for (var i = 0; i < _x.length; i++) {
      var s = 0.0;
      for (var j = 0; j < x.length; j++) {
        s += (_x[i][j] - x[j]) * (_x[i][j] - x[j]);
      }
      d.add((s, _y[i]));
    }
    d.sort((a, b) => a.$1.compareTo(b.$1));
    final near = [for (final p in d.take(k)) p.$2];
    return regression ? mean(near) : _vote(near);
  }
}

class _Node {
  _Node.leaf(this.value)
      : feature = -1,
        threshold = 0,
        left = null,
        right = null;
  _Node.split(this.feature, this.threshold, this.left, this.right) : value = 0;
  final int feature;
  final double threshold;
  final _Node? left, right;
  final double value;
  bool get isLeaf => feature < 0;
}

/// Decision Tree (Gini / variance), depth limit le overfitting rokchha.
class TreeModel extends MLModel {
  TreeModel({required this.regression, this.maxDepth = 4});
  final bool regression;
  final int maxDepth;
  late _Node _root;
  late List<double> _imp;
  late List<List<double>> _x;
  late List<double> _y;

  double _impurity(List<double> ys) {
    if (regression) {
      final m = mean(ys);
      return mean([for (final v in ys) (v - m) * (v - m)]);
    }
    final c = <double, int>{};
    for (final v in ys) {
      c[v] = (c[v] ?? 0) + 1;
    }
    return 1 - c.values.fold(0.0, (s, n) => s + (n / ys.length) * (n / ys.length));
  }

  double _leaf(List<double> ys) => regression ? mean(ys) : _vote(ys);

  _Node _build(List<int> idx, int depth) {
    final ys = [for (final i in idx) _y[i]];
    if (depth >= maxDepth || idx.length < 8 || ys.toSet().length == 1) {
      return _Node.leaf(_leaf(ys));
    }
    final base = _impurity(ys);
    double bestGain = 1e-9;
    int bestK = -1;
    double bestTh = 0;
    List<int> bestL = [], bestR = [];
    for (var k = 0; k < _x.first.length; k++) {
      final vals = {for (final i in idx) _x[i][k]}.toList()..sort();
      final step = math.max(1, vals.length ~/ 20);
      for (var s = step; s < vals.length; s += step) {
        final th = (vals[s - 1] + vals[s]) / 2;
        final l = [for (final i in idx) if (_x[i][k] <= th) i];
        final r = [for (final i in idx) if (_x[i][k] > th) i];
        if (l.length < 3 || r.length < 3) continue;
        final g = base -
            (l.length * _impurity([for (final i in l) _y[i]]) +
                    r.length * _impurity([for (final i in r) _y[i]])) /
                idx.length;
        if (g > bestGain) {
          bestGain = g;
          bestK = k;
          bestTh = th;
          bestL = l;
          bestR = r;
        }
      }
    }
    if (bestK < 0) return _Node.leaf(_leaf(ys));
    _imp[bestK] += bestGain * idx.length;
    return _Node.split(bestK, bestTh, _build(bestL, depth + 1), _build(bestR, depth + 1));
  }

  @override
  void fit(List<List<double>> x, List<double> y) {
    _x = x;
    _y = y;
    _imp = List.filled(x.first.length, 0);
    _root = _build(List.generate(x.length, (i) => i), 0);
  }

  @override
  double predict(List<double> x) {
    var n = _root;
    while (!n.isLeaf) {
      n = x[n.feature] <= n.threshold ? n.left! : n.right!;
    }
    return n.value;
  }

  @override
  List<double>? get importance => _imp;
}

/// K-Means clustering (target chahindaina).
List<int> kMeans(List<List<double>> z, {int k = 3, int seed = 5}) {
  final rnd = math.Random(seed);
  var c = [for (var i = 0; i < k; i++) List.of(z[rnd.nextInt(z.length)])];
  var lab = List.filled(z.length, 0);
  for (var it = 0; it < 50; it++) {
    lab = [
      for (final p in z)
        () {
          var bi = 0;
          var bd = double.infinity;
          for (var i = 0; i < k; i++) {
            var d = 0.0;
            for (var j = 0; j < p.length; j++) {
              d += (c[i][j] - p[j]) * (c[i][j] - p[j]);
            }
            if (d < bd) {
              bd = d;
              bi = i;
            }
          }
          return bi;
        }()
    ];
    c = [
      for (var i = 0; i < k; i++)
        () {
          final m = [for (var j = 0; j < z.length; j++) if (lab[j] == i) z[j]];
          if (m.isEmpty) return c[i];
          return [for (var f = 0; f < z.first.length; f++) mean([for (final p in m) p[f]])];
        }()
    ];
  }
  return lab;
}
