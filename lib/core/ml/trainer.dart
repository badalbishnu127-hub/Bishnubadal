import 'dart:math' as math;

import '../dataset.dart';
import '../stats.dart';
import 'algorithms.dart';
import 'model.dart';
import 'registry.dart';

/// Target column le kun prakar ko problem ho bhanne pahichan.
TaskType detectTask(Dataset d, int target) {
  final v = d.values(target);
  final isInt = v.every((x) => x == x.roundToDouble());
  return v.toSet().length <= 10 && isInt
      ? TaskType.classification
      : TaskType.regression;
}

/// Data lai model ko lagi tayar: khali value = median, standardize.
class Prepared {
  Prepared(Dataset d, this.target) {
    features = [for (var j = 0; j < d.columns.length; j++) if (j != target) j];
    names = [for (final j in features) d.columns[j]];
    fill = [for (final j in features) median(d.values(j))];
    final ok = d.rows.where((r) => r[target] != null).toList();
    raw = [
      for (final r in ok)
        [for (var k = 0; k < features.length; k++) r[features[k]] ?? fill[k]]
    ];
    y = [for (final r in ok) r[target]!];
    mu = [for (var k = 0; k < features.length; k++) mean([for (final x in raw) x[k]])];
    sg = [for (var k = 0; k < features.length; k++) stdDev([for (final x in raw) x[k]])];
    z = [for (final x in raw) scale(x)];
  }

  final int target;
  late final List<int> features;
  late final List<String> names;
  late final List<double> fill, mu, sg, y;
  late final List<List<double>> raw, z;

  List<double> scale(List<double> x) =>
      [for (var k = 0; k < x.length; k++) (x[k] - mu[k]) / sg[k]];
}

class TrainResult {
  TrainResult({
    required this.task,
    required this.algo,
    this.testScore = 0,
    this.trainScore = 0,
    this.mae,
    this.confusion,
    this.labels,
    this.importance,
    this.clusters,
    this.testCount = 0,
    this.model,
    required this.prep,
  });

  final TaskType task;
  final AlgoInfo algo;
  final double testScore, trainScore; // R² wa accuracy (0..1)
  final double? mae;
  final List<List<int>>? confusion;
  final List<double>? labels;
  final List<double>? importance;
  final List<int>? clusters;
  final int testCount;
  final MLModel? model;
  final Prepared prep;

  bool get overfitting => trainScore - testScore > .12;

  double predictRaw(List<double> rawX) => model!.predict(prep.scale(rawX));
}

TrainResult train(Dataset d, int target, String algoId, double testPct) {
  final algo = algorithms.firstWhere((a) => a.id == algoId);
  final p = Prepared(d, target);
  if (algoId == 'kmeans') {
    return TrainResult(
        task: TaskType.clustering, algo: algo, clusters: kMeans(p.z), prep: p);
  }
  final task = detectTask(d, target);
  // shuffle + split (seed fix gareko le result repeat hunchha)
  final idx = List.generate(p.z.length, (i) => i)..shuffle(math.Random(99));
  final nTest = (p.z.length * testPct / 100).round();
  final te = idx.sublist(0, nTest), tr = idx.sublist(nTest);
  final model = algo.create(task)
    ..fit([for (final i in tr) p.z[i]], [for (final i in tr) p.y[i]]);

  double score(List<int> ids) {
    final yt = [for (final i in ids) p.y[i]];
    final pr = [for (final i in ids) model.predict(p.z[i])];
    if (task == TaskType.classification) {
      var ok = 0;
      for (var i = 0; i < yt.length; i++) {
        if (pr[i] == yt[i]) ok++;
      }
      return ok / yt.length;
    }
    final m = mean(yt);
    var ssr = 0.0, sst = 0.0;
    for (var i = 0; i < yt.length; i++) {
      ssr += (yt[i] - pr[i]) * (yt[i] - pr[i]);
      sst += (yt[i] - m) * (yt[i] - m);
    }
    return 1 - ssr / (sst == 0 ? 1 : sst);
  }

  double? mae;
  List<List<int>>? cm;
  List<double>? labels;
  if (task == TaskType.regression) {
    mae = mean([for (final i in te) (p.y[i] - model.predict(p.z[i])).abs()]);
  } else {
    final labs = p.y.toSet().toList()..sort();
    final m = List.generate(labs.length, (_) => List.filled(labs.length, 0));
    for (final i in te) {
      final a = labs.indexOf(p.y[i]);
      final b = labs.indexOf(model.predict(p.z[i]));
      if (a >= 0 && b >= 0) m[a][b]++;
    }
    labels = labs;
    cm = m;
  }
  return TrainResult(
    task: task,
    algo: algo,
    testScore: score(te),
    trainScore: score(tr),
    mae: mae,
    confusion: cm,
    labels: labels,
    importance: model.importance,
    testCount: te.length,
    model: model,
    prep: p,
  );
}
