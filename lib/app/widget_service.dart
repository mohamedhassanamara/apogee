import 'dart:async';
import 'dart:convert';

import '../core/i18n/tr.dart';
import '../data/commands/clarity_commands.dart' show calmTaskId;
import '../data/commands/commands.dart';
import '../data/errors.dart';
import '../data/read/now.dart';
import '../data/read/views.dart';
import '../domain/entities/entities.dart';
import '../domain/habits/habits.dart';
import '../domain/routines/player.dart';
import '../domain/time/day.dart';
import '../platform/device.dart';

/// Everything the widgets show, worked out ahead for today and tomorrow, because iOS draws them while the app sleeps.
abstract final class WidgetSnapshot {
  static Future<Map<String, Object?>> build(AppCommands app) async {
    final clock = app.clock, today = clock.today, next = Day.add(today, 1), views = Views(app);
    final station = await views.station(), plans = await views.days(today, next), logs = await views.habitLogs(from: Day.add(today, -7));
    final habits = await app.store.list<Habit>(where: 'archived_at IS NULL', order: 'sort_order');
    final summary = (await app.store.list<DaySummary>(where: 'logical_day = ?', args: [today])).firstOrNull;
    // With the app lock on, a widget never shows what is behind it.
    final hidden = app.settings.current.flag('faceId');
    return {
      'v': 1,
      'hidden': hidden,
      'streak': station.streak.current,
      'secured': summary?.qualified ?? false,
      'days': [for (final plan in plans) await _day(app, plan, today: plan.day == today, hidden: hidden, habits: habits, logs: logs)],
      'texts': {
        'today': tr('Today'),
        'habits': tr('Habits'),
        'open': tr('Open Apogee to see your day'),
        'locked': tr('Hidden while Apogee is locked'),
        'free': tr('Nothing is waiting'),
        'noHabits': tr('No habits today'),
        'priorities': tr('done'),
        'kept': tr('kept'),
        'days': tr('{n, plural, =0{No streak yet} one{day streak} other{days streak}}', {'n': station.streak.current}),
        'secured': tr('Today counts'),
        'notYet': tr('Today is still open'),
        'keep': tr('Keep {title}'),
        'undo': tr('Take back {title}'),
        'paused': tr('Paused'),
        'over': tr('Time is up'),
        'left': tr('left'),
      },
    };
  }

  static Future<Map<String, Object?>> _day(
    AppCommands app,
    DayPlan plan, {
    required bool today,
    required bool hidden,
    required List<Habit> habits,
    required Map<String, Map<String, HabitLog>> logs,
  }) async {
    final clock = app.clock, day = plan.day, store = app.store;
    final priorities = await store.list<Task>(
      where: today ? "focus_day = ?1 OR (focus_day < ?1 AND status = 'todo')" : 'focus_day = ?1',
      args: [day],
      order: "status = 'done', priority DESC, sort_order",
    );
    final due = [
      for (final h in habits)
        if ((logs[h.id]?[day]) != null ||
            HabitEngine.isScheduled(h, day, weekDone: HabitEngine.weekDone({...?logs[h.id]?.map((k, v) => MapEntry(k, v.level))}, day)))
          h,
    ];
    final moments = await _moments(app, plan, priorities, today: today);
    final list = [
      for (final s in plan.slots)
        if (const {'task', 'routine', 'block'}.contains(s.kind) && s.task?.status != TaskStatus.done)
          {'title': s.title, 'time': hhmm(s.start), 'end': clock.at(day, s.end)},
      for (final t in plan.untimed)
        if (t.status == TaskStatus.todo) {'title': t.title, 'time': '', 'end': null},
    ];
    return {
      'day': day,
      'from': clock.at(day, clock.dayStartMin),
      'to': clock.at(Day.add(day, 1), clock.dayStartMin),
      'done': priorities.where((t) => t.status == TaskStatus.done).length,
      'total': priorities.length,
      'moments': hidden ? const <Object?>[] : moments,
      'list': hidden ? const <Object?>[] : list.take(12).toList(),
      'habits': [
        for (final h in due)
          if (logs[h.id]?[day]?.level != LogLevel.skipped)
            {
              'id': h.id,
              'title': hidden ? '' : h.title,
              'icon': h.icon,
              'color': h.color,
              'done': logs[h.id]?[day] != null && HabitEngine.counts(logs[h.id]![day]!.level),
              // The others fill themselves from workouts, books or focus.
              'tap': !hidden && h.source == HabitSource.manual,
            },
      ],
    };
  }

