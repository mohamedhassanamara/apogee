import 'dart:convert';

import 'package:apogee/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late Harness h;
  setUp(() async => h = await Harness.start());
  tearDown(() => h.close());

  test('a phone that used the simplified version opens with everything it had', () async {
    await h.app.settings.set('onboarded', true);
    final id = await h.make('task.create', {
      'title': 'Taxes',
      'tags': ['waiting'],
    });
    await h.make('habit.create', {'title': 'Walk'});
    final db = h.app.store.db;
    for (final e in {
      'clarity': 1,
      'whatChanged': true,
      'tools': <String>[],
      'gameMode': 'quiet',
      'calm': {'day': '2026-07-15', 'taskId': id},
      'learned': ['capture'],
      'showEverything': false,
      'introSeen': ['mission'],
    }.entries) {
      await db.customStatement('INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)', [e.key, jsonEncode(e.value)]);
    }
    await h.app.settings.load();
    h.forward(days: 1);
    await h.run('day.roll');
    expect((await h.get<Task>(id)).title, 'Taxes');
    expect(await h.app.store.list<Habit>(), hasLength(1));
    expect(h.app.settings.current.strings('learned'), ['capture']);
    await h.run('learn.offer', {'id': 'focus'});
    await h.run('learn.done', {'id': 'focus'});
    expect(h.app.settings.current.strings('learned'), ['capture', 'focus']);
    expect(h.app.settings.current.text('tipDay'), h.app.clock.today);
  });

  group('getting unstuck', () {
    late String id;
    setUp(() async => id = await h.make('task.create', {'title': 'Taxes', 'scheduledDay': '2026-07-15'}));

    test('a question becomes the first step', () async {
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

    test('splitting a priority makes its first part the priority', () async {
      await h.run('task.focus', {
        'ids': [id],
      });
      await h.run('task.stuck', {
        'id': id,
        'choice': 'split',
        'parts': ['Find the folder', 'Fill page one'],
      });
      expect((await h.app.store.list<Task>(where: "focus_day = '2026-07-15'")).single.title, 'Find the folder');
    });
  });

  test('capture says where the task went', () async {
    expect((await h.run('task.capture', {'text': 'Milk'})).label.text, 'Saved in your inbox');
    expect((await h.run('task.capture', {'text': 'Milk today'})).label.text, 'Added to today');
    expect((await h.run('task.capture', {'text': 'Milk tomorrow'})).label.text, 'Added to your plan');
  });
}
