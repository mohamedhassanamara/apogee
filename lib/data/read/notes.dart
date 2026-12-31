import 'dart:math' as math;

import '../../domain/content/tools.dart';
import '../../domain/entities/entities.dart';
import '../../domain/habits/habits.dart';
import '../../domain/msg.dart';
import '../../domain/notify/planner.dart';
import '../../domain/routines/player.dart';
import '../../domain/sleep/sleep.dart';
import '../../domain/time/day.dart';
import '../commands/commands.dart';
import '../commands/game_commands.dart' show routineOn;
import 'views.dart';

/// Collects every reminder the app could send in the next days and lets [NotificationPlanner] choose.
class NoteBook {
  const NoteBook(this.app, {this.wakeNotes = false});
  final AppCommands app;

  /// True where AlarmKit is missing or refused: the wake alarm then arrives as a notification.
  final bool wakeNotes;
  static const daysAhead = 7;

  Future<List<PlannedNote>> plan() async {
    final c = app.clock, prefs = app.settings.current, today = c.today, now = c.now();
    final views = Views(app), store = app.store;
    final sleep = await views.sleepPlan(), age = prefs.age;
    final alarms = wakeNotes && sleep.alarmOn;
    if (!prefs.flag('notifyOn') && !alarms) return const [];
    final days = await views.days(today, Day.add(today, daysAhead - 1));
    final habits = await store.list<Habit>(where: 'archived_at IS NULL AND reminder_min IS NOT NULL');
    final logs = habits.isEmpty ? const <String, Map<String, HabitLog>>{} : await views.habitLogs(from: Day.add(today, -7));
    final steps = <String, List<RoutineStep>>{};
    for (final s in await store.list<RoutineStep>(order: 'sort_order')) {
      (steps[s.routineId] ??= []).add(s);
    }
    final ran = {
      for (final r in await store.list<RoutineRun>(where: "logical_day = ? AND status = 'done'", args: [today])) r.routineId,
    };
    final checks = {
      for (final k in await store.list<CheckIn>(where: 'logical_day = ?', args: [today])) k.kind,
    };
    final reviewed = await store.list<Review>(where: 'week_start = ? AND completed_at IS NOT NULL', args: [Day.weekStart(today)]);
    final out = <NoteCandidate>[];
    if (alarms) {
      for (final d in days) {
        final wake = SleepEngine.nightFor(sleep, d.day, age).wakeMin, checked = prefs.text('wakeCheckedDay') == d.day;
        for (final late in [0, if (sleep.wakeCheck != WakeCheck.none && !checked) 5]) {
          out.add(
            NoteCandidate(
              key: 'alarm',
              at: c.at(d.day, wake + late),
              title: late == 0 ? const Msg('Good morning') : const Msg('Still there?'),
              body: late == 0 ? Msg('It is {time}.', {'time': hhmm(wake)}) : const Msg('Open Apogee and finish the short wake check.'),
              priority: 3,
              isAlarm: true,
              payload: sleep.wakeCheck == WakeCheck.none ? '/today' : '/wake',
            ),
          );
        }
      }
    }
    for (final d in prefs.flag('notifyOn') ? days : const <DayPlan>[]) {
      final first = d.day == today;
      for (final s in d.slots) {
        final t = s.task;
        if (t != null && t.status != TaskStatus.done) {
          out.add(
            NoteCandidate(
              key: 'task:${t.id}',
              at: c.at(d.day, s.start),
              title: Msg('{title}', {'title': t.title}),
              body: Msg('Planned for {time}', {'time': hhmm(s.start)}),
              priority: t.focusDay != null || t.priority == 3 ? 2 : 1,
              actions: const ['done', 'snooze'],
              payload: '/task/${t.id}',
            ),
          );
        }
        final r = s.routine;
        if (r != null && prefs.tool(ToolKey.routines) && r.remind && routineOn(r, d.day) && !(first && ran.contains(r.id))) {
          out.add(
            NoteCandidate(
              key: 'routine:${r.id}',
              at: c.at(d.day, s.start),
              title: Msg('{title}', {'title': r.title}),
              body: Msg('{n, plural, one{# step} other{# steps}}, about {time}', {
                'n': steps[r.id]?.length ?? 0,
                'time': durationText((RoutinePlayer.totalSec(steps[r.id] ?? const [], RunVersion.full) / 60).ceil()),
              }),
              priority: 2,
              actions: const ['snooze'],
              payload: '/routine/${r.id}',
            ),
          );
        }
      }
      for (final h in prefs.tool(ToolKey.habits) ? habits : const <Habit>[]) {
        final mine = {for (final e in (logs[h.id] ?? const <String, HabitLog>{}).entries) e.key: e.value.level};
        if (mine[d.day] != null && (HabitEngine.counts(mine[d.day]!) || mine[d.day] == LogLevel.skipped)) continue;
        if (!HabitEngine.isScheduled(h, d.day, weekDone: HabitEngine.weekDone(mine, d.day))) continue;
        out.add(
          NoteCandidate(
            key: 'habit:${h.id}',
            at: c.at(d.day, h.reminderMin! < c.dayStartMin ? h.reminderMin! + 1440 : h.reminderMin!),
            title: Msg('{title}', {'title': h.title}),
            body: h.cue.isEmpty ? null : Msg('{cue}', {'cue': h.cue}),
            priority: 2,
            actions: const ['done', 'minimum', 'snooze'],
            payload: '/habit/${h.id}',
          ),
        );
      }
      final wake = SleepEngine.nightFor(sleep, d.day, age).wakeMin, windDown = 1440 + d.night.windDownOffset;
      if (prefs.flag('morningBrief') && !(first && checks.contains(CheckInKind.morning))) {
        out.add(
          NoteCandidate(
            key: 'morning',
            at: c.at(d.day, prefs['chooseMin'] as int? ?? wake + 15),
            title: const Msg('Choose your 3'),
            body: const Msg('What matters today? It takes less than a minute.'),
            payload: '/choose',
          ),
        );
      }
      if (prefs.flag('eveningBrief') && !(first && checks.contains(CheckInKind.evening))) {
        out.add(
          NoteCandidate(
            key: 'evening',
            at: c.at(d.day, windDown - 30),
            title: const Msg('Close the day'),
            body: const Msg('See what you finished and set up tomorrow.'),
            payload: '/close',
          ),
        );
      }
      if (prefs.flag('windDownNote') && prefs.tool(ToolKey.sleep)) {
        out.add(
          NoteCandidate(
            key: 'windDown',
            at: c.at(d.day, windDown),
            title: const Msg('Time to slow down'),
            body: Msg('Bedtime is at {time}.', {'time': hhmm(d.night.bedMin)}),
            payload: '/sleep',
          ),
        );
      }
      if (prefs.flag('reviewNote') && Day.weekday(d.day) == 7 && reviewed.isEmpty) {
        out.add(
          NoteCandidate(
            key: 'review',
            at: c.at(d.day, 1080),
            title: const Msg('Weekly Reset'),
            body: const Msg('Five minutes to look back and set up next week.'),
            payload: '/review',
          ),
        );
      }
    }
    final focus = (await store.list<FocusSession>(where: "status = 'running' AND count_up = 0")).firstOrNull;
    return NotificationPlanner(clock: c, maxPerDay: prefs.integer('notifyMax')).plan(
      out,
      now: now,
      isQuiet: (at) => isAsleep(sleep, age, c, at),
      focus: focus == null ? null : (focus.startedAt, FocusTimer.endsAt(focus)),
      sentToday: {for (final e in prefs.map('notesSent').entries) e.key: (e.value! as num).toInt()},
      ignored: {for (final e in prefs.map('ignored').entries) e.key: (e.value! as num).toInt()},
    );
  }

