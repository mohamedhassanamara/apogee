import 'dart:convert';
import 'dart:io';

import 'package:apogee/data/db/database.dart';
import 'package:apogee/data/dev/seeder.dart';
import 'package:apogee/data/settings.dart';
import 'package:apogee/domain/content/tools.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/domain/game/economy.dart';
import 'package:apogee/domain/tasks/vague.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

const _settingsOfRedesign = {
  'clarity', 'whatChanged', 'tools', 'gameMode', 'gameSeen', 'myPlan', 'setupOff', 'calm', 'learned', 'offered', 'tipDay', 'chooseMin', //
  'focusMin', 'askFirstStep',
};

/// Every row of every table, so "nothing was lost" is checked and not believed.
Future<Map<String, List<String>>> dump(AppDatabase db, {bool withSettings = false}) async {
  final tables = await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'").get();
  return {
    for (final t in tables)
      if (withSettings || t.data['name'] != 'settings')
        t.data['name'] as String: [for (final r in await db.customSelect('SELECT * FROM "${t.data['name']}"').get()) jsonEncode(r.data)]
          ..sort(),
  };
}

/// Makes the database look like one from before the redesign.
Future<void> asOldVersion(Harness h) async {
  final names = _settingsOfRedesign.map((k) => "'$k'").join(',');
  await h.app.store.db.customStatement('DELETE FROM settings WHERE key IN ($names)');
  await h.app.settings.load();
}

