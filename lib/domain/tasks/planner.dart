import 'dart:math' as math;

import '../entities/entities.dart';
import '../msg.dart';
import '../time/day.dart';

/// Half-open interval in minutes from midnight. May run past 1440 for late evenings.
class Span {
  const Span(this.start, this.end);
  final int start, end;
  int get length => math.max(0, end - start);
}

List<Span> mergeSpans(Iterable<Span> spans) {
  final s = spans.where((e) => e.length > 0).toList()..sort((a, b) => a.start.compareTo(b.start));
  final out = <Span>[];
  for (final e in s) {
    if (out.isNotEmpty && e.start <= out.last.end) {
      out.last = Span(out.last.start, math.max(out.last.end, e.end));
    } else {
      out.add(e);
    }
  }
  return out;
}

List<Span> subtractSpans(Span window, Iterable<Span> busy) {
  final out = <Span>[];
  var at = window.start;
  for (final b in mergeSpans(busy)) {
    if (b.start > at) out.add(Span(at, math.min(b.start, window.end)));
    at = math.max(at, b.end);
    if (at >= window.end) break;
  }
  if (at < window.end) out.add(Span(at, window.end));
  return out.where((e) => e.length > 0).toList();
}

const defaultEstimateMin = 30;

/// When the user has most energy.
enum PeakTime { morning, afternoon, evening }

/// What is already on a day, before planning.
class PlanDay {
  const PlanDay({required this.day, required this.window, this.busy = const [], this.workHours});
  final String day;

  /// Awake time available for tasks, wind-down excluded.
  final Span window;
  final List<Span> busy;
  final Span? workHours;
}

/// Tasks of a work area belong inside work hours, tasks of other areas outside. Tasks without an area go anywhere.
enum PlanWhere { anywhere, work, personal }

class PlanTask {
  const PlanTask({
    required this.id,
    required this.title,
    this.minutes = defaultEstimateMin,
    this.priority = 0,
    this.energy,
    this.dueDay,
    this.focusDay,
    this.notBefore,
    this.blockedBy = const [],
    this.order = 0,
    this.where = PlanWhere.anywhere,
    this.frogDay,
    this.rock = false,
  });
  final PlanWhere where;

  /// The day it is the most important task. It gets the first free place of that day.
  final String? frogDay;

  /// Moves a goal, so it is placed before small things of the same weight.
  final bool rock;
  final String id, title;
  final int minutes, priority;
  final Energy? energy;
  final String? dueDay, focusDay, notBefore;
  final List<String> blockedBy;
  final double order;
}

class Placement {
  const Placement(this.taskId, this.day, this.start, this.end, this.reason);
  final String taskId, day;
  final int start, end;
  final Msg reason;
  Map<String, Object?> toJson() => {'taskId': taskId, 'day': day, 'start': start, 'end': end, 'reason': reason.toJson()};
}

class PlanResult {
  const PlanResult(this.placed, this.unplaced);
  final List<Placement> placed;
  final Map<String, Msg> unplaced;
  Map<String, Object?> toJson() => {
    'placed': [for (final p in placed) p.toJson()],
    'unplaced': {for (final e in unplaced.entries) e.key: e.value.toJson()},
  };
}

/// Fills free slots. Same input, same output: no randomness, ties broken by order then id.
class AutoPlanner {
  const AutoPlanner({this.peak = PeakTime.morning, this.bufferMin = 10, this.maxLoad = 0.85, this.grid = 5});
  final PeakTime peak;
  final int bufferMin;

  /// Share of the free time that may be filled. The rest absorbs real life.
  final double maxLoad;
  final int grid;

  Energy energyAt(PlanDay d, int min) {
    final h = (min - d.window.start) / 60;
    final (a, b) = switch (peak) {
      PeakTime.morning => (0.5, 5.0),
      PeakTime.afternoon => (5.0, 9.5),
      PeakTime.evening => (9.0, 14.0),
    };
    if (h >= a && h < b) return Energy.high;
    final (c, e) = switch (peak) {
      PeakTime.morning => (6.0, 8.5),
      PeakTime.afternoon => (0.0, 2.0),
      PeakTime.evening => (0.0, 4.0),
    };
    return h >= c && h < e ? Energy.low : Energy.medium;
  }

