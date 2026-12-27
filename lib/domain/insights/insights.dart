import 'dart:math' as math;

import '../msg.dart';

/// Rules for every claim: enough days, enough days on both sides, and wording that never implies a cause.
abstract final class Honesty {
  static const minDays = 14, minPerGroup = 5;
}

class Comparison {
  const Comparison({
    required this.ratio,
    required this.withMean,
    required this.withoutMean,
    required this.withDays,
    required this.withoutDays,
  });
  final double ratio, withMean, withoutMean;
  final int withDays, withoutDays;
  int get sample => withDays + withoutDays;

  /// Below 15% difference there is nothing worth saying.
  bool get notable => ratio >= 1.15 || ratio <= 0.87;

  static Comparison? of(Map<String, bool> condition, Map<String, double> measure) {
    final a = <double>[], b = <double>[];
    for (final e in condition.entries) {
      final v = measure[e.key];
      if (v == null) continue;
      (e.value ? a : b).add(v);
    }
    if (a.length + b.length < Honesty.minDays || a.length < Honesty.minPerGroup || b.length < Honesty.minPerGroup) return null;
    double mean(List<double> l) => l.reduce((x, y) => x + y) / l.length;
    final ma = mean(a), mb = mean(b);
    if (mb == 0) return null;
    return Comparison(ratio: ma / mb, withMean: ma, withoutMean: mb, withDays: a.length, withoutDays: b.length);
  }
}

enum LinkStrength { none, weak, moderate, strong }

class Link {
  const Link(this.r, this.days);
  final double r;
  final int days;
  LinkStrength get strength => switch (r.abs()) {
    < 0.2 => LinkStrength.none,
    < 0.4 => LinkStrength.weak,
    < 0.65 => LinkStrength.moderate,
    _ => LinkStrength.strong,
  };
  Msg describe(String a, String b) => switch (strength) {
    LinkStrength.none => Msg('No clear link between {a} and {b} in {n} days.', {'a': a, 'b': b, 'n': days}),
    final s => Msg('{a} is {strength} linked with {direction} {b}, over {n} days.', {
      'a': a,
      'b': b,
      'n': days,
      'strength': s.name == 'strong'
          ? 'strongly'
          : s.name == 'moderate'
          ? 'moderately'
          : 'weakly',
      'direction': r > 0 ? 'more' : 'less',
    }),
  };

  /// Spearman rank correlation, which one extreme day cannot dominate. Null when there is too little or constant data.
  static Link? between(Map<String, double> a, Map<String, double> b) {
    final keys = a.keys.where(b.containsKey).toList();
    if (keys.length < Honesty.minDays) return null;
    final x = _ranks([for (final k in keys) a[k]!]), y = _ranks([for (final k in keys) b[k]!]);
    final mx = x.reduce((p, q) => p + q) / x.length, my = y.reduce((p, q) => p + q) / y.length;
    var num = 0.0, dx = 0.0, dy = 0.0;
    for (var i = 0; i < x.length; i++) {
      num += (x[i] - mx) * (y[i] - my);
      dx += math.pow(x[i] - mx, 2);
      dy += math.pow(y[i] - my, 2);
    }
    if (dx == 0 || dy == 0) return null;
    return Link(num / math.sqrt(dx * dy), keys.length);
  }

  static List<double> _ranks(List<double> v) {
    final order = List.generate(v.length, (i) => i)..sort((a, b) => v[a].compareTo(v[b]));
    final r = List.filled(v.length, 0.0);
    for (var i = 0; i < order.length;) {
      var j = i;
      while (j + 1 < order.length && v[order[j + 1]] == v[order[i]]) {
        j++;
      }
      for (var k = i; k <= j; k++) {
        r[order[k]] = (i + j) / 2;
      }
      i = j + 1;
    }
    return r;
  }
}
