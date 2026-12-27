import 'package:apogee/app/providers.dart';
import 'package:apogee/app/screen_service.dart';
import 'package:apogee/core/ui.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/platform/screen_time.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

void main() {
  Future<(UiHarness, FakeScreenTime)> open(WidgetTester tester, {bool permission = true}) async {
    final fake = FakeScreenTime(permission: permission);
    final u = await UiHarness.start(tester, overrides: [screenProviderChoice.overrideWithValue(fake)]);
    await u.real(() => u.container.read(screenServiceProvider).start());
    await u.go('/screentime');
    return (u, fake);
  }

  List<Map<String, Object?>> listOf(FakeScreenTime f, String k) => (f.plan![k]! as List).cast<Map<String, Object?>>();

  testWidgets('permission, first group, measured minutes', (tester) async {
    final (u, fake) = await open(tester, permission: false);
    await u.tap(find.text('Turn on Screen Time'));
    expect(fake.permission, isTrue);
    expect(find.text('Turn on Screen Time'), findsNothing);
    toastClear();
    await u.settle(2);
    await u.tap(find.text('Create a group'));
    await tester.enterText(find.byType(TextField).last, 'Short videos');
    await u.settle(1);
    await u.tap(find.text('Continue to choosing apps'));
    expect(find.text('Short videos'), findsOneWidget);
    expect(listOf(fake, 'groups').single['name'], 'Short videos');
    final id = listOf(fake, 'groups').single['id']! as String;
    fake.use(id, 25, u.h.now);
    await u.real(u.container.read(screenServiceProvider).resumed);
    await u.settle();
    expect(find.text('≈ 25m'), findsOneWidget);
    expect(find.textContaining('Day 1 of 7'), findsOneWidget);
    await u.end();
  });

  testWidgets('closed times reach iOS and one tap removes all of them', (tester) async {
    final (u, fake) = await open(tester);
    await u.run('screen.group', {'name': 'Feeds', 'hasSelection': true});
    await u.tap(find.text('Wind-down and night'));
    await u.tap(find.text('First 30 minutes of the day'));
    expect(listOf(fake, 'periods').map((p) => p['id']), containsAll(['windDown0', 'morning0']));
    await u.run('focus.start', {'plannedMin': 25});
    expect(fake.plan!['focusUntil'], u.h.now + 25 * 60000);
    await u.run('focus.cancel');
    expect(fake.plan!['focusUntil'], isNull);
    await u.tap(find.text('Remove all blocks now'));
    expect(fake.lifted, 1);
    expect(listOf(fake, 'periods'), isEmpty);
    expect(u.container.read(settingsProvider).flag('blockFocus'), isFalse);
    await u.end();
  });

  testWidgets('the pause comes first, then a pass, three a day', (tester) async {
    final (u, fake) = await open(tester);
    final id = (await tester.runAsync(
      () async => ((await u.h.run('screen.group', {'name': 'Feeds', 'hasSelection': true})).value! as Map)['id']! as String,
    ))!;
    await u.settle();
    for (var i = 0; i < 3; i++) {
      await u.go('/pass?group=$id');
      expect(find.text('5 min'), findsNothing);
      await tester.pump(const Duration(seconds: 11));
      await u.settle(2);
      await u.tap(find.text('5 min'));
      toastClear();
      await u.settle(2);
    }
    expect(fake.passes, {id: 5});
    await u.go('/pass?group=$id');
    await tester.pump(const Duration(seconds: 11));
    await u.settle(2);
    expect(find.textContaining('All 3 passes'), findsOneWidget);
    await u.end();
  });

  testWidgets('deleting everything also clears iOS', (tester) async {
    final (u, fake) = await open(tester);
    await u.run('data.wipe', {'confirm': 'DELETE'});
    await u.settle();
    expect(fake.forgotten, isTrue);
    await u.end();
  });

  testWidgets('without Screen Time minutes are typed in', (tester) async {
    final u = await UiHarness.start(tester, at: '/screentime');
    await u.run('screen.group', {'name': 'Feeds'});
    expect(find.text('Closed times'), findsNothing);
    await u.tap(find.text('Enter yesterday'));
    await u.tap(find.text('Save'));
    final s = await u.real(() => u.h.app.store.list<ScreenSample>());
    expect((s.single.minutes, s.single.logicalDay, s.single.source), (60, '2026-07-14', DataSource.manual));
    await u.end();
  });
}
