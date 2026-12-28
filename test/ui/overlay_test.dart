import 'package:apogee/app/lock.dart';
import 'package:apogee/features/game/celebration_plan.dart';
import 'package:apogee/features/game/celebrations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

class _NoGuard extends Guard {
  @override
  Future<bool> check(String reason) async => false;
}

/// Layers above every page have no page to take their text style from. The harness checks each frame for stray text.
void main() {
  testWidgets('every celebration and the banner', (t) async {
    final u = await UiHarness.start(t);
    final n = u.container.read(celebrationsProvider.notifier);
    for (final show in Show.values) {
      n.add(
        Celebration(
          show: show,
          title: 'Title ${show.name}',
          args: const {'days': 3, 'level': 2, 'rank': 1, 'module': 'workDeck'},
          lines: const ['Detail'],
        ),
      );
      await u.settle(1);
      expect(find.text('Title ${show.name}'), findsOneWidget);
      var banner = false;
      for (var i = 0; i < 40 && u.container.read(celebrationsProvider) != null; i++) {
        await u.settle(1);
        banner |= u.container.read(celebrationsProvider)?.show == null && find.text('Detail').evaluate().isNotEmpty;
      }
      expect(banner, isTrue, reason: 'banner after ${show.name}');
      expect(u.container.read(celebrationsProvider), isNull);
    }
    await u.end();
  });
  testWidgets('the locked app', (t) async {
    final u = await UiHarness.start(t, overrides: [guardProvider.overrideWithValue(_NoGuard())]);
    await u.real(() => u.h.app.settings.set('faceId', true));
    await u.restart();
    expect((find.text('Apogee').evaluate().length, find.text('Unlock').evaluate().length), (1, 1));
    await u.end();
  });
  testWidgets('pages behind a tap', (t) async {
    final u = await UiHarness.start(t, demo: true);
    Future<String> first(String table) async =>
        (await u.real(() => u.h.app.store.rows('SELECT id FROM $table WHERE deleted_at IS NULL LIMIT 1'))).first['id']! as String;
    final routine = await first('routines');
    for (final p in [
      '/task/${await first('tasks')}',
      '/project/${await first('projects')}',
      '/project-edit',
      '/goal/${await first('goals')}',
      '/habit/${await first('habits')}',
      '/routine/$routine',
      '/routine-edit?id=$routine',
      '/book/${await first('books')}',
      '/pass?group=${await first('screen_groups')}',
      '/wake',
      '/welcome',
      '/dev',
    ]) {
      await u.go(p);
      expect(t.takeException(), isNull, reason: p);
      await u.back();
    }
    await u.run('routine.start', {'id': routine});
    await u.go('/player');
    await u.back();
    await u.end();
  });
}
