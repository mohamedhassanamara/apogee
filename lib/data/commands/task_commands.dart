import 'dart:math' as math;

import '../../domain/entities/entities.dart';
import '../../domain/game/economy.dart';
import '../../domain/tasks/capture_parser.dart';
import '../../domain/tasks/recurrence.dart';
import '../../domain/time/day.dart';
import '../errors.dart';
import 'commands.dart';
import 'entity_commands.dart';
import 'reward_rules.dart';

const maxPriorities = 3;

/// Marks a task that waits for someone else. Its day is the day to ask again.
const waitingTag = 'waiting';

Future<Task> createTask(Tx tx, Map<String, Object?> data, {String? id, List<String> subtasks = const []}) async {
  final status = rEnum(TaskStatus.values, data['status']);
  if (status == TaskStatus.done || status == TaskStatus.dropped) {
    throw const InvalidInput('A new task cannot be finished already', 'status');
  }
  final rec = data['recurrence'];
  if (rec != null && (rec is! Map || Recurrence.fromJson(rec.cast<String, Object?>()) == null)) {
    throw const InvalidInput('Unknown repeat rule', 'recurrence');
  }
  final placed = data['scheduledDay'] != null || data['projectId'] != null || data['dueDay'] != null;
  final last = await tx.store.scalar('SELECT COALESCE(MAX(sort_order), 0) FROM tasks');
  final t = await createEntity<Task>(
    tx,
    {'sortOrder': last + 1, ...data, 'status': (status ?? (placed ? TaskStatus.todo : TaskStatus.inbox)).name},
    id: id,
    extra: {'status'},
  );
  await checkTask(tx, t);
  for (final (i, s) in subtasks.indexed) {
    if (s.trim().isNotEmpty) await tx.put(Subtask(id: tx.newId(), taskId: t.id, title: s.trim(), sortOrder: i.toDouble()));
  }
  return t;
}

/// Turns parsed text into task fields. `#work` becomes a project or area when one has that name, else a tag.
Future<Map<String, Object?>> captureToData(Tx tx, Capture c) async {
  String? projectId, areaId;
  final tags = <String>[];
  String norm(String s) => s.toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '');
  final projects = c.tags.isEmpty ? <Project>[] : await tx.store.list<Project>(where: "status <> 'done'");
  final areas = c.tags.isEmpty ? <Area>[] : await tx.store.list<Area>();
  for (final t in c.tags) {
    final p = projects.where((e) => norm(e.title) == norm(t)).firstOrNull, a = areas.where((e) => norm(e.name) == norm(t)).firstOrNull;
    if (p != null && projectId == null) {
      projectId = p.id;
      areaId ??= p.areaId;
    } else if (a != null && areaId == null) {
      areaId = a.id;
    } else {
      tags.add(t);
    }
  }
  final rec = c.recurrence;
  var day = c.day;
  if (rec != null && day == null) {
    day = rec.kind == RecurrenceKind.weekdays || rec.kind == RecurrenceKind.monthly
        ? (rec.matches(tx.today, tx.today) ? tx.today : rec.next(planned: tx.today, doneOn: tx.today))
        : tx.today;
  }
  if (c.timeMin != null && day == null) day = c.timeMin! <= tx.clock.nowMin ? Day.add(tx.today, 1) : tx.today;
  return {
    'title': c.title.isEmpty ? c.source.trim() : c.title,
    'projectId': ?projectId,
    'areaId': ?areaId,
    if (tags.isNotEmpty) 'tags': tags,
    'scheduledDay': ?day,
    'scheduledMin': ?c.timeMin,
    'dueDay': ?c.due,
    'estimateMin': ?c.durationMin,
    'priority': ?c.priority,
    'energy': ?c.energy,
    'recurrence': ?rec?.toJson(),
  };
}

