import '../../domain/entities/entities.dart';
import '../../domain/sleep/sleep.dart';
import '../../domain/tasks/planner.dart';
import '../../domain/time/day.dart';
import '../errors.dart';
import 'body_commands.dart';
import 'commands.dart';
import 'entity_commands.dart';
import 'habit_commands.dart';
import 'task_commands.dart';

void registerSetup(Map<String, CommandSpec> r) {
  // Everything the welcome asks for, in one step, so a half-finished start cannot exist.
  r['setup.finish'] = CommandSpec((tx, a) async {
    final age = a.choice('ageBand', AgeBand.values);
    List<Map<String, Object?>> list(String k, int max) => a.raw[k] == null ? const [] : a.maps(k, max: max);

    Future<void> set(String k, Object? v) async {
      if (v == null) return;
      try {
        await tx.settings.set(k, v);
      } on ArgumentError {
        throw InvalidInput('Invalid value for $k', k);
      }
    }

    await set('ageBand', age.name);
    await set('intents', a.strings('intents'));
    await set('firstDay', tx.today);
    final work = a.raw['work'];
    if (work is Map) {
      await set('workStart', work['start']);
      await set('workEnd', work['end']);
      await set('workDays', work['days']);
    }
    final wake = a.optInt('wakeMin');
    if (wake != null && (wake < 0 || wake > 1439)) throw const InvalidInput('Invalid wake time', 'wakeMin');
    final plan = await sleepPlan(tx);
    await tx.put(plan.copyWith(wakeMin: wake, freeWakeMin: wake, targetMin: safeTarget(plan.targetMin, age)));

    if ((await tx.store.list<Area>()).isEmpty) {
      for (final (i, d) in list('areas', 8).indexed) {
        await createEntity<Area>(tx, {...d, 'sortOrder': i.toDouble()});
      }
    }
    var order = await tx.store.scalar('SELECT COALESCE(MAX(sort_order), 0) FROM habits');
    for (final d in list('habits', 3)) {
      checkHabit(await createEntity<Habit>(tx, {'startDay': tx.today, ...d, 'sortOrder': ++order}, extra: {'startDay'}));
    }
    for (final (i, d) in list('routines', 4).indexed) {
      final routine = await createEntity<Routine>(tx, {...d, 'sortOrder': i.toDouble()}..remove('steps'));
      for (final (n, step) in (d['steps'] as List? ?? const []).indexed) {
        await createEntity<RoutineStep>(tx, {...(step as Map).cast<String, Object?>(), 'routineId': routine.id, 'sortOrder': n.toDouble()});
      }
    }
    final goal = a.optStr('goal')?.trim() ?? '', step = a.optStr('step')?.trim() ?? '';
    String? taskId;
    if (goal.isNotEmpty) {
      final g = await createEntity<Goal>(tx, {'title': goal, 'mode': GoalMode.tasks.name, 'startDay': tx.today});
      if (step.isNotEmpty) {
        final tomorrow = Day.add(tx.today, 1);
        taskId = (await createTask(tx, {
          'title': step,
          'goalId': g.id,
          'scheduledDay': tomorrow,
          'estimateMin': defaultEstimateMin,
          'priority': 2,
        })).id;
      }
    }
    await set('onboarded', true);
    tx
      ..say('Your station is ready')
      ..emit('settings', {'key': 'onboarded'});
    return {'taskId': taskId};
  }, laptop: false);
}
