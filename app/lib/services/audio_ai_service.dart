import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:record/record.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

/// Result of one ~1 s audio window, computed fully on the phone.
class AudioScores {
  final double distress; // scream / shout / yell / crying, 0..1
  final double speech; // someone talking, 0..1
  final String top;
  const AudioScores(this.distress, this.speech, this.top);
}

/// Pure helpers (unit-testable without the model).
class AudioMath {
  static const int sampleRate = 16000;
  static const int window = 15600; // YAMNet input: 0.975 s at 16 kHz

  static const List<String> distressLabels = [
    'Screaming',
    'Shout',
    'Yell',
    'Bellow',
    'Children shouting',
    'Crying, sobbing',
    'Whimper',
    'Wail, moan',
  ];

  /// Little-endian PCM16 bytes → floats in [-1, 1].
  static Float32List pcm16ToFloat(Uint8List bytes) {
    final n = bytes.length ~/ 2;
    final bd = ByteData.sublistView(bytes);
    final out = Float32List(n);
    for (var i = 0; i < n; i++) {
      out[i] = bd.getInt16(i * 2, Endian.little) / 32768.0;
    }
    return out;
  }

  static AudioScores score(List<double> scores, List<String> labels) {
    var distress = 0.0, speech = 0.0, best = 0.0;
    var top = '';
    for (var i = 0; i < scores.length && i < labels.length; i++) {
      final s = scores[i];
      if (s > best) {
        best = s;
        top = labels[i];
      }
      if (distressLabels.contains(labels[i]) && s > distress) distress = s;
      if (labels[i] == 'Speech' && s > speech) speech = s;
    }
    return AudioScores(distress, speech, top);
  }
}

/// YAMNet (Google, Apache-2.0) on-device classifier. No audio is stored or sent.
class AudioAiService {
  final AudioRecorder _rec = AudioRecorder();
  Interpreter? _interp;
  List<String> _labels = [];
  StreamSubscription<Uint8List>? _sub;
  final List<double> _buf = [];
  bool _busy = false;
  bool get ready => _interp != null && _labels.length == 521;
  bool get running => _sub != null;

  void Function(AudioScores)? onScores;

  Future<bool> load() async {
    if (ready) return true;
    try {
      _interp = await Interpreter.fromAsset('assets/models/yamnet.tflite');
      final raw = await rootBundle.loadString('assets/models/yamnet_labels.txt');
      _labels = raw.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    } catch (_) {
      _interp = null;
    }
    return ready;
  }

  Future<bool> start() async {
    if (running) return true;
    if (!await load()) return false;
    if (!await _rec.hasPermission()) return false;
    try {
      final stream = await _rec.startStream(const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: AudioMath.sampleRate,
        numChannels: 1,
      ));
      _buf.clear();
      _sub = stream.listen(_onChunk, onError: (_) {});
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    try {
      await _rec.stop();
    } catch (_) {}
    _buf.clear();
  }

  void _onChunk(Uint8List bytes) {
    _buf.addAll(AudioMath.pcm16ToFloat(bytes));
    if (_buf.length > AudioMath.window * 3) {
      _buf.removeRange(0, _buf.length - AudioMath.window * 3);
    }
    if (_buf.length >= AudioMath.window && !_busy) {
      final window = Float32List.fromList(_buf.sublist(0, AudioMath.window));
      _buf.removeRange(0, AudioMath.window ~/ 2); // 50 % overlap
      _classify(window);
    }
  }

  void _classify(Float32List window) {
    final interp = _interp;
    if (interp == null) return;
    _busy = true;
    try {
      final inShape = interp.getInputTensor(0).shape;
      final outShape = interp.getOutputTensor(0).shape;
      final n = outShape.last;
      final Object input = inShape.length == 2 ? [window] : window;
      final out = outShape.length == 2
          ? List.generate(outShape[0], (_) => List<double>.filled(n, 0))
          : List<double>.filled(n, 0);
      interp.run(input, out);
      final scores = out is List<List<double>> ? out.first : out as List<double>;
      onScores?.call(AudioMath.score(scores, _labels));
    } catch (_) {
      // Ignore a bad window; keep listening.
    } finally {
      _busy = false;
    }
  }

  void dispose() {
    stop();
    _interp?.close();
    _rec.dispose();
  }
}
