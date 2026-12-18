import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gpvc/services/audio_ai_service.dart';

void main() {
  test('PCM16 little-endian converts to floats', () {
    final b = ByteData(6)
      ..setInt16(0, 0, Endian.little)
      ..setInt16(2, 16384, Endian.little)
      ..setInt16(4, -32768, Endian.little);
    final f = AudioMath.pcm16ToFloat(b.buffer.asUint8List());
    expect(f.length, 3);
    expect(f[0], 0);
    expect(f[1], closeTo(0.5, 1e-6));
    expect(f[2], -1);
  });

  test('distress and speech scores are picked from labels', () {
    final labels = ['Speech', 'Music', 'Screaming', 'Crying, sobbing'];
    final r = AudioMath.score([0.3, 0.1, 0.8, 0.4], labels);
    expect(r.distress, closeTo(0.8, 1e-9));
    expect(r.speech, closeTo(0.3, 1e-9));
    expect(r.top, 'Screaming');
  });

  test('music is not distress', () {
    final r = AudioMath.score([0.0, 0.95, 0.05, 0.0], ['Speech', 'Music', 'Screaming', 'Shout']);
    expect(r.distress, lessThan(0.6));
    expect(r.top, 'Music');
  });
}