/// [at] is the real moment when it happened earlier than now. [workedMin] of focus prove that it was no quick tick.
Future<void> completeTask(Tx tx, Task t, {TaskStatus as = TaskStatus.done, String? day, int? at, int workedMin = 0}) async {
  if (t.status == TaskStatus.done || t.status == TaskStatus.dropped) return;
  final on = day ?? tx.today;
  final done = await tx.put(t.copyWith(status: as, completedAt: at ?? tx.now, completedDay: on));
  tx.touchedDays.add(on);
  if (as == TaskStatus.done) {
    final priority = done.focusDay != null && done.focusDay!.compareTo(on) <= 0;
    // One frog a day pays more, however often the mark is moved.
    final frog = priority && (await frogOf(tx, on, also: done))?.id == done.id && await _paidFrogs(tx, on) == 0;
    int xp;
    if (tx.now - done.createdAt < Economy.instantTaskMs && workedMin * 60000 < Economy.instantTaskMs) {
      xp = Economy.instantTask;
    } else if (frog) {
      xp = Economy.frogTask;
    } else if (priority) {
      xp = Economy.priorityTask;
    } else {
      final paid = await tx.store.scalar(
        "SELECT COUNT(*) FROM (SELECT base_key FROM ledger WHERE kind = 'xp' AND logical_day = ? AND base_key LIKE 'task:%' AND reason = 'task' GROUP BY base_key HAVING SUM(amount) > 0)",
        [on],
      );
      xp = paid >= Economy.paidTasksPerDay ? 0 : Economy.taskXp(done.estimateMin);
    }
    await pay(
      tx,
      'task:${done.id}',
      xp,
      day: on,
      reason: frog && xp > Economy.instantTask ? 'frog' : (priority ? 'priority' : 'task'),
      refId: done.id,
    );
    if (frog && xp > Economy.instantTask) {
      await tx.setReward('frog:${done.id}', LedgerKind.coin, Economy.frogCoins, day: on, reason: 'frog', refId: done.id);
    }
  }
  final rec = Recurrence.fromJson(t.recurrence);
  if (rec != null) {
    // The id is derived from the finished copy: completing twice can never spawn two successors.
    final nextId = 'next-${t.id}';
    final spawned = await tx.store.getByType('task', nextId);
    if (spawned == null || spawned.deletedAt != null) {
      final planned = t.scheduledDay ?? on;
      final next = rec.next(planned: planned, doneOn: on);
      final shift = t.dueDay == null ? null : Day.add(next, math.max(0, Day.diff(planned, t.dueDay!)));
      await tx.put(
        Task.fromJson({
          ...t.toJson(),
          'id': nextId,
          'createdAt': tx.now,
          'seriesId': t.seriesId ?? t.id,
          'status': 'todo',
          'scheduledDay': next,
          'dueDay': shift, //
          'focusDay': null,
          'frogDay': null,
          'actualMin': 0,
          'postponeCount': 0,
          'stuckHandledAt': 0,
          'completedAt': null,
          'completedDay': null,
          'blockedBy': <String>[],
          'revision': 0,
          'deletedAt': null,
        }),
      );
      for (final s in await tx.store.list<Subtask>(where: 'task_id = ?', args: [t.id], order: 'sort_order')) {
        await tx.put(Subtask(id: '$nextId-${s.id}', taskId: nextId, title: s.title, sortOrder: s.sortOrder));
      }
    }
  }
}

Future<void> _reopen(Tx tx, Task t) async {
  if (t.status != TaskStatus.done && t.status != TaskStatus.dropped) return;
  final day = t.completedDay;
  await pay(tx, 'task:${t.id}', 0);
  await tx.setReward('frog:${t.id}', LedgerKind.coin, 0);
  await tx.put(t.copyWith(status: TaskStatus.todo, completedAt: null, completedDay: null));
  if (day != null) tx.touchedDays.add(day);
  // The copy created by completing is withdrawn, unless it was already used.
  final next = await tx.store.get<Task>('next-${t.id}');
  if (next != null && next.status == TaskStatus.todo && next.actualMin == 0) await trashWithChildren(tx, next);
}

Future<Task> scheduleTask(Tx tx, Task t, String? day, {int? min, bool clearTime = true}) async {
  final later =
      day != null &&
      t.scheduledDay != null &&
      t.scheduledDay!.compareTo(tx.today) <= 0 &&
      day.compareTo(t.scheduledDay!) > 0 &&
      day.compareTo(tx.today) > 0;
  if (t.status == TaskStatus.inbox && day != null) await tx.mark('inbox:${t.id}', refId: t.id);
  return tx.put(
    t.copyWith(
      scheduledDay: day,
      scheduledMin: min ?? (clearTime ? null : t.scheduledMin),
      status: t.status == TaskStatus.inbox || t.status == TaskStatus.someday ? (day == null ? t.status : TaskStatus.todo) : t.status,
      postponeCount: later ? t.postponeCount + 1 : t.postponeCount,
      focusDay: t.focusDay != null && day != null && t.focusDay != day ? null : t.focusDay,
      frogDay: t.frogDay != null && day != null && t.frogDay != day ? null : t.frogDay,
    ),
  );
}