  PlanResult plan({
    required List<PlanTask> tasks,
    required List<PlanDay> days,
    required String today,
    int? nowMin,
    Set<String> doneIds = const {},
    Map<String, ({String day, int end})> fixed = const {},
  }) {
    final free = <String, List<Span>>{};
    final room = <String, int>{};
    for (final d in days) {
      var w = d.window;
      if (d.day == today && nowMin != null) w = Span(math.max(w.start, _up(nowMin + 5)), w.end);
      final f = subtractSpans(w, d.busy.map((b) => Span(b.start, b.end + bufferMin)));
      free[d.day] = f;
      room[d.day] = (f.fold<int>(0, (s, e) => s + e.length) * maxLoad).floor();
    }
    final byId = {for (final t in tasks) t.id: t};
    final ordered = [...tasks]..sort((a, b) => _compare(a, b, today));
    final placed = <String, Placement>{};
    final unplaced = <String, Msg>{};
    final visiting = <String>{};

    void place(PlanTask t) {
      if (placed.containsKey(t.id) || unplaced.containsKey(t.id)) return;
      if (!visiting.add(t.id)) {
        unplaced[t.id] = const Msg('These tasks wait for each other');
        return;
      }
      var afterDay = t.notBefore;
      var afterMin = 0;
      for (final b in t.blockedBy) {
        if (doneIds.contains(b)) continue;
        final other = byId[b];
        if (other != null) place(other);
        if (unplaced.containsKey(t.id)) return;
        final p = placed[b];
        final end = p != null ? (day: p.day, end: p.end) : fixed[b];
        if (end == null) {
          unplaced[t.id] = other == null
              ? const Msg('Waits for a task that is not planned')
              : Msg('Waits for "{title}"', {'title': other.title});
          return;
        }
        final c = afterDay == null ? 1 : end.day.compareTo(afterDay);
        if (c > 0) {
          afterDay = end.day;
          afterMin = end.end + bufferMin;
        } else if (c == 0) {
          afterMin = math.max(afterMin, end.end + bufferMin);
        }
      }
      visiting.remove(t.id);

      ({double cost, String day, int start, Energy energy})? best;
      var hasRoomSomewhere = false;
      for (final (i, d) in days.indexed) {
        if (afterDay != null && d.day.compareTo(afterDay) < 0) continue;
        if (room[d.day]! < t.minutes) continue;
        for (final slot in free[d.day]!) {
          final from = _up(d.day == afterDay ? math.max(slot.start, afterMin) : slot.start);
          for (var s = from; s + t.minutes <= slot.end; s += 15) {
            if (!_allowed(t, d, s)) continue;
            hasRoomSomewhere = true;
            final e = energyAt(d, s + t.minutes ~/ 2);
            var cost = i * 100.0 + (s - d.window.start) * 0.02;
            if (t.energy != null) cost += (t.energy!.index - e.index).abs() * 45;
            if (t.energy == null && t.priority >= 2) cost += (Energy.high.index - e.index) * 12;
            if (t.focusDay == d.day) cost -= 400;
            if (t.frogDay == d.day) cost += s - d.window.start;
            if (t.dueDay != null && d.day.compareTo(t.dueDay!) > 0) cost += 1000;
            if (best == null || cost < best.cost - 1e-9) best = (cost: cost, day: d.day, start: s, energy: e);
          }
        }
      }
      if (best == null) {
        unplaced[t.id] = hasRoomSomewhere
            ? const Msg('No free slot')
            : Msg('No free slot of {time} left', {'time': durationText(t.minutes)});
        return;
      }
      final end = best.start + t.minutes;
      placed[t.id] = Placement(
        t.id,
        best.day,
        best.start,
        end,
        _reason(t, best.day, best.energy, afterDay == best.day && afterMin > 0, today),
      );
      free[best.day] = [
        for (final f in free[best.day]!)
          if (best.start >= f.start && best.start < f.end) ...[
            if (best.start - bufferMin > f.start) Span(f.start, best.start - bufferMin),
            if (end + bufferMin < f.end) Span(end + bufferMin, f.end),
          ] else
            f,
      ];
      room[best.day] = room[best.day]! - t.minutes;
    }

    for (final t in ordered) {
      place(t);
    }
    final list = placed.values.toList()..sort((a, b) => a.day == b.day ? a.start.compareTo(b.start) : a.day.compareTo(b.day));
    return PlanResult(list, unplaced);
  }

  static bool _allowed(PlanTask t, PlanDay d, int s) {
    final w = d.workHours;
    if (w == null || t.where == PlanWhere.anywhere) return true;
    final e = s + t.minutes;
    return t.where == PlanWhere.work ? s >= w.start && e <= w.end : e <= w.start || s >= w.end;
  }

  int _up(int m) => (m / grid).ceil() * grid;

  static int _urgency(PlanTask t, String today) => t.dueDay == null ? 99 : math.max(-1, Day.diff(today, t.dueDay!));

