import 'algorithms.dart';
import 'model.dart';

/// App ma dekhine sabai algorithm. Naya thapna yaha ek line lekha.
/// Udaharan (bhavishya): Random Forest, XGBoost, Neural Network,
/// wa `remote: true` gari backend server ko deep learning / LLM model.
final List<AlgoInfo> algorithms = [
  AlgoInfo(
    id: 'linreg',
    name: 'Linear Regression',
    tasks: {TaskType.regression},
    create: (_) => LinearModel(),
  ),
  AlgoInfo(
    id: 'logreg',
    name: 'Logistic Regression',
    tasks: {TaskType.classification},
    create: (_) => LinearModel(logistic: true),
  ),
  AlgoInfo(
    id: 'tree',
    name: 'Decision Tree',
    tasks: {TaskType.regression, TaskType.classification},
    create: (t) => TreeModel(regression: t == TaskType.regression),
  ),
  AlgoInfo(
    id: 'knn',
    name: 'KNN (K-Nearest Neighbours)',
    tasks: {TaskType.regression, TaskType.classification},
    create: (t) => KnnModel(regression: t == TaskType.regression),
  ),
  AlgoInfo(
    id: 'kmeans',
    name: 'K-Means (clustering)',
    tasks: {TaskType.regression, TaskType.classification, TaskType.clustering},
    create: (_) => throw UnsupportedError('K-Means uses kMeans()'),
  ),
  AlgoInfo(
    id: 'remote_rf',
    name: 'Random Forest (cloud server)',
    tasks: {TaskType.regression, TaskType.classification},
    create: (_) => throw UnsupportedError('Remote model'),
    remote: true,
  ),
];

List<AlgoInfo> algorithmsFor(TaskType t) =>
    algorithms.where((a) => a.tasks.contains(t)).toList();
