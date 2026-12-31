import 'dart:math' as math;

import '../../domain/entities/entities.dart';
import '../../domain/game/economy.dart';
import '../../domain/routines/player.dart';
import '../errors.dart';
import 'commands.dart';
import 'entity_commands.dart';
import 'game_commands.dart';
import 'habit_commands.dart';
import 'reward_rules.dart';
import 'task_commands.dart';

Future<List<RoutineStep>> stepsOf(Tx tx, String routineId) =>
    tx.store.list<RoutineStep>(where: 'routine_id = ?', args: [routineId], order: 'sort_order');
Future<FocusSession?> activeFocus(Tx tx) async =>
    (await tx.store.list<FocusSession>(where: "status IN ('running','paused')", order: 'started_at DESC', limit: 1)).firstOrNull;
Future<RoutineRun?> activeRun(Tx tx) async =>
    (await tx.store.list<RoutineRun>(where: "status IN ('running','paused')", order: 'started_at DESC', limit: 1)).firstOrNull;

Future<void> _finishRun(Tx tx, RoutineRun run) async {
  final routine = await tx.need<Routine>(run.routineId);
  if (!RoutinePlayer.earned(run)) return;
  tx.touchedDays.add(run.logicalDay);
  // One payment per routine and day. A full run after a short one tops it up.
  final paid = await tx.store.scalar('SELECT COALESCE(SUM(amount), 0) FROM ledger WHERE base_key = ?', [
    'routine:${routine.id}:${run.logicalDay}',
  ]);
  final xp = run.version == RunVersion.full ? Economy.routineFull : Economy.routineShort;
  if (xp > paid) await pay(tx, 'routine:${routine.id}:${run.logicalDay}', xp, day: run.logicalDay, reason: 'routine', refId: routine.id);
  if (routine.kind == RoutineKind.morning && tx.clock.minuteOf(tx.now) < 420) await tx.mark('early:${run.id}');
  tx.emit('routineDone', {'id': routine.id, 'title': routine.title, 'kind': routine.kind.name});
}

Future<FocusSession> startFocus(Tx tx, Map<String, Object?> d, {String? id}) async {
  if (await activeFocus(tx) != null) throw const NotAllowed('A focus session is already running.');
  final a = Args(d);
  final planned = a.optInt('plannedMin', min: 1, max: 240) ?? 25;
  for (final (k, type) in const [('taskId', 'task'), ('bookId', 'book'), ('projectId', 'project')]) {
    if (d[k] != null && await tx.store.getByType(type, d[k]! as String) == null) throw InvalidInput('$k does not exist', k);
  }
  return tx.put(
    FocusSession(
      id: id ?? tx.newId(),
      logicalDay: tx.today,
      taskId: a.optStr('taskId'),
      bookId: a.optStr('bookId'),
      projectId: a.optStr('projectId'),
      countUp: a.flag('countUp'), //
      plannedMin: planned,
      breakMin: a.optInt('breakMin', min: 0, max: 60) ?? 5,
      intention: a.optStr('intention', max: 500) ?? '',
      deep: a.flag('deep', or: true),
      startedAt: tx.now,
    ),
  );
}

