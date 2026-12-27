import 'package:apogee/data/commands/calendar_commands.dart';
import 'package:apogee/data/errors.dart';
import 'package:apogee/data/read/views.dart';
import 'package:apogee/domain/automation/rules.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late Harness h;
  setUp(() async => h = await Harness.start());
  tearDown(() => h.close());

  Future<String> rule(RuleTrigger t, RuleAction x, {Map<String, Object?> when = const {}, Map<String, Object?> then = const {}}) async =>
      ((await h.run('rule.save', {'name': 'Test', 'trigger': t.name, 'triggerArgs': when, 'action': x.name, 'actionArgs': then})).value!
              as Map)['id']!
          as String;
  Future<String> habit(String title) => h.make('habit.create', {'title': title});
  Future<List<RuleRun>> log() => h.app.store.list<RuleRun>(order: 'rowid');

  test('finishing a routine starts a focus session, once', () async {
    final r =
        ((await h.run('routine.save', {
                  'data': {'title': 'Morning', 'kind': 'morning'},
                  'steps': [
                    {'title': 'Water', 'durationSec': 60},
                  ],
                })).value!
                as Map)['id']!
            as String;
    await rule(RuleTrigger.routineDone, RuleAction.startFocus, when: {'routineId': r}, then: {'plannedMin': 50});
    await h.run('routine.start', {'id': r});
    h.forward(min: 1);
    await h.run('routine.next', {'step': 0}, 'same');
    final f = (await h.app.store.list<FocusSession>()).single;
    expect(f.plannedMin, 50);
    expect(f.status, RunStatus.running);
    expect((await log()).single.ok, isTrue);
    // A retry of the same tap does not run the rule again.
    await h.run('routine.next', {'step': 0}, 'same');
    expect(await log(), hasLength(1));
  });

  test('a rule that cannot run is logged and the command still counts', () async {
    await rule(RuleTrigger.taskDone, RuleAction.startFocus, then: {'plannedMin': 25});
    await h.run('focus.start', {'plannedMin': 25});
    final t = await h.make('task.create', {'title': 'A'});
    await h.run('task.complete', {'id': t});
    expect((await h.get<Task>(t)).status, TaskStatus.done);
    final l = (await log()).single;
    expect(l.ok, isFalse);
    expect(l.message, contains('already running'));
  });

  test('loops are refused when saving, and stopped when they still appear', () async {
    final a = await habit('A'), b = await habit('B'), c = await habit('C');
    await expectLater(
      rule(RuleTrigger.habitKept, RuleAction.logHabit, when: {'habitId': a}, then: {'habitId': a}),
      throwsA(isA<InvalidInput>()),
    );
    await rule(RuleTrigger.habitKept, RuleAction.logHabit, when: {'habitId': a}, then: {'habitId': b});
    await rule(RuleTrigger.habitKept, RuleAction.logHabit, when: {'habitId': b}, then: {'habitId': c});
    await expectLater(
      rule(RuleTrigger.habitKept, RuleAction.logHabit, when: {'habitId': c}, then: {'habitId': a}),
      throwsA(isA<InvalidInput>()),
    );
    await h.run('habit.log', {'id': a});
    expect(await h.app.store.list<HabitLog>(), hasLength(3), reason: 'a chain of rules works');
  });

  test('a rule stops after ten runs on one day and works again tomorrow', () async {
    await rule(RuleTrigger.taskDone, RuleAction.createTask, then: {'title': 'Follow up', 'inDays': 1});
    for (var i = 0; i < 12; i++) {
      final t = await h.make('task.create', {'title': 'T$i'});
      await h.run('task.complete', {'id': t});
      // The follow-up is renamed, otherwise the rule sees that it is already there.
      for (final x in await h.app.store.list<Task>(where: "title = 'Follow up'")) {
        await h.run('entity.update', {
          'type': 'task',
          'id': x.id,
          'patch': {'title': 'Renamed'},
        });
      }
    }
    expect((await log()).where((l) => l.ok), hasLength(Rules.maxPerDay));
    h.forward(days: 1);
    await h.run('task.complete', {
      'id': await h.make('task.create', {'title': 'Next day'}),
    });
    expect((await log()).where((l) => l.ok), hasLength(Rules.maxPerDay + 1));
  });

  test('starting the day can set a rule off', () async {
    await rule(RuleTrigger.launch, RuleAction.createTask, then: {'title': 'Water the plants'});
    await h.run('checkin.morning', {'energy': 3});
    expect((await h.app.store.list<Task>()).single.scheduledDay, '2026-07-15');
  });

  test('undo, past days and switched-off rules set nothing off', () async {
    final id = await rule(RuleTrigger.habitKept, RuleAction.createTask, then: {'title': 'Note it'});
    final x = await habit('Read');
    await h.run('habit.log', {'id': x, 'day': '2026-07-14'});
    expect(await log(), isEmpty);
    await h.run('habit.log', {'id': x}, 'op');
    expect(await log(), hasLength(1));
    await h.run('habit.clear', {'id': x});
    await h.run('habit.log', {'id': x}, 'op2');
    expect(await log(), hasLength(2), reason: 'kept again after it was cleared');
    await h.run('undo', {'opId': 'op2'});
    await h.run('entity.update', {
      'type': 'rule',
      'id': id,
      'patch': {'enabled': false},
    });
    await h.run('habit.log', {'id': x});
    expect(await log(), hasLength(2));
  });

  test('the dry run counts the past and changes nothing', () async {
    final x = await habit('Read');
    for (final d in ['2026-07-10', '2026-07-12', '2026-07-15']) {
      await h.run('habit.log', {'id': x, 'day': d});
    }
    final r = Rule(
      id: 'p',
      name: '-',
      trigger: 'habitKept',
      triggerArgs: {'habitId': x},
      action: 'startFocus',
      actionArgs: const {'plannedMin': 25},
    );
    expect(await Views(h.app).ruleHistory(r), ['2026-07-10', '2026-07-12', '2026-07-15']);
    expect(await log(), isEmpty);
    for (final t in RuleTrigger.values) {
      await Views(h.app).ruleHistory(r.copyWith(trigger: t.name, triggerArgs: const <String, Object?>{}));
    }
  });

  test('a calendar file goes in once, again without doubles, and out again', () async {
    const file =
        'BEGIN:VCALENDAR\nBEGIN:VEVENT\nUID:1\nSUMMARY:Dentist\nDTSTART:20260716T080000Z\nDTEND:20260716T090000Z\nEND:VEVENT\n'
        'BEGIN:VEVENT\nUID:2\nSUMMARY:Standup\nDTSTART:20260716T070000Z\nDTEND:20260716T071500Z\nRRULE:FREQ=DAILY;COUNT=3\nEND:VEVENT\nEND:VCALENDAR';
    await h.run('calendar.import', {'text': file}, 'one');
    expect(await h.app.store.list<TimeBlock>(), hasLength(4));
    await h.run('calendar.import', {'text': file.replaceAll('Dentist', 'Dentist, room 2')});
    final blocks = await h.app.store.list<TimeBlock>();
    expect(blocks, hasLength(4));
    expect(blocks.map((b) => b.title), contains('Dentist, room 2'));
    await h.run('undo', {'opId': 'one'}).then((_) {}, onError: (_) {});
    await h.make('task.create', {'title': 'Call home', 'scheduledDay': '2026-07-17', 'scheduledMin': 600, 'estimateMin': 20});
    final out = await calendarFile(h.app, '2026-07-15', '2026-07-20');
    expect(out, contains('SUMMARY:Call home'));
    expect(out, contains('DTSTART:20260717T080000Z'));
    await expectLater(h.run('calendar.import', {'text': 'nope'}), throwsA(isA<InvalidInput>()));
  });

  test('milestones cannot wait for each other', () async {
    final g = await h.make('goal.create', {'title': 'G'});
    final a = await h.make('entity.create', {'title': 'x'}).then((_) => '', onError: (_) => '');
    expect(a, '');
    Future<String> m(String t) async =>
        ((await h.run('entity.create', {
                  'type': 'milestone',
                  'data': {'goalId': g, 'title': t},
                })).value!
                as Map)['id']!
            as String;
    final one = await m('One'), two = await m('Two');
    await h.run('entity.update', {
      'type': 'milestone',
      'id': two,
      'patch': {
        'dependsOn': [one],
      },
    });
    await expectLater(
      h.run('entity.update', {
        'type': 'milestone',
        'id': one,
        'patch': {
          'dependsOn': [two],
        },
      }),
      throwsA(isA<InvalidInput>()),
    );
  });
}
