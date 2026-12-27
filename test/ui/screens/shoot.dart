import 'package:apogee/core/ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui_harness.dart';

/// Pictures of every main screen: SHOTS=folder flutter test test/ui/screens
void shootAll(String device, Size size, Brightness b) {
  const screens = {
    'today': '/today', 'plan': '/plan', 'focus': '/focus', 'station': '/station', 'me': '/me', //
    'launch': '/launch',
    'landing': '/landing',
    'sleep': '/sleep',
    'wake': '/wake',
    'books': '/books',
    'sport': '/sport',
    'work': '/work',
    'notifications': '/notifications',
    'goal-edit': '/goal-edit',
    'habit-new': '/habit-new',
    'habit-edit': '/habit-edit',
    'routine-new': '/routine-new',
    'routine-edit': '/routine-edit?template=calmMorning',
  };
  testWidgets('$device ${b.name}', (tester) async {
    final u = await UiHarness.start(tester, size: size, brightness: b, demo: true);
    for (final e in screens.entries) {
      await u.go(e.value);
      await u.shot('$device-${b.name}/${e.key}');
      expect(tester.takeException(), isNull, reason: e.key);
      if (!const {'/today', '/plan', '/focus', '/station', '/me'}.contains(e.value)) await u.back();
    }
    Future<String> first(String table, [String where = '1']) async => (await tester.runAsync(
      () async => (await u.h.app.store.rows('SELECT id FROM $table WHERE deleted_at IS NULL AND $where LIMIT 1')).single['id']! as String,
    ))!;
    for (final (name, path) in [
      ('task', '/task/${await first('tasks', "title = 'Write the services page'")}'),
      ('project', '/project/${await first('projects')}'),
      ('goal', '/goal/${await first('goals')}'),
      ('habit', '/habit/${await first('habits')}'),
      ('book', '/book/${await first('books', "status = 'reading'")}'),
      ('routine', '/routine/${await first('routines')}'),
    ]) {
      await u.go(path);
      await u.shot('$device-${b.name}/$name');
      expect(tester.takeException(), isNull, reason: name);
      await u.back();
    }
    await u.go('/plan');
    for (final t in ['Day', 'Habits', 'Goals']) {
      await u.tap(find.text(t));
      await u.shot('$device-${b.name}/plan-${t.toLowerCase()}');
      expect(tester.takeException(), isNull, reason: t);
    }
    final routine = await first('routines');
    await u.run('routine.start', {'id': routine});
    await u.go('/player');
    await u.shot('$device-${b.name}/player');
    await u.back();
    await u.run('focus.start', {'plannedMin': 25, 'intention': 'Finish the first paragraph'});
    await u.go('/focus');
    await u.shot('$device-${b.name}/focus-running');
    expect(tester.takeException(), isNull);
    await u.go('/today');
    await u.tap(find.bySemanticsLabel('Quick capture'));
    await tester.enterText(find.byType(TextField).last, 'Send report tomorrow 3pm 45m #work !high');
    await u.settle(2);
    await u.shot('$device-${b.name}/capture');
    expect(tester.takeException(), isNull);
    await u.end();
  });
}