/// Ends a session at [at] and books everything that hangs on it: XP, task time, reading and habits.
/// Settling the same session again only books the difference, so nothing is ever counted twice.
Future<FocusSession> _settleFocus(
  Tx tx,
  FocusSession s, {
  required int at,
  FocusOutcome? outcome,
  int distractions = 0,
  bool finishTask = false,
  double? position,
}) async {
  final old = await tx.store.get<FocusSession>(s.id);
  final before = old != null && old.status == RunStatus.done ? old.focusedMin : 0;
  final min = FocusTimer.focusedMin(s.copyWith(endedAt: at), at);
  // The end is when the timer ran out, even if the phone was opened hours later.
  final end = s.countUp ? at : math.min(at, FocusTimer.endsAt(s));
  final done = await tx.put(
    s.copyWith(
      status: RunStatus.done,
      endedAt: math.max(end, s.startedAt),
      pausedAt: null,
      focusedMin: min,
      outcome: outcome,
      distractions: distractions,
    ),
  );
  final others = await tx.store.scalar(
    "SELECT COALESCE(SUM(focused_min), 0) FROM focus_sessions WHERE logical_day = ? AND status = 'done' AND id <> ? AND deleted_at IS NULL",
    [s.logicalDay, s.id],
  );
  final payable = math.max(0, math.min(min, Economy.paidFocusMinPerDay - others.toInt()));
  await pay(tx, 'focus:${s.id}', Economy.focusXp(payable), day: s.logicalDay, reason: 'focus', refId: s.id);
  tx.touchedDays.add(s.logicalDay);
  if (s.taskId != null) {
    final t = await tx.store.get<Task>(s.taskId!);
    if (t != null) {
      final u = await tx.put(t.copyWith(actualMin: math.max(0, t.actualMin + min - before)));
      if (finishTask) {
        final late = tx.now - done.endedAt! > 60000 && at != tx.now;
        await completeTask(tx, u, day: late ? tx.clock.dayOf(done.endedAt!) : null, at: late ? done.endedAt : null, workedMin: min);
      }
    }
  }
  if (s.bookId != null) {
    final id = 'focus-${s.id}', read = await tx.store.get<ReadingSession>(id);
    final b = await tx.store.get<Book>(s.bookId!);
    if (read != null) {
      if (read.minutes != min) await tx.put(read.copyWith(minutes: min, endedAt: done.endedAt));
      await syncSourceHabits(tx, HabitSource.reading, read.logicalDay);
    } else if (b != null && min > 0) {
      await _saveReading(tx, b, startedAt: s.startedAt, endedAt: at, minutes: min, to: position ?? b.position, id: id);
    }
  }
  await syncSourceHabits(tx, HabitSource.focus, s.logicalDay);
  tx.emit('focusDone', {'minutes': min, 'outcome': outcome?.name});
  return done;
}

/// Takes a session out of the books because the person said the other one is right.
Future<void> _setAside(Tx tx, FocusSession s) async {
  final booked = s.status == RunStatus.done ? s.focusedMin : 0;
  await tx.put(s.copyWith(status: RunStatus.abandoned, endedAt: s.endedAt ?? tx.now, pausedAt: null, focusedMin: 0));
  await pay(tx, 'focus:${s.id}', 0, day: s.logicalDay, reason: 'focus', refId: s.id);
  tx.touchedDays.add(s.logicalDay);
  final t = s.taskId == null ? null : await tx.store.get<Task>(s.taskId!);
  if (t != null && booked > 0) await tx.put(t.copyWith(actualMin: math.max(0, t.actualMin - booked)));
  final read = await tx.store.get<ReadingSession>('focus-${s.id}');
  if (read != null && read.deletedAt == null) {
    await tx.trash(read);
    await syncSourceHabits(tx, HabitSource.reading, read.logicalDay);
  }
  await syncSourceHabits(tx, HabitSource.focus, s.logicalDay);
}

