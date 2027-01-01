import 'dart:convert';
import 'dart:io';

import 'package:apogee/data/commands/import_commands.dart';
import 'package:apogee/data/db/database.dart';
import 'package:apogee/data/db/safety.dart';
import 'package:apogee/data/errors.dart';
import 'package:apogee/data/store.dart';
import 'package:apogee/domain/automation/ai_plan.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../support/harness.dart';
import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;

void main() {
  group('schema', () {
    test('a fresh database and an upgraded one both match the recorded version', () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      for (final from in [1, AppDatabase.version]) {
        final db = AppDatabase(await verifier.startAt(from));
        await verifier.migrateAndValidate(db, AppDatabase.version);
        await db.close();
      }
    });

    test('the upgrade keeps every row and leaves a copy of the old file', () async {
      final dir = Directory.systemTemp.createTempSync('apogee'), file = File('${dir.path}/apogee.sqlite');
      addTearDown(() => dir.deleteSync(recursive: true));
      final old = v1.DatabaseAtV1(NativeDatabase(file));
      const base = '100, 100, 1, NULL';
      await old.customStatement(
        "INSERT INTO tasks (id, created_at, updated_at, revision, deleted_at, title, notes, status, priority, actual_min, locked, tags, blocked_by, focus_day, postpone_count, stuck_handled_at, sort_order) VALUES ('t', $base, 'Old', '', 'todo', 2, 7, 0, '[\"x\"]', '[]', '2026-07-15', 1, 0, 1)",
      );
      await old.customStatement(
        "INSERT INTO goals (id, created_at, updated_at, revision, deleted_at, title, why, unit, mode, start_value, target_value, current_value, start_day, status, sort_order) VALUES ('g', $base, 'Goal', 'why', '', 'manual', 0, 10, 4, '2026-01-01', 'active', 0)",
      );
      await old.customStatement(
        "INSERT INTO ledger (id, created_at, updated_at, revision, deleted_at, source_key, base_key, kind, amount, logical_day, at, reason) VALUES ('l', $base, 'k', 'k', 'xp', 30, '2026-07-01', 100, 'task')",
      );
      await old.close();

      keepBeforeUpgrade(file);
      final db = AppDatabase(NativeDatabase(file)), store = EntityStore(db);
      final t = (await store.get<Task>('t'))!, g = (await store.get<Goal>('g'))!;
      expect((t.title, t.actualMin, t.focusDay, t.frogDay, t.cue), ('Old', 7, '2026-07-15', null, null));
      expect(t.tags, ['x']);
      expect((g.why, g.currentValue, g.identity), ('why', 4, null));
      expect(await store.scalar('SELECT SUM(amount) FROM ledger'), 30);
      expect(await store.list<Season>(), isEmpty);
      await db.close();

      expect(copiesOf(file), hasLength(1));
      final copy = sqlite3.open(copiesOf(file).single.path);
      expect(copy.select('PRAGMA user_version').first.values.first, 1);
      expect(copy.select('SELECT title FROM tasks').first.values.first, 'Old');
      copy.close();
      keepBeforeUpgrade(file);
      expect(copiesOf(file), hasLength(1));
    });
  });

  test('export then import gives identical data', () async {
    final a = await Harness.start();
    final t = await a.make('task.create', {
      'title': 'Émile "quoted"',
      'tags': ['x'],
      'recurrence': {'kind': 'daily'},
      'scheduledDay': '2026-07-15',
    });
    a.forward(min: 5);
    await a.run('task.complete', {'id': t});
    final h = await a.make('habit.create', {'title': 'Read', 'type': 'count', 'target': 20.0});
    await a.run('habit.log', {'id': h, 'value': 20});
    await a.run('checkin.evening', {'note': 'private thoughts'});
    await a.run('entity.create', {
      'type': 'savedView',
      'data': {
        'name': 'v',
        'config': {
          'a': [1, 2],
        },
      },
    });
    final backup = (jsonDecode(jsonEncode(await exportBackup(a.app))) as Map).cast<String, Object?>();

    final b = await Harness.start();
    await b.make('task.create', {'title': 'will be replaced'});
    await b.run('data.import', {'backup': backup});
    final again = await exportBackup(b.app);
    expect(jsonEncode(again['entities']), jsonEncode(backup['entities']));
    expect((again['settings']! as Map)['firstDay'], (backup['settings']! as Map)['firstDay']);
    await a.close();
    await b.close();
  });

  test('a damaged backup changes nothing', () async {
    final h = await Harness.start();
    await h.make('task.create', {'title': 'stay'});
    for (final bad in <Map<String, Object?>>[
      {'format': 'x'},
      {
        'format': backupFormat,
        'version': 1,
        'entities': {'nope': <Object>[]},
      },
      {
        'format': backupFormat,
        'version': 1,
        'entities': {
          'task': [
            {'id': 'a'},
          ],
        },
      },
      {
        'format': backupFormat,
        'version': 1,
        'entities': {'pairedBrowser': <Object>[]},
      },
    ]) {
      await expectLater(h.run('data.import', {'backup': bad}), throwsA(isA<InvalidInput>()));
    }
    expect((await h.app.store.list<Task>()).single.title, 'stay');
    await h.close();
  });

  test('copies for the laptop leave journal text out', () async {
    final h = await Harness.start();
    await h.run('checkin.evening', {'note': 'secret'});
    await h.run('review.save', {'weekStart': '2026-07-13', 'wins': 'secret'});
    expect(jsonEncode(await exportBackup(h.app, includePrivate: false)), isNot(contains('secret')));
    await h.close();
  });

  test('wipe removes everything', () async {
    final h = await Harness.start();
    await h.make('task.create', {'title': 'x'});
    await h.run('data.wipe');
    for (final s in entitySpecs.values.where((s) => s.name != 'appliedOperation')) {
      expect(await h.app.store.scalar('SELECT COUNT(*) FROM ${s.table}'), 0, reason: s.name);
    }
    expect(h.app.settings.current.text('firstDay'), isNull);
    await h.close();
  });

  test('CSV is safe to open in a spreadsheet', () {
    expect(
      csvOf([
        ['a,b', 'say "hi"', '=SUM(A1)', 3, null, -2],
      ]),
      '"a,b","say ""hi""",\'=SUM(A1),3,,-2',
    );
  });

  group('AI plan', () {
    const answer = '''Sure! Here is your plan:
```json
{"goals":[{"title":"Run 10k","deadline":"2026-10-01","milestones":["5k",{"title":"8k","due":"2026-09-01"}]}],
 "projects":[{"title":"Training","goal":"Run 10k"}],
 "tasks":[{"title":"Buy shoes","project":"Training","minutes":45,"priority":3,"day":"2026-07-16","time":"17:30","subtasks":["measure feet"]},{"title":"","minutes":5},{"title":"Old","due":"2026-13-01"}],
 "habits":[{"title":"Run","perWeek":3,"cue":"after work"}],
 "routines":[{"title":"Warm-up","steps":[{"title":"Stretch","minutes":4},"Drink"]},{"title":"Empty"}],
 "extra":1}
```''';
    test('preview explains what will be left out', () {
      final p = AiPlan.parse(answer, today: '2026-07-15');
      expect((p.ok, p.count, p.problems.length), (true, 6, 4));
      expect(p.tasks.first['scheduledMin'], 1050);
    });
    test('imports as one undoable action', () async {
      final h = await Harness.start();
      await h.run('ai.import', {
        'text': answer,
        'skip': ['tasks:1'],
      });
      expect(await h.app.store.list<Milestone>(), hasLength(2));
      final t = (await h.app.store.list<Task>()).single;
      expect(t.projectId, (await h.app.store.list<Project>()).single.id);
      expect((await h.app.store.list<RoutineStep>()).map((s) => s.durationSec), containsAll([240, 300]));
      await h.run('undo');
      for (final n in [
        await h.app.store.list<Task>(),
        await h.app.store.list<Goal>(),
        await h.app.store.list<Habit>(),
        await h.app.store.list<Routine>(),
        await h.app.store.list<Subtask>(),
      ]) {
        expect(n, isEmpty);
      }
      await h.close();
    });
    test('bad answers give a reason and never throw', () {
      for (final s in ['', 'no json', '{"tasks": [', '{"tasks": "x"}', '[]', '{"tasks":[1,2]}', '{}', '{"tasks":[{"title":{}}]}']) {
        final p = AiPlan.parse(s, today: '2026-07-15');
        expect(p.ok, isFalse, reason: s);
        expect(p.problems, isNotEmpty, reason: s);
      }
    });
  });
}
