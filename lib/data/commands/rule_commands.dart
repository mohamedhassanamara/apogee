import 'dart:convert';

import '../../domain/automation/rules.dart';
import '../../domain/entities/entities.dart';
import '../../domain/habits/habits.dart';
import '../../domain/msg.dart';
import '../../domain/time/day.dart';
import '../errors.dart';
import 'commands.dart';
import 'session_commands.dart';
import 'task_commands.dart';

/// A rule that did nothing on purpose. Logged, never shown as an error.
class RuleSkipped implements Exception {
  const RuleSkipped(this.why);
  final Msg why;
}

/// Commands that bring old things back. They must not look like something that just happened.
const _quiet = {'undo', 'data.import', 'data.wipe', 'entity.restore', 'day.roll'};

bool _justEnded(Map<String, Object?>? s) => s?['endedAt'] != null && (s!['updatedAt']! as int) - (s['endedAt']! as int) < 5 * 60000;

/// What a finished command means for the rules.
List<RuleMoment> momentsOf(String command, List<Change> changes, List<GameEvent> events, String today) {
  if (_quiet.contains(command)) return const [];
  // A session that ended on the laptop hours ago must not start anything now.
  if (command == 'focus.sync' && !changes.any((c) => c.type == 'focusSession' && _justEnded(c.after))) return const [];
  bool became(Change c, String field, Set<String> to) {
    // A removed entry that comes back counts as new.
    final was = c.before?['deletedAt'] == null ? c.before : null;
    return to.contains(c.after?[field]) && !to.contains(was?[field]);
  }

  return [
    for (final c in changes)
      if (c.after != null && c.after!['deletedAt'] == null)
        ...switch (c.type) {
          'routineRun' when became(c, 'status', const {'done'}) => [
            RuleMoment(RuleTrigger.routineDone, refId: c.after!['routineId'] as String?),
          ],
          'habitLog' when c.after!['logicalDay'] == today && became(c, 'level', const {'normal', 'minimum'}) => [
            RuleMoment(RuleTrigger.habitKept, refId: c.after!['habitId'] as String?),
          ],
          'task' when c.after!['completedDay'] == today && became(c, 'status', const {'done'}) => [
            RuleMoment(RuleTrigger.taskDone, refId: c.id, areaId: c.after!['areaId'] as String?),
          ],
          'focusSession' when became(c, 'status', const {'done'}) => [const RuleMoment(RuleTrigger.focusDone)],
          _ => const <RuleMoment>[],
        },
    if (events.any((e) => e.kind == 'launch')) const RuleMoment(RuleTrigger.launch),
    if (events.any((e) => e.kind == 'landing')) const RuleMoment(RuleTrigger.landing),
  ];
}