/// A session the laptop ran while the phone was away, with its real times.
/// The laptop sends what the session looks like now, so sending it again changes nothing.
Future<Object?> _syncFocus(Tx tx, Args a) async {
  tx.undoable = false;
  const slack = 60000, maxAge = 30 * 86400000;
  final now = tx.now, d = Args(a.map('session'));
  final id = d.str('id', max: 60);
  int moment(String k) {
    final v = d.integer(k, min: 0);
    if (v > now + slack) throw InvalidInput('This session is in the future. Check the clock of the laptop.', k);
    return math.min(v, now);
  }

  final old = await tx.store.get<FocusSession>(id);
  if (old != null && old.deletedAt != null) return old.toJson();
  final start = old?.startedAt ?? moment('startedAt');
  if (start < now - maxAge) throw const InvalidInput('This session is more than 30 days old.', 'startedAt');
  final status = d.choice('status', RunStatus.values);
  final ended = status == RunStatus.done || status == RunStatus.abandoned ? moment('endedAt') : null;
  final paused = status == RunStatus.paused ? moment('pausedAt') : null;
  final pausedMs = d.optInt('pausedMs', min: 0) ?? 0;
  if ((ended ?? paused ?? now) - start - pausedMs < -slack) {
    throw const InvalidInput('The times of this session do not fit together.', 'pausedMs');
  }

  // Something the session points to may be gone by now. The minutes still count.
  Future<String?> link(String k, String type) async {
    final v = d.optStr(k, max: 80);
    final e = v == null ? null : await tx.store.getByType(type, v);
    return e == null || e.deletedAt != null ? null : v;
  }

  final base =
      old ??
      FocusSession(
        id: id,
        logicalDay: tx.clock.dayOf(start),
        taskId: await link('taskId', 'task'),
        bookId: await link('bookId', 'book'),
        projectId: await link('projectId', 'project'),
        countUp: d.flag('countUp'),
        breakMin: d.optInt('breakMin', min: 0, max: 60) ?? 5,
        intention: d.optStr('intention', max: 500) ?? '',
        deep: d.flag('deep', or: true),
        startedAt: start,
      );
  final mine = base.copyWith(
    plannedMin: d.optInt('plannedMin', min: 1, max: 240) ?? base.plannedMin,
    status: status,
    pausedAt: paused,
    pausedMs: pausedMs,
    endedAt: ended,
  );
  final finishTask = a.flag('completeTask');
  final alone = old == null || a.optInt('revision') == old.revision;
  if (!alone && !FocusMerge.awayWins(old, mine, a.optInt('changedAt') ?? 0, now)) {
    // "Task done" stays true, whoever stopped the timer first.
    final t = finishTask && old.taskId != null ? await tx.store.get<Task>(old.taskId!) : null;
    if (t != null) await completeTask(tx, t, day: old.logicalDay, at: old.endedAt, workedMin: old.focusedMin);
    return old.toJson();
  }
  if (status == RunStatus.abandoned) {
    if (old == null) return null;
    return (await tx.put(old.copyWith(status: status, endedAt: ended, pausedAt: null))).toJson();
  }

  final replace = a.raw['replace'] == null ? const <String>[] : a.strings('replace', max: 50);
  final open = status == RunStatus.running || status == RunStatus.paused;
  final near = await tx.store.list<FocusSession>(
    where: "id <> ? AND status <> 'abandoned' AND (status <> 'done' OR (started_at < ? AND ended_at > ?))",
    args: [id, ended ?? now, start],
    order: 'started_at',
  );
  for (final o in near) {
    if (FocusMerge.overlaps(o, mine, now)) {
      if (!replace.contains(o.id)) {
        throw Conflict('focusSession', o.id, o.revision, {
          'startedAt': (current: o.startedAt, wanted: start),
          'endedAt': (current: FocusMerge.endOf(o, now), wanted: FocusMerge.endOf(mine, now)),
          'focusedMin': (current: FocusTimer.focusedMin(o, now), wanted: FocusTimer.focusedMin(mine, now)),
        });
      }
      await _setAside(tx, o);
    } else if (open && o.status != RunStatus.done) {
      // Its time was up before this one began and nobody answered. Only one timer can run.
      await _settleFocus(tx, o, at: FocusTimer.endsAt(o));
    }
  }
  final saved = open
      ? await tx.put(mine)
      : await _settleFocus(
          tx,
          mine,
          at: ended!,
          outcome: d.optChoice('outcome', FocusOutcome.values),
          distractions: old?.distractions ?? 0,
          finishTask: finishTask,
        );
  for (final day in {...tx.touchedDays}) {
    await resettleDay(tx, day);
  }
  tx.say(open ? 'Focus session taken over from the laptop' : 'Focus session from the laptop saved');
  return saved.toJson();
}

