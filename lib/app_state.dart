import 'package:flutter/foundation.dart';

import 'core/dataset.dart';
import 'core/ml/model.dart';
import 'core/ml/registry.dart';
import 'core/ml/trainer.dart';
import 'core/remote/backend.dart';

enum Lang { ne, en }

/// Puro app ko state (data, model, bhasa, settings).
class AppState extends ChangeNotifier {
  AppState() {
    load(Dataset.sample('house'));
  }

  Lang lang = Lang.ne;
  Dataset? data;
  Dataset? _backup;
  int target = 0;
  String algoId = 'linreg';
  double testPct = 20;
  TrainResult? result;
  String? message;
  bool busy = false;

  /// Bhavishya: cloud server URL (backend/main.py deploy garepachhi)
  String backendUrl = '';
  Map<String, dynamic>? remoteResult;

  /// Duita bhasa: tr('Nepali', 'English')
  String tr(String ne, String en) => lang == Lang.ne ? ne : en;

  void toggleLang() {
    lang = lang == Lang.ne ? Lang.en : Lang.ne;
    notifyListeners();
  }

  TaskType get task => data == null ? TaskType.regression : detectTask(data!, target);
  List<AlgoInfo> get algos => algorithmsFor(task);
  bool get canUndo => _backup != null;

  void load(Dataset d) {
    data = d;
    _backup = null;
    target = d.columns.length - 1;
    result = null;
    remoteResult = null;
    message = null;
    _fixAlgo();
    notifyListeners();
  }

  void setTarget(int t) {
    target = t;
    result = null;
    _fixAlgo();
    notifyListeners();
  }

  void setAlgo(String id) {
    algoId = id;
    notifyListeners();
  }

  void setTestPct(double v) {
    testPct = v;
    notifyListeners();
  }

  void setBackend(String url) {
    backendUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    notifyListeners();
  }

  void _fixAlgo() {
    if (!algos.any((a) => a.id == algoId)) algoId = algos.first.id;
  }

  void clean(String method) {
    if (data == null) return;
    _backup = data;
    final (d, msg) = data!.cleaned(method);
    data = d;
    message = msg;
    result = null;
    notifyListeners();
  }

  void undo() {
    if (_backup == null) return;
    data = _backup;
    _backup = null;
    message = tr('Undo bhayo.', 'Undone.');
    notifyListeners();
  }

  Future<void> runTraining() async {
    if (data == null) return;
    final algo = algorithms.firstWhere((a) => a.id == algoId);
    busy = true;
    remoteResult = null;
    notifyListeners();
    try {
      if (algo.remote) {
        if (backendUrl.isEmpty) {
          message = tr('Cloud model ko lagi Settings ma server URL halnus.',
              'Add a server URL in Settings to use cloud models.');
        } else {
          remoteResult = await RemoteBackend(backendUrl).train(data!, target, testPct);
          message = null;
        }
      } else {
        // Thulo data ma UI nadaros bhanera ali pachhi chalauchha
        await Future<void>.delayed(const Duration(milliseconds: 30));
        result = train(data!, target, algoId, testPct);
        message = null;
      }
    } catch (e) {
      message = 'Error: $e';
    }
    busy = false;
    notifyListeners();
  }
}