void registerRules(Map<String, CommandSpec> r) {
  r['rule.save'] = CommandSpec((tx, a) async {
    final id = a.optStr('id'), old = id == null ? null : await tx.store.get<Rule>(id);
    final trigger = a.choice('trigger', RuleTrigger.values), action = a.choice('action', RuleAction.values);
    final t = Args(a.raw['triggerArgs'] == null ? const {} : a.map('triggerArgs'));
    final x = Args(a.raw['actionArgs'] == null ? const {} : a.map('actionArgs'));
    Future<String?> ref(Args from, String key, String type) async {
      final v = from.optStr(key);
      if (v == null || v.isEmpty) return null;
      final e = await tx.store.getByType(type, v);
      if (e == null || e.deletedAt != null) throw InvalidInput('$key points to something that does not exist', key);
      return v;
    }

    final rule = (old ?? Rule(id: id ?? tx.newId(), name: '-', trigger: trigger.name, action: action.name)).copyWith(
      name: a.str('name', max: 120).trim(),
      enabled: a.flag('enabled', or: old?.enabled ?? true),
      trigger: trigger.name,
      triggerArgs: switch (trigger) {
        RuleTrigger.routineDone => <String, Object?>{'routineId': ?await ref(t, 'routineId', 'routine')},
        RuleTrigger.habitKept => <String, Object?>{'habitId': ?await ref(t, 'habitId', 'habit')},
        RuleTrigger.taskDone => <String, Object?>{'areaId': ?await ref(t, 'areaId', 'area')},
        _ => const <String, Object?>{},
      },
      action: action.name,
      actionArgs: switch (action) {
        RuleAction.startFocus => <String, Object?>{'plannedMin': x.integer('plannedMin', min: 5, max: 240)},
        RuleAction.startRoutine => <String, Object?>{
          'routineId': await ref(x, 'routineId', 'routine') ?? (throw const InvalidInput('Choose a routine', 'routineId')),
        },
        RuleAction.createTask => <String, Object?>{'title': x.str('title').trim(), 'inDays': x.optInt('inDays', min: 0, max: 30) ?? 0},
        RuleAction.logHabit => <String, Object?>{
          'habitId': await ref(x, 'habitId', 'habit') ?? (throw const InvalidInput('Choose a habit', 'habitId')),
          'minimum': x.flag('minimum'),
        },
      },
    );
    if (Rules.loops(rule.copyWith(enabled: true), await tx.store.list<Rule>())) {
      throw const InvalidInput('This rule would set itself off again', 'action');
    }
    tx.say('Rule saved');
    return (await tx.put(rule)).toJson();
  });

  // Only the app itself runs rules, right after the command that set them off.
  r['rule.run'] = CommandSpec((tx, a) async {
    final rule = await tx.need<Rule>(a.raw['id']), x = rule.actionArgs ?? const {};
    final ran = await tx.store.scalar('SELECT COUNT(*) FROM rule_runs WHERE rule_id = ? AND ok = 1 AND at >= ?', [
      rule.id,
      tx.clock.startOf(tx.today),
    ]);
    if (ran >= Rules.maxPerDay) throw RuleSkipped(Msg(Rules.reasons.tooOften.text, const {'n': Rules.maxPerDay}));
    final Msg said;
    switch (RuleAction.values.byName(rule.action)) {
      case RuleAction.startFocus:
        if (await activeFocus(tx) != null) throw RuleSkipped(Rules.reasons.focusBusy);
        await startFocus(tx, {'plannedMin': x['plannedMin']});
        said = Msg('Started a focus session of {n} minutes', {'n': x['plannedMin']! as int});
      case RuleAction.startRoutine:
        if (await activeRun(tx) != null) throw RuleSkipped(Rules.reasons.routineBusy);
        final routine = await tx.need<Routine>(x['routineId']);
        await r['routine.start']!.handler(tx, Args({'id': routine.id}));
        said = Msg('Started {title}', {'title': routine.title});
      case RuleAction.createTask:
        final title = x['title']! as String, day = Day.add(tx.today, x['inDays'] as int? ?? 0);
        final same = await tx.store.list<Task>(
          where: "title = ? AND scheduled_day = ? AND status NOT IN ('done','dropped')",
          args: [title, day],
        );
        if (same.isNotEmpty) throw RuleSkipped(Rules.reasons.alreadyThere);
        await createTask(tx, {'title': title, 'scheduledDay': day});
        said = Msg('Added the task {title}', {'title': title});
      case RuleAction.logHabit:
        final h = await tx.need<Habit>(x['habitId']);
        final log = (await tx.store.list<HabitLog>(where: 'habit_id = ? AND logical_day = ?', args: [h.id, tx.today])).firstOrNull;
        if (log != null && HabitEngine.counts(log.level)) throw RuleSkipped(Rules.reasons.alreadyKept);
        await r['habit.log']!.handler(tx, Args({'id': h.id, 'minimum': x['minimum'] == true}));
        said = Msg('Kept the habit {title}', {'title': h.title});
    }
    await tx.put(rule.copyWith(lastRunAt: tx.now));
    await tx.put(RuleRun(id: tx.newId(), ruleId: rule.id, at: tx.now, message: jsonEncode(said.toJson())));
    await _trim(tx);
    tx
      ..undoable = RuleAction.values.byName(rule.action) == RuleAction.createTask || rule.action == RuleAction.logHabit.name
      ..label = said.text
      ..labelArgs = said.args
      ..emit('rule', {'name': rule.name, 'action': rule.action, 'message': said.toJson()});
    return null;
  }, laptop: false);

  r['rule.note'] = CommandSpec((tx, a) async {
    final rule = await tx.store.get<Rule>(a.str('id'));
    if (rule == null) return null;
    tx.undoable = false;
    await tx.put(RuleRun(id: tx.newId(), ruleId: rule.id, at: tx.now, ok: false, message: jsonEncode(a.map('message'))));
    await _trim(tx);
    return null;
  }, laptop: false);
}

Future<void> _trim(Tx tx) async {
  for (final x in await tx.store.list<RuleRun>(
    where: 'id NOT IN (SELECT id FROM rule_runs WHERE deleted_at IS NULL ORDER BY at DESC LIMIT 200)',
    limit: 50,
  )) {
    await tx.trash(x);
  }
}
