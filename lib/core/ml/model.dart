/// Sabai ML algorithm le yo interface follow garchhan.
/// NAYA ALGORITHM THAPNE: `algorithms.dart` ma class lekha, ani
/// `registry.dart` ko list ma ek line thapa. UI aafai dekhauchha.
enum TaskType { regression, classification, clustering }

abstract class MLModel {
  /// x = standardized feature, y = target
  void fit(List<List<double>> x, List<double> y);
  double predict(List<double> x);

  /// Feature kati mahattwapurna (0..any), null = thaha chhaina
  List<double>? get importance => null;
}

class AlgoInfo {
  const AlgoInfo({
    required this.id,
    required this.name,
    required this.tasks,
    required this.create,
    this.remote = false,
  });

  final String id;
  final String name;
  final Set<TaskType> tasks;
  final MLModel Function(TaskType task) create;

  /// true bhaye server (backend/) ma train hunchha — bhavishya ko thulo model.
  final bool remote;
}
