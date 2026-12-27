import '../entities/entities.dart';
import '../sleep/sleep.dart';
import '../time/day.dart';
import 'screentime.dart';

/// A stretch of the day in which the chosen apps are closed. May run past midnight.
class BlockPeriod {
  const BlockPeriod(this.id, this.title, this.startMin, this.endMin, this.days);
  final String id, title;
  final int startMin, endMin;

  /// ISO weekdays on which it starts.
  final List<int> days;
  int get length => (endMin - startMin) % 1440;
  Map<String, Object?> toJson() => {'id': id, 'title': title, 'startMin': startMin, 'endMin': endMin, 'days': days};

  static BlockPeriod? parse(Object? j) {
    if (j is! Map) return null;
    final (id, title, a, b, d) = (j['id'], j['title'], j['startMin'], j['endMin'], j['days']);
    if (id is! String || title is! String || a is! int || b is! int || d is! List) return null;
    final p = BlockPeriod(id, title, a, b, [
      for (final x in d)
        if (x is int && x >= 1 && x <= 7) x,
    ]);
    return a >= 0 && a < 1440 && b >= 0 && b < 1440 && p.length >= ShieldPlanner.minPeriod && p.days.isNotEmpty ? p : null;
  }
}

abstract final class ShieldPlanner {
  /// iOS refuses shorter intervals, and about 20 activities is the most an app may watch.
  static const minPeriod = 15, maxPeriods = 8, morningMin = 30, maxCustom = 3;

  static List<BlockPeriod> periods({
    required SleepPlan sleep,
    required AgeBand age,
    required String today,
    required bool windDown,
    required bool morning,
    required List<BlockPeriod> custom,
  }) {
    // Nights differ on free days and while the rhythm is being shifted. Equal ones share one period.
    final found = <String, Map<(int, int), Set<int>>>{'windDown': {}, 'morning': {}};
    for (var i = 0; i < 7; i++) {
      final day = Day.add(today, i), n = SleepEngine.nightFor(sleep, Day.add(day, 1), age);
      if (windDown) {
        // The evening of [day]. A wind-down after midnight begins on the next weekday.
        final start = n.windDownOffset < 0 ? day : Day.add(day, 1);
        found['windDown']!.putIfAbsent((n.windDownMin, n.wakeMin), () => {}).add(Day.weekday(start));
      }
      if (morning) {
        final wake = SleepEngine.nightFor(sleep, day, age).wakeMin;
        found['morning']!.putIfAbsent((wake, (wake + morningMin) % 1440), () => {}).add(Day.weekday(day));
      }
    }
    final out = <BlockPeriod>[...custom.take(maxCustom)];
    // Nearest first, alternating, so a long shift never drops tonight.
    for (var i = 0; i < 7; i++) {
      for (final e in found.entries) {
        if (i >= e.value.length || out.length >= maxPeriods) continue;
        final x = e.value.entries.elementAt(i);
        out.add(BlockPeriod('${e.key}$i', '', x.key.$1, x.key.$2, x.value.toList()..sort()));
      }
    }
    return out;
  }

  static Map<String, Object?> plan({
    required List<ScreenGroup> groups,
    required List<BlockPeriod> periods,
    required int dayStartMin,
    required bool notify,
    required int? focusUntil,
    required Map<String, String> texts,
  }) => {
    'dayStartMin': dayStartMin,
    'notify': notify,
    'ladder': ScreenTimeEngine.ladder,
    'groups': [
      for (final g in groups.where((g) => g.hasSelection))
        {'id': g.id, 'name': g.name, if (g.limitMin != null) 'limitMin': g.limitMin, 'shield': g.shieldOn},
    ],
    'periods': [for (final p in periods) p.toJson()],
    'focusUntil': ?focusUntil,
    'texts': texts,
  };
}