Future<void> setFocus(Tx tx, List<String> ids, String day) async {
  if (ids.toSet().length > maxPriorities) throw const InvalidInput('Choose up to 3 priorities', 'ids');
  // Priorities carried over from earlier days are shown among today's, so leaving them out counts for them too.
  final carried = day == tx.today ? 'focus_day <= ?' : 'focus_day = ?';
  for (final t in await tx.store.list<Task>(where: "$carried AND status NOT IN ('done','dropped')", args: [day])) {
    if (!ids.contains(t.id)) await tx.put(t.copyWith(focusDay: null, frogDay: null));
  }
  for (final id in ids) {
    final t = await tx.need<Task>(id);
    if (t.status == TaskStatus.done) continue;
    final s = t.scheduledDay == day ? t : await scheduleTask(tx, t, day);
    await tx.put(s.copyWith(focusDay: day));
  }
}

/// The one task that matters most on [day]. An unfinished frog stays the frog until another one is chosen.
/// [also] is a task that was finished a moment ago.
Future<Task?> frogOf(Tx tx, String day, {Task? also}) async {
  final open = await tx.store.list<Task>(
    where: "frog_day <= ? AND (status NOT IN ('done','dropped') OR id = ?)",
    args: [day, also?.id ?? ''],
    order: 'frog_day DESC, sort_order',
    limit: 1,
  );
  return open.firstOrNull;
}

Future<int> _paidFrogs(Tx tx, String day) async => (await tx.store.scalar(
  "SELECT COUNT(*) FROM (SELECT base_key FROM ledger WHERE kind = 'xp' AND logical_day = ? AND base_key LIKE 'task:%' AND reason = 'frog' GROUP BY base_key HAVING SUM(amount) > 0)",
  [day],
)).toInt();

/// Null means no frog. It has to be one of the priorities of [day].
Future<void> setFrog(Tx tx, String? id, String day) async {
  final older = day == tx.today ? 'frog_day <= ?' : 'frog_day = ?';
  for (final t in await tx.store.list<Task>(where: "$older AND id <> ? AND status NOT IN ('done','dropped')", args: [day, id ?? ''])) {
    await tx.put(t.copyWith(frogDay: null));
  }
  if (id == null) return;
  final t = await tx.need<Task>(id);
  if (t.status == TaskStatus.done) return;
  if (t.focusDay != day) throw const InvalidInput('The frog is one of the priorities', 'frog');
  await tx.put(t.copyWith(frogDay: day));
}

/// Makes a task easy to begin: a [step] that comes first and the moment ([cue]) it starts at.
Future<void> prepareTask(Tx tx, String id, {String? step, String? cue}) async {
  final t = await tx.need<Task>(id), first = step?.trim() ?? '';
  if (cue != null) await tx.put(t.copyWith(cue: cue.trim().isEmpty ? null : cue.trim()));
  if (first.isNotEmpty) {
    final subs = await tx.store.list<Subtask>(where: 'task_id = ? AND done = 0', args: [id], order: 'sort_order', limit: 1);
    if (subs.firstOrNull?.title != first) {
      await tx.put(Subtask(id: tx.newId(), taskId: id, title: first, sortOrder: (subs.firstOrNull?.sortOrder ?? 1) - 1));
    }
  }
  final asked = tx.prefs.strings('stepAsked');
  if (step != null && !asked.contains(id)) {
    await tx.settings.set('stepAsked', [...asked.skip(asked.length > 199 ? asked.length - 199 : 0), id]);
    tx.emit('settings', {'key': 'stepAsked'});
  }
}