void registerSessions(Map<String, CommandSpec> r) {
  // ---- routines -------------------------------------------------------------------------------
  r['routine.save'] = CommandSpec((tx, a) async {
    final id = a.optStr('id');
    final data = a.map('data');
    final existing = id == null ? null : await tx.store.get<Routine>(id);
    final routine = existing == null
        ? await createEntity<Routine>(tx, {
            'sortOrder': await tx.store.scalar('SELECT COALESCE(MAX(sort_order), 0) + 1 FROM routines'),
            ...data,
          }, id: id)
        : await patchEntity(tx, 'routine', existing.id, data, revision: a.optInt('revision')) as Routine;
    if (a.raw['steps'] != null) {
      final old = {for (final s in await stepsOf(tx, routine.id)) s.id: s};
      final keepIds = <String>{};
      for (final (i, s) in a.maps('steps', max: 100).indexed) {
        final sid = s['id'] as String?;
        final clean = validatePatch(
          entitySpecs['routineStep']!,
          {...s}..removeWhere((k, _) => !editable['routineStep']!.contains(k)),
          allowed: editable['routineStep'],
        );
        clean
          ..['routineId'] = routine.id
          ..['sortOrder'] = i.toDouble();
        if (clean['title'] == null) throw const InvalidInput('Every step needs a name', 'steps');
        final sec = clean['durationSec'] as int? ?? 300;
        if (sec < 5 || sec > 14400) throw const InvalidInput('A step lasts 5 seconds to 4 hours', 'steps');
        final prev = sid == null ? null : old[sid];
        final step = await tx.put(RoutineStep.fromJson({...?prev?.toJson(), ...clean, 'id': prev?.id ?? tx.newId()}));
        keepIds.add(step.id);
      }
      for (final s in old.values) {
        if (!keepIds.contains(s.id)) await tx.trash(s);
      }
    }
    tx.say('Routine saved');
    return routine.toJson();
  });

  r['routine.start'] = CommandSpec((tx, a) async {
    final routine = await tx.need<Routine>(a.raw['id']);
    final running = await activeRun(tx);
    if (running != null) await tx.put(running.copyWith(status: RunStatus.abandoned, endedAt: tx.now));
    final version = a.optChoice('version', RunVersion.values) ?? RunVersion.full;
    if (RoutinePlayer.stepsFor(await stepsOf(tx, routine.id), version).isEmpty) throw const NotAllowed('This routine has no steps yet.');
    tx.undoable = false;
    return (await tx.put(
      RoutineRun(
        id: a.optStr('runId') ?? tx.newId(),
        routineId: routine.id,
        logicalDay: tx.today,
        version: version,
        startedAt: tx.now,
        stepStartedAt: tx.now,
      ),
    )).toJson();
  });

  Future<RoutineRun> run(Tx tx, Args a) async {
    tx.undoable = false;
    final x = a.raw['runId'] == null ? await activeRun(tx) : await tx.need<RoutineRun>(a.raw['runId']);
    if (x == null || x.status == RunStatus.done || x.status == RunStatus.abandoned) throw const NotAllowed('This routine is not running.');
    return x;
  }

  r['routine.pause'] = CommandSpec((tx, a) async => (await tx.put(RoutinePlayer.pause(await run(tx, a), tx.now))).toJson());
  r['routine.resume'] = CommandSpec((tx, a) async => (await tx.put(RoutinePlayer.resume(await run(tx, a), tx.now))).toJson());
  r['routine.extend'] = CommandSpec(
    (tx, a) async => (await tx.put(RoutinePlayer.extend(await run(tx, a), a.optInt('sec', min: -3600, max: 3600) ?? 60))).toJson(),
  );
  r['routine.next'] = CommandSpec((tx, a) async {
    final x = await run(tx, a);
    // The caller names the step it saw, so a double tap or a retry cannot skip two.
    final seen = a.optInt('step');
    if (seen != null && seen != x.stepIndex) return x.toJson();
    final done = a.flag('done', or: true);
    final steps = await stepsOf(tx, x.routineId);
    final list = RoutinePlayer.stepsFor(steps, x.version);
    final habitId = x.stepIndex < list.length ? list[x.stepIndex].habitId : null;
    final n = await tx.put(RoutinePlayer.advance(x, steps, tx.now, done: done));
    if (done && habitId != null) {
      final h = await tx.store.get<Habit>(habitId);
      if (h != null && h.archivedAt == null) {
        final had = (await tx.store.list<HabitLog>(where: 'habit_id = ? AND logical_day = ?', args: [h.id, tx.today])).firstOrNull;
        if (had == null || (had.level != LogLevel.normal && had.level != LogLevel.minimum)) {
          final value = h.type == HabitType.duration
              ? math.max(h.minTarget, list[x.stepIndex].durationSec / 60)
              : (h.type == HabitType.count ? h.target : 1.0);
          await logHabit(tx, h, tx.today, value);
        }
      }
    }
    if (n.status == RunStatus.done) await _finishRun(tx, n);
    return n.toJson();
  });
  r['routine.abandon'] = CommandSpec(
    (tx, a) async => (await tx.put((await run(tx, a)).copyWith(status: RunStatus.abandoned, endedAt: tx.now))).toJson(),
  );

  // ---- focus ----------------------------------------------------------------------------------
  r['focus.start'] = CommandSpec((tx, a) async {
    tx.undoable = false;
    return (await startFocus(tx, a.raw, id: a.optStr('id'))).toJson();
  });
  Future<FocusSession> focus(Tx tx) async {
    tx.undoable = false;
    return await activeFocus(tx) ?? (throw const NotAllowed('No focus session is running.'));
  }

  r['focus.pause'] = CommandSpec((tx, a) async => (await tx.put(FocusTimer.pause(await focus(tx), tx.now))).toJson());
  r['focus.resume'] = CommandSpec((tx, a) async => (await tx.put(FocusTimer.resume(await focus(tx), tx.now))).toJson());
  r['focus.extend'] = CommandSpec((tx, a) async {
    final s = await focus(tx);
    return (await tx.put(s.copyWith(plannedMin: math.min(240, s.plannedMin + (a.optInt('min', min: 1, max: 60) ?? 5))))).toJson();
  });
  r['focus.finish'] = CommandSpec((tx, a) async {
    final s = await focus(tx);
    final done = await _settleFocus(
      tx,
      s,
      at: tx.now,
      outcome: a.optChoice('outcome', FocusOutcome.values),
      distractions: a.optInt('distractions', min: 0, max: 999) ?? 0,
      finishTask: a.flag('completeTask'),
      position: a.optNumber('position'),
    );
    return done.toJson();
  });
  r['focus.cancel'] = CommandSpec((tx, a) async {
    final s = await focus(tx);
    return (await tx.put(s.copyWith(status: RunStatus.abandoned, endedAt: tx.now, pausedAt: null))).toJson();
  });
  r['focus.sync'] = CommandSpec(_syncFocus);

  // ---- reading --------------------------------------------------------------------------------
  r['book.create'] = CommandSpec((tx, a) async {
    final d = {...a.map('data')};
    final status = rEnum(BookStatus.values, d.remove('status')) ?? BookStatus.want;
    final position = rDouble(d.remove('position')) ?? 0;
    final b = await createEntity<Book>(tx, d, id: a.optStr('id'));
    tx.say('Book added');
    return (await tx.put(b.copyWith(status: status, position: position, startedDay: status == BookStatus.reading ? tx.today : null)))
        .toJson();
  });
  r['book.status'] = CommandSpec((tx, a) async {
    final b = await tx.need<Book>(a.raw['id']);
    await _bookStatus(tx, b, a.choice('status', BookStatus.values));
    tx.say('Library updated');
    return null;
  });
  r['reading.log'] = CommandSpec((tx, a) async {
    final b = await tx.need<Book>(a.raw['bookId']);
    final minutes = a.integer('minutes', min: 0, max: 1440);
    await _saveReading(
      tx,
      b,
      startedAt: tx.now - minutes * 60000,
      minutes: minutes,
      to: a.optNumber('position') ?? b.position,
      id: a.optStr('id'),
    );
    tx.say('Reading saved');
    return null;
  });

  // ---- work -----------------------------------------------------------------------------------
  r['work.start'] = CommandSpec((tx, a) async {
    if ((await tx.store.list<WorkSession>(where: 'ended_at IS NULL')).isNotEmpty) {
      throw const NotAllowed('A work session is already running.');
    }
    if (a.raw['projectId'] != null) await tx.need<Project>(a.raw['projectId']);
    tx.undoable = false;
    return (await tx.put(
      WorkSession(
        id: a.optStr('id') ?? tx.newId(),
        logicalDay: tx.today,
        projectId: a.optStr('projectId'),
        kind: a.optChoice('kind', WorkKind.values) ?? WorkKind.deep,
        startedAt: tx.now,
      ),
    )).toJson();
  });
  r['work.stop'] = CommandSpec((tx, a) async {
    final s =
        (await tx.store.list<WorkSession>(where: 'ended_at IS NULL')).firstOrNull ??
        (throw const NotAllowed('No work session is running.'));
    // A session left running overnight is cut at 16 hours.
    final end = math.min(tx.now, s.startedAt + 16 * 3600000);
    await tx.put(s.copyWith(endedAt: end, notes: a.optStr('notes') ?? s.notes));
    await syncSourceHabits(tx, HabitSource.work, s.logicalDay);
    tx.say('Work session saved');
    return null;
  });
  r['work.log'] = CommandSpec((tx, a) async {
    final start = a.integer('startedAt', min: 0), end = a.integer('endedAt', min: 0);
    if (end <= start || end - start > 16 * 3600000 || end > tx.now + 60000) {
      throw const InvalidInput('Check the start and end time', 'endedAt');
    }
    if (a.raw['projectId'] != null) await tx.need<Project>(a.raw['projectId']);
    final day = tx.clock.dayOf(start);
    await tx.put(
      WorkSession(
        id: a.optStr('id') ?? tx.newId(),
        logicalDay: day,
        projectId: a.optStr('projectId'),
        kind: a.optChoice('kind', WorkKind.values) ?? WorkKind.deep,
        startedAt: start,
        endedAt: end,
      ),
    );
    await syncSourceHabits(tx, HabitSource.work, day);
    tx.say('Work session saved');
    return null;
  });
}

