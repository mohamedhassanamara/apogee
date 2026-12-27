import 'dart:math' as math;

import 'insights.dart';

enum FactWhen { slept, workout, reading, lessSocial }

/// One honest sentence about the user's own days. The texts live in the screen.
class Fact {
  const Fact(this.measure, this.when, this.c);
  final String measure;
  final FactWhen when;
  final Comparison c;

  /// Distance from "no difference", the same for twice as much and half as much.
  double get size => c.ratio == 0 ? 9 : math.log(c.ratio).abs();
}

/// Compares finished days only. Morning energy is only compared with sleep, because the rest of the day comes after it.
List<Fact> factsFrom(Map<String, Map<String, double>> series, {required double sleepHours}) {
  Map<String, double> of(String k) => series[k] ?? const {};
  final social = of('social').values.toList()..sort();
  final typical = social.isEmpty ? 0.0 : social[social.length ~/ 2];
  final conditions = <FactWhen, Map<String, bool>>{
    FactWhen.slept: {for (final e in of('sleep').entries) e.key: e.value >= sleepHours},
    FactWhen.workout: {for (final e in of('movement').entries) e.key: e.value > 0},
    FactWhen.reading: {for (final e in of('reading').entries) e.key: e.value > 0},
    FactWhen.lessSocial: {for (final e in of('social').entries) e.key: e.value < typical},
  };
  final out = <Fact>[];
  conditions.forEach((when, days) {
    for (final m in ['priorities', 'focus', 'habits', if (when == FactWhen.slept) 'energy']) {
      final c = Comparison.of(days, of(m));
      if (c != null && c.notable) out.add(Fact(m, when, c));
    }
  });
  return out..sort((a, b) => b.size.compareTo(a.size));
}
