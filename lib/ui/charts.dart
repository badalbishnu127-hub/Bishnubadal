import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/stats.dart';

/// Histogram — data kasari phailiyeko chha.
class HistogramPainter extends CustomPainter {
  HistogramPainter(this.values, this.color, this.text);
  final List<double> values;
  final Color color, text;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    const bins = 14, pl = 36.0, pb = 22.0;
    final mn = values.reduce(math.min), mx = values.reduce(math.max);
    final bw = (mx - mn) == 0 ? 1.0 : (mx - mn) / bins;
    final cnt = List.filled(bins, 0);
    for (final v in values) {
      cnt[math.min(bins - 1, ((v - mn) / bw).floor())]++;
    }
    final top = cnt.reduce(math.max).toDouble();
    final w = (size.width - pl) / bins, h = size.height - pb;
    final p = Paint()..color = color;
    for (var i = 0; i < bins; i++) {
      final bh = cnt[i] / top * (h - 6);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(pl + i * w + 1, h - bh, w - 2, bh), const Radius.circular(3)),
          p);
    }
    _axisLabels(canvas, size, fmt(mn), fmt(mx), '${top.toInt()}', '0', text, pl, pb);
  }

  @override
  bool shouldRepaint(covariant HistogramPainter old) => old.values != values || old.color != color;
}

/// Scatter — duita column ko sambandha. colors diye group anusar rang.
class ScatterPainter extends CustomPainter {
  ScatterPainter(this.xs, this.ys, this.color, this.text, {this.groups});
  final List<double> xs, ys;
  final Color color, text;
  final List<int>? groups;
  static const palette = [Color(0xFF1BBF6A), Color(0xFF1240E0), Color(0xFFE0472B), Color(0xFFB8860B)];

  @override
  void paint(Canvas canvas, Size size) {
    if (xs.isEmpty) return;
    const pl = 36.0, pb = 22.0;
    final x0 = xs.reduce(math.min), x1 = xs.reduce(math.max);
    final y0 = ys.reduce(math.min), y1 = ys.reduce(math.max);
    double sx(double x) => pl + (x - x0) / ((x1 - x0) == 0 ? 1 : x1 - x0) * (size.width - pl - 6);
    double sy(double y) => size.height - pb - (y - y0) / ((y1 - y0) == 0 ? 1 : y1 - y0) * (size.height - pb - 6);
    final p = Paint();
    for (var i = 0; i < xs.length; i++) {
      p.color = (groups == null ? color : palette[groups![i] % palette.length]).withValues(alpha: .7);
      canvas.drawCircle(Offset(sx(xs[i]), sy(ys[i])), 3.5, p);
    }
    _axisLabels(canvas, size, fmt(x0), fmt(x1), fmt(y1), fmt(y0), text, pl, pb);
  }

  @override
  bool shouldRepaint(covariant ScatterPainter old) => true;
}

void _axisLabels(Canvas c, Size s, String xMin, String xMax, String yMax, String yMin,
    Color color, double pl, double pb) {
  final axis = Paint()
    ..color = color
    ..strokeWidth = 1;
  c.drawLine(Offset(pl, s.height - pb), Offset(s.width, s.height - pb), axis);
  c.drawLine(Offset(pl, 0), Offset(pl, s.height - pb), axis);
  void t(String txt, Offset o, {bool right = false}) {
    final tp = TextPainter(
        text: TextSpan(text: txt, style: TextStyle(color: color, fontSize: 11)),
        textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(c, right ? o - Offset(tp.width, 0) : o);
  }

  t(xMin, Offset(pl, s.height - pb + 4));
  t(xMax, Offset(s.width, s.height - pb + 4), right: true);
  t(yMax, Offset(pl - 4, 0), right: true);
  t(yMin, Offset(pl - 4, s.height - pb - 12), right: true);
}