Future<void> _bookStatus(Tx tx, Book b, BookStatus to) async {
  final end = b.mode == BookMode.percent ? 100.0 : b.totalPages.toDouble();
  await tx.put(
    b.copyWith(
      status: to,
      startedDay: to == BookStatus.reading || to == BookStatus.finished ? b.startedDay ?? tx.today : b.startedDay,
      finishedDay: to == BookStatus.finished ? b.finishedDay ?? tx.today : null,
      position: to == BookStatus.finished && end > 0 ? end : b.position,
    ),
  );
  await pay(tx, 'book:${b.id}', to == BookStatus.finished ? 50 : 0, reason: 'book', refId: b.id);
  if (to == BookStatus.finished && b.status != BookStatus.finished) tx.emit('bookDone', {'title': b.title});
}

Future<void> _saveReading(
  Tx tx,
  Book b, {
  required int startedAt,
  required int minutes,
  required double to,
  String? id,
  int? endedAt,
}) async {
  final max = b.mode == BookMode.percent ? 100.0 : (b.totalPages > 0 ? b.totalPages.toDouble() : 100000.0);
  if (to < 0 || to > max) {
    throw InvalidInput(b.mode == BookMode.percent ? 'Progress must be 0 to 100' : 'This book has ${b.totalPages} pages', 'position');
  }
  final day = tx.clock.dayOf(startedAt);
  await tx.put(
    ReadingSession(
      id: id ?? tx.newId(),
      bookId: b.id,
      logicalDay: day,
      startedAt: startedAt,
      endedAt: endedAt ?? tx.now,
      minutes: minutes,
      fromPosition: b.position,
      toPosition: to,
    ),
  );
  final moved = await tx.put(
    b.copyWith(position: to, status: b.status == BookStatus.want ? BookStatus.reading : b.status, startedDay: b.startedDay ?? tx.today),
  );
  if (to >= max && max < 100000 && b.status != BookStatus.finished) await _bookStatus(tx, moved, BookStatus.finished);
  tx.touchedDays.add(day);
  await syncSourceHabits(tx, HabitSource.reading, day);
}
