import '../msg.dart';
import '../time/day.dart';

/// A reminder the app would like to send.
class NoteCandidate {
  const NoteCandidate({
    required this.key,
    required this.at,
    required this.title,
    this.body,
    this.priority = 1,
    this.isAlarm = false,
    this.actions = const [],
    this.payload,
  });

  /// Stable per reminder, for example `habit:{id}`. Used to count ignored ones.
  final String key;
  final int at;
  final Msg title;
  final Msg? body;

  /// 0 nice to have, 1 normal, 2 important, 3 asked for at this exact time.
  final int priority;
  final bool isAlarm;

  /// done, snooze, minimum
  final List<String> actions;
  final String? payload;
}

class PlannedNote {
  const PlannedNote(this.items);
  final List<NoteCandidate> items;
  NoteCandidate get lead => items.first;
  int get at => lead.at;
  bool get merged => items.length > 1;
}

/// The one place that decides what the phone may say and when.
class NotificationPlanner {
  const NotificationPlanner({
    required this.clock,
    this.maxPerDay = 6,
    this.mergeWindowMin = 10,
    this.systemLimit = 60,
    this.ignoreLimit = 5,
  });
  final LogicalClock clock;
  final int maxPerDay, mergeWindowMin, ignoreLimit;

  /// iOS keeps 64 pending requests. Four stay free for timers.
  final int systemLimit;

  List<PlannedNote> plan(
    List<NoteCandidate> wanted, {
    required int now,
    required bool Function(int at) isQuiet,
    (int, int)? focus,
    Map<String, int> sentToday = const {},
    Map<String, int> ignored = const {},
  }) {
    final alarms = wanted.where((c) => c.isAlarm && c.at > now).toList()..sort((a, b) => a.at.compareTo(b.at));
    final rest =
        wanted
            .where(
              (c) =>
                  !c.isAlarm &&
                  c.at > now &&
                  !isQuiet(c.at) &&
                  !(focus != null && c.at >= focus.$1 && c.at < focus.$2) &&
                  (ignored[c.key] ?? 0) < ignoreLimit,
            )
            .toList()
          ..sort((a, b) => a.at != b.at ? a.at.compareTo(b.at) : b.priority.compareTo(a.priority));

    final groups = <List<NoteCandidate>>[];
    for (final c in rest) {
      if (groups.isNotEmpty &&
          c.at - groups.last.first.at <= mergeWindowMin * 60000 &&
          clock.dayOf(c.at) == clock.dayOf(groups.last.first.at)) {
        groups.last.add(c);
      } else {
        groups.add([c]);
      }
    }
    int weight(List<NoteCandidate> g) => g.fold(0, (m, c) => c.priority > m ? c.priority : m) * 10 + g.length;
    final byDay = <String, List<List<NoteCandidate>>>{};
    for (final g in groups) {
      (byDay[clock.dayOf(g.first.at)] ??= []).add(g);
    }
    final kept = <PlannedNote>[];
    byDay.forEach((day, list) {
      final room = maxPerDay - (sentToday[day] ?? 0);
      if (room <= 0) return;
      final best = [...list]..sort((a, b) => weight(b) != weight(a) ? weight(b).compareTo(weight(a)) : a.first.at.compareTo(b.first.at));
      kept.addAll(best.take(room).map(PlannedNote.new));
    });
    kept.sort((a, b) => a.at.compareTo(b.at));
    final a = alarms.take(systemLimit).map((c) => PlannedNote([c]));
    return [...a, ...kept.take(systemLimit - a.length)]..sort((x, y) => x.at.compareTo(y.at));
  }

  /// Reminders ignored often enough to ask whether they should move or go.
  Iterable<String> needsReview(Map<String, int> ignored) => ignored.entries.where((e) => e.value >= ignoreLimit).map((e) => e.key);
}