  static int _compare(PlanTask a, PlanTask b, String today) {
    double score(PlanTask t) {
      final u = _urgency(t, today);
      return (t.frogDay != null && t.frogDay!.compareTo(today) <= 0 ? 200 : 0) +
          (t.rock ? 10 : 0) +
          (t.focusDay != null && t.focusDay!.compareTo(today) <= 0 ? 60 : 0) +
          (u <= 0
              ? 50
              : u <= 2
              ? 34 - u * 4
              : u <= 7
              ? 16 - u
              : 0) +
          t.priority * 12;
    }

    final c = score(b).compareTo(score(a));
    if (c != 0) return c;
    final o = a.order.compareTo(b.order);
    return o != 0 ? o : a.id.compareTo(b.id);
  }

  Msg _reason(PlanTask t, String day, Energy e, bool afterOther, String today) {
    if (t.dueDay != null && day.compareTo(t.dueDay!) > 0) return const Msg('Past its due date, earliest free slot');
    if (afterOther) return const Msg('Right after the task it waits for');
    if (t.frogDay == day) return const Msg('Your frog goes first');
    if (t.dueDay == day) return const Msg('Due this day');
    if (t.focusDay == day) return const Msg('One of your priorities');
    if (t.energy != null && t.energy == e) {
      return switch (e) {
        Energy.high => const Msg('Needs focus, placed in your high-energy hours'),
        Energy.low => const Msg('Light task for a low-energy hour'),
        Energy.medium => const Msg('Matches your energy at this hour'),
      };
    }
    if (t.dueDay != null) return Msg('{n, plural, one{# day} other{# days}} before it is due', {'n': Day.diff(day, t.dueDay!)});
    if (t.priority == 3) return const Msg('High priority, first good slot');
    if (t.rock) return const Msg('Big rock, placed before the small tasks');
    return const Msg('First free slot that fits');
  }
}

class Capacity {
  const Capacity({required this.freeMin, required this.plannedMin, required this.moveIds});
  final int freeMin, plannedMin;

  /// Smallest set of flexible tasks to move so the day fits.
  final List<String> moveIds;
  int get overMin => math.max(0, plannedMin - freeMin);
  bool get overbooked => overMin > 0;
  Map<String, Object?> toJson() => {'freeMin': freeMin, 'plannedMin': plannedMin, 'overMin': overMin, 'moveIds': moveIds};

  static Capacity of({required PlanDay day, required List<PlanTask> tasks, int? nowMin}) {
    final w = nowMin == null ? day.window : Span(math.max(nowMin, day.window.start), day.window.end);
    final free = subtractSpans(w, day.busy).fold<int>(0, (s, e) => s + e.length);
    final planned = tasks.fold<int>(0, (s, t) => s + t.minutes);
    var over = planned - free;
    final move = <String>[];
    if (over > 0) {
      final flexible = tasks.where((t) => t.focusDay != day.day && (t.dueDay == null || t.dueDay!.compareTo(day.day) > 0)).toList()
        ..sort((a, b) {
          final p = a.priority.compareTo(b.priority);
          if (p != 0) return p;
          final m = b.minutes.compareTo(a.minutes);
          return m != 0 ? m : a.id.compareTo(b.id);
        });
      for (final t in flexible) {
        if (over <= 0) break;
        move.add(t.id);
        over -= t.minutes;
      }
    }
    return Capacity(freeMin: free, plannedMin: planned, moveIds: move);
  }
}

/// How long tasks really take compared with the user's estimates.
class EstimateLearning {
  const EstimateLearning(this.factor, this.samples);
  final double factor;
  final int samples;
  static const minSamples = 5;

  /// Median of actual / estimate. Null until there are enough timed tasks.
  static EstimateLearning? from(Iterable<({int estimate, int actual})> timed) {
    final r = [
      for (final t in timed)
        if (t.estimate > 0 && t.actual > 0) t.actual / t.estimate,
    ]..sort();
    if (r.length < minSamples) return null;
    final m = r.length ~/ 2;
    final median = r.length.isOdd ? r[m] : (r[m - 1] + r[m]) / 2;
    return EstimateLearning((median.clamp(0.3, 4.0) * 10).round() / 10, r.length);
  }

  /// Small differences are not worth a message.
  bool get worthTelling => (factor - 1).abs() >= 0.15;
  int apply(int minutes) => math.max(5, (minutes * factor / 5).round() * 5);
}

/// After this many postponements the app asks what should really happen with the task.
const stuckAfterPostponements = 3;
bool isStuck(Task t) => t.postponeCount - t.stuckHandledAt >= stuckAfterPostponements && t.status != TaskStatus.done;