  /// What the Next Action widget says from which moment on.
  static Future<List<Map<String, Object?>>> _moments(AppCommands app, DayPlan plan, List<Task> priorities, {required bool today}) async {
    final clock = app.clock, store = app.store, day = plan.day;
    final checks = {
      for (final c in await store.list<CheckIn>(where: 'logical_day = ?', args: [day])) c.kind,
    };
    final before = !today
        ? null
        : (await store.list<CheckIn>(where: "logical_day = ? AND kind = 'evening'", args: [Day.add(day, -1)])).firstOrNull;
    final any = await store.scalar("SELECT EXISTS(SELECT 1 FROM tasks WHERE status IN ('todo','inbox') AND deleted_at IS NULL)") == 1;
    final focus = !today ? null : (await store.list<FocusSession>(where: "status IN ('running','paused')")).firstOrNull;
    final run = !today ? null : (await store.list<RoutineRun>(where: "status IN ('running','paused')")).firstOrNull;
    final first = today ? clock.logicalMinuteOf(clock.now()) : clock.dayStartMin, last = 1440 + clock.dayStartMin;
    // A counting timer ends by itself, so what comes after it can be told already.
    final free = focus == null || focus.countUp || focus.pausedAt != null ? null : clock.logicalMinuteOf(FocusTimer.endsAt(focus));
    final window = plan.planDay.window;
    final at = {
      first,
      ?free,
      for (final s in plan.slots) ...[s.start - 10, s.start, s.end],
      window.start - 90,
      14 * 60,
      window.end - 60,
    }.where((m) => m >= first && m < last).toList()..sort();
    final out = <Map<String, Object?>>[];
    for (final m in at) {
      final timing = focus != null && (free == null || m < free);
      final item = resolveNow(
        plan: plan,
        minute: m,
        chosen: priorities,
        launched: checks.contains(CheckInKind.morning),
        closed: checks.contains(CheckInKind.evening),
        suggested: before?.nextTaskId,
        calm: today ? calmTaskId(app.settings.current.map('calm'), day) : null,
        anyTasks: any,
        focus: timing ? focus : null,
        run: run,
      );
      final say = await _say(app, item);
      if (out.isNotEmpty && jsonEncode({...out.last, 'at': 0}) == jsonEncode({...say, 'at': 0})) continue;
      out.add({...say, 'at': clock.at(day, m)});
    }
    return out;
  }

  static Future<Map<String, Object?>> _say(AppCommands app, NowItem n) async {
    final s = n.slot, t = n.task;
    final (String label, String title, String detail, String path) = switch (n.kind) {
      NowKind.focus => (
        tr('In session'),
        await focusTitle(app, n.focus!),
        n.focus!.pausedAt != null
            ? tr('Paused')
            : (n.focus!.countUp ? tr('Running') : tr('until {time}', {'time': hhmm(app.clock.minuteOf(FocusTimer.endsAt(n.focus!)))})),
        '/focus',
      ),
      NowKind.run => (
        tr('In progress'),
        (await app.store.get<Routine>(n.run!.routineId))?.title ?? tr('Routine'),
        tr('Step {n}', {'n': n.run!.stepIndex + 1}),
        '/player',
      ),
      NowKind.capture => (tr('Start here'), tr('Write down one thing you want done'), '', '/today'),
      NowKind.choose => (tr('Your day'), tr('Choose your 3'), '', '/choose'),
      NowKind.task => (
        tr('Do this now'),
        t!.title,
        s != null
            ? tr('planned for {time}', {'time': hhmm(s.start)})
            : (t.estimateMin == null ? '' : tr('about {time}', {'time': durationText(t.estimateMin!)})),
        '/today',
      ),
      NowKind.done => (tr('Well done'), tr('Everything you chose is finished'), '', '/today'),
      NowKind.close => (tr('Evening'), tr('Close the day'), '', '/close'),
      NowKind.closed => (tr('Day closed'), tr('That was enough for today'), '', '/today'),
    };
    return {'at': 0, 'kind': n.kind.name, 'label': label, 'title': title, 'detail': detail, 'path': path};
  }
}

