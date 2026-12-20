import 'dart:math' as math;

double mean(List<double> a) =>
    a.isEmpty ? 0 : a.reduce((s, x) => s + x) / a.length;

double stdDev(List<double> a) {
  if (a.isEmpty) return 1;
  final m = mean(a);
  final v = mean([for (final x in a) (x - m) * (x - m)]);
  final s = math.sqrt(v);
  return s == 0 ? 1 : s;
}

double median(List<double> a) {
  if (a.isEmpty) return 0;
  final b = [...a]..sort();
  final n = b.length;
  return n.isOdd ? b[n ~/ 2] : (b[n ~/ 2 - 1] + b[n ~/ 2]) / 2;
}

double correlation(List<double> x, List<double> y) {
  final mx = mean(x), my = mean(y);
  var s = 0.0;
  for (var i = 0; i < x.length; i++) {
    s += (x[i] - mx) * (y[i] - my);
  }
  return (s / x.length) / (stdDev(x) * stdDev(y));
}

String fmt(double? x) {
  if (x == null || x.isNaN) return '—';
  if (x.abs() >= 1000) return x.round().toString();
  final s = x.toStringAsFixed(3);
  return s.contains('.')
      ? s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')
      : s;
}