void main() {
  late Harness h;
  setUp(() async => h = await Harness.start());
  tearDown(() => h.close());
  Settings prefs() => h.app.settings.current;

  group('moving an existing phone to the new structure', () {
    test('keeps every row of months of data and only adds settings', () async {
      await seedDemo(h.app);
      await asOldVersion(h);
      final db = h.app.store.db, before = await dump(db), xp = await h.sum(LedgerKind.xp), coins = await h.sum(LedgerKind.coin);
      expect(before['tasks']!.length, greaterThan(50));
      await h.run('day.roll');
      final after = await dump(db);
      expect(after.keys, before.keys);
      for (final t in before.keys.where((t) => t != 'applied_operations')) {
        expect(after[t], before[t], reason: t);
      }
      expect((await h.sum(LedgerKind.xp), await h.sum(LedgerKind.coin)), (xp, coins));
      expect(prefs().integer('clarity'), 1);
      expect(prefs().strings('tools').toSet(), ToolKey.values.map((t) => t.name).toSet(), reason: 'the demo uses all of them');
      expect(prefs().flag('whatChanged'), isTrue);
      expect(prefs().flag('setupOff'), isTrue);
    });

    test('only tools with data are on', () async {
      await h.app.settings.set('onboarded', true);
      await h.make('habit.create', {'title': 'Walk'});
      await asOldVersion(h);
      await h.run('day.roll');
      expect(prefs().strings('tools'), ['habits']);
    });

    test('happens once, so a tool switched off stays off', () async {
      await h.app.settings.set('onboarded', true);
      await h.make('habit.create', {'title': 'Walk'});
      await asOldVersion(h);
      await h.run('day.roll');
      await h.run('tool.set', {'tool': 'habits', 'on': false});
      await h.app.settings.set('whatChanged', false);
      h.forward(days: 1);
      await h.run('day.roll');
      expect(prefs().strings('tools'), isEmpty);
      expect(prefs().flag('whatChanged'), isFalse);
      expect(await h.app.store.list<Habit>(), hasLength(1), reason: 'hiding a tool deletes nothing');
    });

    test('a new phone is left alone', () async {
      await h.run('day.roll');
      expect(prefs().integer('clarity'), 0);
      expect(prefs().flag('whatChanged'), isFalse);
    });

    test('the copy made before is complete and opens on its own', () async {
      await seedDemo(h.app, days: 20);
      final dir = Directory.systemTemp.createTempSync('apogee'), path = '${dir.path}/copy.sqlite';
      await copyDatabase(h.app.store.db, path);
      final copy = AppDatabase(NativeDatabase(File(path)));
      expect(await dump(copy, withSettings: true), await dump(h.app.store.db, withSettings: true));
      await copy.close();
      dir.deleteSync(recursive: true);
    });
  });

  group('rewards', () {
    test('coins come with a completed day and a new level, not with single actions', () async {
      final id = await h.make('task.create', {'title': 'Report', 'estimateMin': 30});
      h.forward(min: 5);
      await h.run('task.complete', {'id': id});
      expect(await h.sum(LedgerKind.xp), greaterThan(0));
      expect(await h.xpOf('task:$id:coin'), 0);
      expect(await h.sum(LedgerKind.coin), 0);
      final chosen = await h.make('task.create', {'title': 'Slides'});
      await h.run('task.focus', {
        'ids': [chosen],
      });
      h.forward(min: 5);
      final r = await h.run('task.complete', {'id': chosen});
      expect(r.events.map((e) => e.kind), contains('dayComplete'));
      expect(await h.xpOf('day:2026-07-15:coin'), Economy.coinsPerDay);
      await h.run('undo', {'opId': r.opId});
      expect(await h.sum(LedgerKind.coin), 0, reason: 'what undo takes back is taken back completely');
      await h.run('task.complete', {'id': chosen});
      expect(await h.sum(LedgerKind.coin), Economy.coinsPerDay, reason: 'and never paid twice');
    });

    test('a new level pays once', () async {
      for (var i = 0; i < 4; i++) {
        final id = await h.make('task.create', {'title': 'T$i', 'estimateMin': 120});
        h.forward(min: 5);
        await h.run('task.complete', {'id': id});
      }
      expect(await h.sum(LedgerKind.xp), greaterThanOrEqualTo(Economy.levelThreshold(2)));
      expect(await h.xpOf('level:2:coin'), Economy.coinsPerLevel);
    });

    test('coins paid for an action before the redesign go back with that action', () async {
      final id = await h.make('task.create', {'title': 'Old'});
      h.forward(min: 5);
      await h.run('task.complete', {'id': id});
      await h.app.store.write(
        LedgerEntry(
          id: 'old',
          sourceKey: 'task:$id:coin',
          baseKey: 'task:$id:coin',
          kind: LedgerKind.coin,
          amount: 3,
          logicalDay: '2026-07-15',
          at: 0,
        ),
      );
      await h.run('task.reopen', {'id': id});
      expect(await h.xpOf('task:$id:coin'), 0);
    });
  });

  group('getting unstuck', () {
    late String id;
    setUp(() async => id = await h.make('task.create', {'title': 'Taxes', 'scheduledDay': '2026-07-15'}));

    test('a question becomes the first step', () async {
      await h.run('task.create', {
        'data': {'title': 'x'},
      });
      await h.run('task.stuck', {'id': id, 'choice': 'question', 'text': 'Which form do I need?'});
      expect((await h.app.store.list<Subtask>(where: 'task_id = ?', args: [id])).single.title, 'Which form do I need?');
    });

    test('waiting moves it away without counting as putting it off', () async {
      final r = await h.run('task.stuck', {'id': id, 'choice': 'waiting', 'day': '2026-07-20'});
      final t = await h.get<Task>(id);
      expect((t.scheduledDay, t.postponeCount, t.tags.join()), ('2026-07-20', 0, 'waiting'));
      await h.run('undo', {'opId': r.opId});
      expect((await h.get<Task>(id)).tags, isEmpty);
    });
  });

  test('overwhelmed: one task stands alone until it is done or the rest is brought back', () async {
    final ids = [
      for (var i = 0; i < 4; i++) await h.make('task.create', {'title': 'T$i'}),
    ];
    await h.run('task.focus', {'ids': ids.take(3).toList()});
    await h.run('calm.start', {'taskId': ids[3]});
    expect(prefs().map('calm'), {'day': '2026-07-15', 'taskId': ids[3]});
    final chosen = await h.app.store.list<Task>(where: "focus_day = '2026-07-15'");
    expect(chosen, hasLength(3));
    expect(chosen.map((t) => t.id), contains(ids[3]));
    expect(await h.app.store.list<Task>(), hasLength(4), reason: 'nothing is lost');
    await h.run('calm.end');
    expect(prefs().map('calm'), isEmpty);
  });

  test('capture says where the task went', () async {
    expect((await h.run('task.capture', {'text': 'Milk'})).label.text, 'Saved in your Inbox');
    expect((await h.run('task.capture', {'text': 'Milk tomorrow'})).label.text, 'Added to your plan');
    final r = await h.run('task.capture', {'text': 'Website', 'today': true, 'firstStep': 'Write the headline'});
    expect(r.label.text, 'Chosen for today');
    final id = (r.value! as Map)['id'];
    expect((await h.app.store.list<Subtask>(where: 'task_id = ?', args: [id])).single.title, 'Write the headline');
    for (var i = 0; i < 3; i++) {
      await h.run('task.capture', {'text': 'More $i', 'today': true});
    }
    expect(await h.app.store.list<Task>(where: "focus_day = '2026-07-15'"), hasLength(3), reason: 'never more than three');
    expect((await h.run('task.capture', {'text': 'Fifth', 'today': true})).label.text, 'Added to today');
  });

  group('vague titles', () {
    for (final t in ['website', 'Taxes', 'my thesis', 'Work on the website', 'do taxes', 'New project', 'birthday party']) {
      test('"$t" gets the question', () => expect(Vague.isVague(t), isTrue));
    }
    for (final t in [
      'Call grandmother',
      'Buy milk',
      'Chapter 4',
      'Write the outline for page one',
      'Send invoice to Sam',
      'العربية',
      '',
      'Exercise sheet 5 statistics',
    ]) {
      test('"$t" is fine', () => expect(Vague.isVague(t), isFalse));
    }
  });

  test('the first plan is kept by real settings', () async {
    await h.run('setup.finish', {
      'ageBand': 'adult',
      'intents': <String>[],
      'goal': 'Pass the exam',
      'step': 'Read chapter 1',
      'stepDay': '2026-07-15',
      'stepMin': 1020, //
      'where': 'Library', 'obstacle': 'phone', 'tool': 'social', 'chooseMin': 480, 'focusMin': 25,
    });
    final p = prefs();
    expect((p.flag('onboarded'), p.integer('clarity'), p.strings('tools').join(), p['chooseMin']), (true, 1, 'social', 480));
    final t = (await h.app.store.list<Task>()).single;
    expect(
      (t.title, t.focusDay, t.scheduledMin, t.goalId),
      ('Read chapter 1', '2026-07-15', 1020, (await h.app.store.list<Goal>()).single.id),
    );
    expect(p.map('myPlan')['taskId'], t.id);
    await h.run('day.roll');
    expect(prefs().flag('whatChanged'), isFalse, reason: 'a new person has nothing that changed');
  });
}