Future<String> focusTitle(AppCommands app, FocusSession f) async {
  final task = f.taskId == null ? null : await app.store.get<Task>(f.taskId!);
  if (task != null) return task.title;
  final book = f.bookId == null ? null : await app.store.get<Book>(f.bookId!);
  return book?.title ?? (f.intention.isEmpty ? tr('Session') : f.intention);
}

/// Taps on habit buttons wait in the App Group until the app runs, then become ordinary commands.
/// The id of a tap is the operation id, so a tap can never count twice.
Future<void> applyWidgetTaps(AppCommands app) async {
  final raw = await Device.call<String>('widgetTaps');
  final taps = raw == null ? const <Object?>[] : jsonDecode(raw) as List;
  if (taps.isEmpty) return;
  final done = <String>[];
  for (final x in taps) {
    final t = (x! as Map).cast<String, Object?>(), id = t['habit'], day = t['day'], op = t['op']! as String;
    try {
      final log = (await app.store.list<HabitLog>(where: 'habit_id = ? AND logical_day = ?', args: [id, day])).firstOrNull;
      final kept = log != null && HabitEngine.counts(log.level), wanted = t['on'] == true;
      if (kept != wanted) await app.run(wanted ? 'habit.log' : 'habit.clear', {'id': id, 'day': day}, op);
    } on AppError {
      // The habit was removed in the meantime.
    }
    done.add(op);
  }
  await Device.call<void>('widgetTapsDone', done);
}

/// Keeps the widgets and the timer on the Lock Screen equal to the database.
class WidgetService {
  WidgetService(this.app);
  final AppCommands app;
  StreamSubscription<LiveUpdate>? _sub;
  Timer? _soon;
  Future<void> _chain = Future.value();
  String? _last, _lastFocus;

  Future<void> start() async {
    _sub = app.live.listen((u) {
      if (u.changes.any((c) => c.type == 'focusSession') || u.events.any((e) => const {'restored', 'wiped'}.contains(e.kind))) {
        unawaited(_run(_focus));
      }
      _soon?.cancel();
      _soon = Timer(const Duration(milliseconds: 600), () => unawaited(_run(_widgets)));
    });
    await refresh();
  }

  /// Also when the app leaves the screen, so a widget is right the moment it is seen.
  Future<void> refresh() async {
    await _run(_focus);
    await _run(_widgets);
  }

  Future<void> _run(Future<void> Function() f) => _chain = _chain.then((_) => f(), onError: (_) => f());

  Future<void> _widgets() async {
    _soon?.cancel();
    final json = jsonEncode(await WidgetSnapshot.build(app));
    if (json == _last) return;
    await Device.call<void>('widgetWrite', json);
    _last = json;
  }

  Future<void> _focus() async {
    final f = (await app.store.list<FocusSession>(where: "status IN ('running','paused')", order: 'started_at DESC')).firstOrNull;
    final now = app.clock.now();
    final state = f == null
        ? null
        : {
            'id': f.id,
            'title': app.settings.current.flag('faceId') ? tr('Session') : await focusTitle(app, f),
            'countUp': f.countUp,
            'start': f.startedAt + f.pausedMs,
            'end': FocusTimer.endsAt(f),
            // A paused timer stands still, so it is sent as a number.
            'pausedSec': f.pausedAt == null ? null : (f.countUp ? FocusTimer.elapsedMs(f, now) ~/ 1000 : FocusTimer.remainingSec(f, now)),
            'paused': tr('Paused'),
            'over': tr('Time is up'),
            'label': tr('In session'),
          };
    final key = jsonEncode(state);
    if (key == _lastFocus) return;
    await Device.call<void>('liveFocus', state);
    _lastFocus = key;
  }

  void dispose() {
    unawaited(_sub?.cancel());
    _soon?.cancel();
  }
}

/// Only pages of this app, whatever arrives.
String? widgetPath(String? path) => path != null && RegExp(r'^/[a-z]+(/[A-Za-z0-9-]+)?$').hasMatch(path) ? path : null;