void registerTasks(Map<String, CommandSpec> r) {
  r['task.create'] = CommandSpec((tx, a) async {
    final t = await createTask(
      tx,
      a.map('data'),
      id: a.optStr('id'),
      subtasks: a.raw['subtasks'] == null ? const [] : a.strings('subtasks', max: 100),
    );
    tx.say('Task added');
    return t.toJson();
  });

  r['task.capture'] = CommandSpec((tx, a) async {
    final ignore = a.raw['ignore'] is List ? (a.raw['ignore']! as List).whereType<int>().toSet() : const <int>{};
    final c = CaptureParser(today: tx.today).parse(a.str('text', max: 1000), ignore: ignore);
    final data = await captureToData(tx, c);
    if (a.raw['data'] is Map) data.addAll(a.map('data'));
    final t = await createTask(tx, data, id: a.optStr('id'));
    // Where it went is part of the answer, so nobody has to search for it.
    tx.say(
      t.scheduledDay == null
          ? 'Saved in your inbox'
          : t.scheduledDay == tx.today
          ? 'Added to today'
          : 'Added to your plan',
    );
    return t.toJson();
  });

  // Paste many lines. Lines indented or starting with "- " below a task become its subtasks.
  r['task.paste'] = CommandSpec((tx, a) async {
    final lines = a.str('text', max: 100000).split('\n');
    final extra = a.raw['data'] is Map ? a.map('data') : const <String, Object?>{};
    final ids = <String>[];
    Task? parent;
    var sub = 0;
    for (final raw in lines.take(1000)) {
      if (raw.trim().isEmpty) continue;
      final indented = RegExp(r'^(\s{2,}|\t)').hasMatch(raw);
      final text = raw.trim().replaceFirst(RegExp(r'^([-*•]|\d+[.)]|\[[ xX]?\])\s+'), '');
      if (text.isEmpty) continue;
      if (indented && parent != null) {
        await tx.put(Subtask(id: tx.newId(), taskId: parent.id, title: text, sortOrder: (sub++).toDouble()));
        continue;
      }
      parent = await createTask(tx, {...await captureToData(tx, CaptureParser(today: tx.today).parse(text)), ...extra});
      sub = 0;
      ids.add(parent.id);
    }
    if (ids.isEmpty) throw const InvalidInput('Nothing to add', 'text');
    tx.say('{n, plural, one{# task added} other{# tasks added}}', {'n': ids.length});
    return ids;
  });

  r['task.complete'] = CommandSpec((tx, a) async {
    final ids = a.raw['ids'] != null ? a.strings('ids') : [a.str('id')];
    for (final id in ids) {
      await completeTask(tx, await tx.need<Task>(id));
    }
    tx.say('{n, plural, one{Task done} other{# tasks done}}', {'n': ids.length});
    return null;
  });
  r['task.drop'] = CommandSpec((tx, a) async {
    await completeTask(tx, await tx.need<Task>(a.raw['id']), as: TaskStatus.dropped);
    tx.say('Task let go');
    return null;
  });
  r['task.reopen'] = CommandSpec((tx, a) async {
    await _reopen(tx, await tx.need<Task>(a.raw['id']));
    tx.say('Task reopened');
    return null;
  });

  r['task.schedule'] = CommandSpec((tx, a) async {
    final ids = a.raw['ids'] != null ? a.strings('ids') : [a.str('id')];
    final day = a.optDay('day'), min = a.optInt('min', min: 0, max: 1439);
    // The dashboard sends what it saw, so a plan changed on both sides is noticed.
    final base = a.raw['base'] is Map ? a.map('base') : null;
    if (base != null) {
      final t = await tx.need<Task>(ids.first);
      final keep = a.flag('keepTime');
      if ((t.scheduledDay != base['scheduledDay'] || t.scheduledMin != base['scheduledMin']) &&
          (t.scheduledDay != day || (!keep && t.scheduledMin != min))) {
        throw Conflict('task', t.id, t.revision, {
          'scheduledDay': (current: t.scheduledDay, wanted: day),
          'scheduledMin': (current: t.scheduledMin, wanted: keep ? t.scheduledMin : min),
        });
      }
    }
    for (final id in ids) {
      var t = await scheduleTask(tx, await tx.need<Task>(id), day, min: min, clearTime: !a.flag('keepTime'));
      if (a.raw['estimateMin'] != null) t = await tx.put(t.copyWith(estimateMin: a.integer('estimateMin', min: 5, max: 1440)));
    }
    tx.say(day == null ? 'Removed from the plan' : 'Task planned');
    return null;
  });

  r['task.duplicate'] = CommandSpec((tx, a) async {
    final t = await tx.need<Task>(a.raw['id']);
    final data = {for (final k in editable['task']!) k: t.toJson()[k]}..remove('blockedBy');
    if (a.raw['day'] != null) data['scheduledDay'] = a.day('day');
    if (a.raw['min'] != null) data['scheduledMin'] = a.integer('min', min: 0, max: 1439);
    final n = await createTask(tx, data..removeWhere((_, v) => v == null), id: a.optStr('newId'));
    for (final s in await tx.store.list<Subtask>(where: 'task_id = ?', args: [t.id])) {
      await tx.put(Subtask(id: tx.newId(), taskId: n.id, title: s.title, sortOrder: s.sortOrder));
    }
    tx.say('Task duplicated');
    return n.toJson();
  });

  // Moves between inbox, active and someday.
  r['task.status'] = CommandSpec((tx, a) async {
    final to = a.choice('status', TaskStatus.values);
    if (to == TaskStatus.done || to == TaskStatus.dropped) throw const InvalidInput('Use task.complete or task.drop', 'status');
    final ids = a.raw['ids'] != null ? a.strings('ids') : [a.str('id')];
    for (final id in ids) {
      final t = await tx.need<Task>(id);
      if (t.status == TaskStatus.done || t.status == TaskStatus.dropped) await _reopen(tx, t);
      if (t.status == TaskStatus.inbox && to != TaskStatus.inbox) await tx.mark('inbox:${t.id}', refId: t.id);
      final n = await tx.need<Task>(id);
      await tx.put(
        to == TaskStatus.todo ? n.copyWith(status: to) : n.copyWith(status: to, scheduledDay: null, scheduledMin: null, focusDay: null),
      );
    }
    tx.say(to == TaskStatus.someday ? 'Moved to Someday' : 'Task moved');
    return null;
  });

  r['task.focus'] = CommandSpec((tx, a) async {
    final day = a.optDay('day') ?? tx.today;
    await setFocus(tx, a.strings('ids', max: 20), day);
    if (a.raw.containsKey('frog')) await setFrog(tx, a.optStr('frog'), day);
    tx.say('Priorities chosen');
    return null;
  });

  // The frog: the priority that goes first and pays most.
  r['task.frog'] = CommandSpec((tx, a) async {
    final t = await tx.need<Task>(a.raw['id']), on = a.flag('on', or: true);
    if (on && t.focusDay != tx.today) {
      final now = await tx.store.list<Task>(where: "focus_day <= ? AND status NOT IN ('done','dropped')", args: [tx.today]);
      await setFocus(tx, {for (final x in now) x.id, t.id}.toList(), tx.today);
    }
    await setFrog(tx, on ? t.id : null, tx.today);
    tx.say(on ? 'This is your frog today' : 'No frog today');
    return null;
  });

  // First step and if-then plan. An empty step means "asked, and it is clear enough".
  r['task.prepare'] = CommandSpec((tx, a) async {
    await prepareTask(tx, a.str('id'), step: a.optStr('step', max: 300), cue: a.optStr('cue', max: 200));
    tx.say('Ready to begin');
    return null;
  });

  // Answer to "this task was postponed three times".
  r['task.stuck'] = CommandSpec((tx, a) async {
    final t = await tx.need<Task>(a.raw['id']);
    final handled = await tx.put(t.copyWith(stuckHandledAt: t.postponeCount));
    switch (a.str('choice')) {
      case 'split':
        final parts = a.strings('parts', max: 20).where((p) => p.trim().isNotEmpty).toList();
        if (parts.length < 2) throw const InvalidInput('Name at least two smaller tasks', 'parts');
        final made = <Task>[];
        for (final p in parts) {
          final n = await createTask(tx, {
            'title': p.trim(),
            'status': 'todo',
            'scheduledDay': tx.today,
            'priority': t.priority,
            'tags': t.tags,
            'areaId': ?t.areaId,
            'projectId': ?t.projectId, //
            'goalId': ?t.goalId, 'dueDay': ?t.dueDay,
          });
          made.add(n);
        }
        await tx.trash(handled);
        // A priority hands its place to the first smaller task.
        if (t.focusDay == tx.today) {
          final chosen = await tx.store.list<Task>(where: "focus_day = ? AND status <> 'done'", args: [tx.today], order: 'sort_order');
          await setFocus(tx, [
            for (final x in chosen)
              if (x.id != t.id) x.id,
            made.first.id,
          ], tx.today);
        }
        tx.say('Split into {n} smaller tasks', {'n': parts.length});
      case 'schedule':
        await tx.put(handled.copyWith(scheduledDay: a.day('day'), scheduledMin: a.integer('min', min: 0, max: 1439), locked: true));
        tx.say('Task has a fixed time now');
      case 'someday':
        await tx.put(handled.copyWith(status: TaskStatus.someday, scheduledDay: null, scheduledMin: null, focusDay: null));
        tx.say('Moved to Someday');
      case 'delete':
        await trashWithChildren(tx, handled);
        tx.say('Moved to trash');
      case 'keep':
        tx.say('Task kept');
      // "Not sure how": the question becomes the first step, and the task can start.
      case 'question':
        final first = await tx.store.scalar('SELECT COALESCE(MIN(sort_order), 0) FROM subtasks WHERE task_id = ?', [t.id]);
        await tx.put(Subtask(id: tx.newId(), taskId: t.id, title: a.str('text', max: 300).trim(), sortOrder: first - 1));
        tx.say('First step added');
      case 'waiting':
        final day = a.day('day');
        if (day.compareTo(tx.today) <= 0) throw const InvalidInput('Choose a day after today', 'day');
        final s = await scheduleTask(tx, handled, day);
        // Waiting for someone else is not putting it off.
        await tx.put(s.copyWith(tags: {...s.tags, waitingTag}.toList(), postponeCount: t.postponeCount, status: TaskStatus.todo));
        tx.say('It comes back on that day');
      default:
        throw const InvalidInput('Unknown choice', 'choice');
    }
    return null;
  });

  r['plan.apply'] = CommandSpec((tx, a) async {
    final items = a.maps('placements', max: 500);
    for (final p in items) {
      final x = Args(p);
      final t = await tx.need<Task>(p['taskId']);
      if (t.locked && t.scheduledMin != null) throw const InvalidInput('A locked task cannot be moved', 'placements');
      final start = x.integer('start', min: 0, max: 1439);
      final s = await scheduleTask(tx, t, x.day('day'), min: start);
      if (x.optInt('end') != null && t.estimateMin == null) await tx.put(s.copyWith(estimateMin: math.max(5, x.integer('end') - start)));
    }
    tx.say('{n, plural, one{# task planned} other{# tasks planned}}', {'n': items.length});
    return items.length;
  });

  r['milestone.set'] = CommandSpec((tx, a) async {
    final m = await tx.need<Milestone>(a.raw['id']);
    final done = a.flag('done');
    await tx.put(m.copyWith(doneAt: done ? m.doneAt ?? tx.now : null));
    await pay(tx, 'milestone:${m.id}', done ? 40 : 0, reason: 'milestone', refId: m.id);
    if (done && m.doneAt == null) tx.emit('milestone', {'id': m.id, 'title': m.title, 'goalId': m.goalId});
    tx.say(done ? 'Milestone reached' : 'Milestone reopened');
    return null;
  });

  r['goal.create'] = CommandSpec((tx, a) async {
    final data = a.map('data');
    final g = await createEntity<Goal>(tx, {
      'startDay': tx.today,
      ...data,
      if (data['currentValue'] == null && data['startValue'] != null) 'currentValue': data['startValue'],
    }, id: a.optStr('id'));
    if (g.deadline != null && g.deadline!.compareTo(g.startDay) <= 0) {
      throw const InvalidInput('The deadline must be after the start', 'deadline');
    }
    for (final (i, m) in (a.raw['milestones'] == null ? const <Map<String, Object?>>[] : a.maps('milestones', max: 50)).indexed) {
      await createEntity<Milestone>(tx, {...m, 'goalId': g.id, 'sortOrder': i.toDouble()});
    }
    tx.say('Goal set');
    return g.toJson();
  });

  r['goal.status'] = CommandSpec((tx, a) async {
    final g = await tx.need<Goal>(a.raw['id']);
    final to = a.choice('status', GoalStatus.values);
    await tx.put(g.copyWith(status: to, completedAt: to == GoalStatus.done ? g.completedAt ?? tx.now : null));
    await pay(tx, 'goal:${g.id}', to == GoalStatus.done ? 150 : 0, reason: 'goal', refId: g.id);
    if (to == GoalStatus.done && g.status != GoalStatus.done) tx.emit('goalDone', {'id': g.id, 'title': g.title});
    tx.say(switch (to) {
      GoalStatus.done => 'Goal reached',
      GoalStatus.paused => 'Goal paused',
      GoalStatus.dropped => 'Goal let go',
      GoalStatus.active => 'Goal active again',
    });
    return null;
  });
}
