import 'package:ds_ml_lab/core/dataset.dart';
import 'package:ds_ml_lab/core/ml/model.dart';
import 'package:ds_ml_lab/core/ml/registry.dart';
import 'package:ds_ml_lab/core/ml/trainer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('house regression models learn', () {
    final d = Dataset.sample('house').cleaned('median').$1;
    expect(detectTask(d, 4), TaskType.regression);
    for (final a in algorithmsFor(TaskType.regression).where((a) => !a.remote && a.id != 'kmeans')) {
      final r = train(d, 4, a.id, 20);
      expect(r.testScore, greaterThan(.6), reason: a.id);
    }
  });

  test('student classification models learn', () {
    final d = Dataset.sample('student');
    expect(detectTask(d, 4), TaskType.classification);
    for (final a in algorithmsFor(TaskType.classification).where((a) => !a.remote && a.id != 'kmeans')) {
      final r = train(d, 4, a.id, 20);
      expect(r.testScore, greaterThan(.75), reason: a.id);
      expect(r.confusion, isNotNull);
    }
  });

  test('kmeans makes 3 groups', () {
    final r = train(Dataset.sample('house'), 4, 'kmeans', 20);
    expect(r.clusters!.toSet().length, 3);
  });

  test('csv parse with text and missing', () {
    final d = Dataset.fromCsv('t', 'a,city,y\n1,ktm,2\n,pkr,3\n3,ktm,NA\n');
    expect(d.columns, ['a', 'city', 'y']);
    expect(d.missing, 2);
    expect(d.rows[1][1], 1); // pkr -> 1
  });
}