  /// Bedtime to wake time of the night around [at].
  static bool isAsleep(SleepPlan p, AgeBand age, LogicalClock c, int at) {
    final l = c.local(at), day = Day.ymd(l.year, l.month, l.day), m = l.hour * 60 + l.minute;
    final morning = SleepEngine.nightFor(p, day, age), next = SleepEngine.nightFor(p, Day.add(day, 1), age);
    return (m >= math.max(0, morning.bedOffset) && m < morning.wakeMin) || m >= 1440 + next.bedOffset;
  }

  /// Compares what was scheduled with what happened, counts silence, and remembers how much was sent.
  Future<void> settlePast() async {
    final prefs = app.settings.current, c = app.clock, now = c.now();
    final planned = (prefs['notesPlanned']! as List).cast<Map<dynamic, dynamic>>();
    final past = planned.where((p) => (p['at'] as num) <= now).toList();
    if (past.isEmpty) return;
    final ignored = {...prefs.map('ignored')}, sent = {...prefs.map('notesSent')};
    for (final p in past) {
      final day = c.dayOf((p['at'] as num).toInt());
      if (!(p['keys'] as List).contains('alarm')) sent[day] = ((sent[day] as num?) ?? 0) + 1;
      for (final k in (p['keys'] as List).cast<String>()) {
        ignored[k] = await _answered(k, day) ? 0 : ((ignored[k] as num?) ?? 0) + 1;
      }
    }
    sent.removeWhere((d, _) => Day.diff(d, c.today) > 2);
    ignored.removeWhere((_, v) => v == 0);
    await app.settings.set('ignored', ignored);
    await app.settings.set('notesSent', sent);
    await app.settings.set('notesPlanned', [...planned.where((p) => !past.contains(p))]);
  }

  Future<bool> _answered(String key, String day) async {
    final [kind, ...rest] = key.split(':');
    final id = rest.join(':');
    final n = switch (kind) {
      'habit' => await app.store.scalar('SELECT COUNT(*) FROM habit_logs WHERE habit_id = ? AND logical_day = ? AND deleted_at IS NULL', [
        id,
        day,
      ]),
      'routine' => await app.store.scalar('SELECT COUNT(*) FROM routine_runs WHERE routine_id = ? AND logical_day = ?', [id, day]),
      'morning' || 'evening' => await app.store.scalar('SELECT COUNT(*) FROM check_ins WHERE kind = ? AND logical_day = ?', [kind, day]),
      'review' => await app.store.scalar('SELECT COUNT(*) FROM reviews WHERE week_start = ? AND completed_at IS NOT NULL', [
        Day.weekStart(day),
      ]),
      // A task comes once, and the wind-down line is information. Neither can be "ignored".
      _ => 1,
    };
    return n > 0;
  }
}
