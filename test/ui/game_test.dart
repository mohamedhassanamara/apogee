import 'package:apogee/app/providers.dart';
import 'package:apogee/core/ui.dart';
import 'package:apogee/data/commands/commands.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/features/game/art.dart';
import 'package:apogee/features/game/art.gen.dart';
import 'package:apogee/features/game/celebration_plan.dart';
import 'package:apogee/features/game/celebrations.dart';
import 'package:apogee/features/game/juno.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

void main() {
  test('every drawing is complete and readable', () {
    expect(modulesArt.keys.toSet(), ModuleKey.values.map((k) => k.name).toSet());
    for (final e in modulesArt.entries) {
      for (var l = 2; l <= 5; l++) {
        expect(e.value.where((s) => s.from == l), isNotEmpty, reason: '${e.key} looks the same at level $l');
      }
    }
    final ink = inkOf(AppColors.dark);
    for (final s in [
      ...modulesArt.values.expand((v) => v),
      ...decorArt.values.expand((v) => v),
      ...junoArt, ...badgeArt, ...driftArt, ...backlogArt, ...coreArt, ...solarArt, //
    ]) {
      ink(s.color);
      if (s.path != null) expect(svgPath(s.path!).getBounds().isEmpty && s.kind == 'p', isFalse);
    }
  });

  test('things that happen together become one celebration, the biggest leads', () {
    final c = Celebration.of(const [
      GameEvent('questDone', {'title': 'Finish 3 tasks'}),
      GameEvent('streak', {'days': 7}),
      GameEvent('dayComplete', {'day': '2026-07-15'}),
      GameEvent('levelUp', {'level': 4}),
      GameEvent('shieldEarned'),
      GameEvent('achievement', {'title': 'One week up'}),
      GameEvent('achievement', {'title': 'Checklist'}),
    ])!;
    expect(c.show, Show.level);
    expect(c.lines, hasLength(4));
    expect(c.lines.first, 'Today counts');
    expect(c.lines.last, 'and 2 more');
    expect(Celebration.of(const [GameEvent('settings')]), isNull);
    expect(
      Celebration.of(const [
        GameEvent('questDone', {'title': 'A'}),
      ])!.show,
      isNull,
    );
  });

  testWidgets('finishing the first priority celebrates once, a tap skips it', (tester) async {
    final u = await UiHarness.start(tester);
    final id = (await tester.runAsync(() => u.h.make('task.create', {'title': 'Call the bank'})))!;
    await u.run('task.focus', {
      'ids': [id],
    });
    await tester.runAsync(() => u.h.run('task.complete', {'id': id}));
    await tester.pump(Motion.standard);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(u.container.read(celebrationsProvider)?.show, isNotNull);
    await tester.tapAt(const Offset(200, 300));
    await tester.pump();
    await tester.pump(Motion.standard);
    await tester.pump(Motion.standard);
    expect(u.container.read(celebrationsProvider)?.show, isNull);
    await u.settle(20);
    expect(u.container.read(celebrationsProvider), isNull);
    await u.end();
  });

  testWidgets('the station opens a module and leads to its place', (tester) async {
    final u = await UiHarness.start(tester, demo: true, at: '/station');
    await u.tap(find.bySemanticsLabel(RegExp('^Sleep Pod')));
    expect(find.text('Grows with nights on plan'), findsOneWidget);
    await u.tap(find.text('Open sleep'));
    expect(find.text('Sleep'), findsWidgets);
    await u.end();
  });

  testWidgets('own reward, purchase and outfit', (tester) async {
    final u = await UiHarness.start(tester, demo: true, at: '/shop');
    Future<int> coins() async => (await tester.runAsync(() => u.h.sum(LedgerKind.coin)))!;
    final before = await coins();
    expect(before, greaterThan(100));
    await u.tap(find.text('Add').evaluate().isEmpty ? find.text('Add a reward') : find.text('Add'));
    await tester.enterText(find.byType(TextField).last, 'Scroll TikTok');
    await u.settle(2);
    await u.tap(find.text('Save'));
    expect(find.textContaining('never for sale'), findsOneWidget);
    toastClear();
    await u.settle(3);
    await tester.enterText(find.byType(TextField).last, 'Long bath');
    await u.settle(2);
    await u.tap(find.text('Save'));
    expect(u.container.read(shopProvider).value!.map((i) => i.title), contains('Long bath'));
    await u.tap(find.text('Flower'));
    final buy = find.text('Buy for 70 coins');
    if (buy.evaluate().isNotEmpty) {
      await u.tap(buy);
      expect(await coins(), before - 70);
    }
    expect(u.container.read(outfitProvider), 'flower');
    await u.end();
  });

  testWidgets('swapping two modules is saved', (tester) async {
    final u = await UiHarness.start(tester, demo: true, at: '/arrange');
    int slot(ModuleKey k) => u.container.read(stationProvider).value!.modules.firstWhere((m) => m.key == k).slot;
    final a = slot(ModuleKey.library), b = slot(ModuleKey.gymBay);
    await u.tap(find.bySemanticsLabel('Choose Library'));
    await u.tap(find.bySemanticsLabel('Choose Gym Bay'));
    expect((slot(ModuleKey.library), slot(ModuleKey.gymBay)), (b, a));
    await u.end();
  });

  testWidgets('Juno speaks at the station when it helps, and can be muted', (tester) async {
    final u = await UiHarness.start(tester, at: '/station');
    // Nothing useful to say, so nothing is said.
    expect(find.bySemanticsLabel(RegExp('^Juno: ')), findsNothing);
    await u.run('day.lowPower', {'on': true});
    final says = u.container.read(junoSaysProvider)!;
    expect(find.bySemanticsLabel(RegExp('^Juno: ')), findsOneWidget);
    expect(u.container.read(settingsProvider).map('juno').keys, contains(says.key));
    await u.run('settings.set', {'key': 'junoMuted', 'value': true});
    expect(find.bySemanticsLabel(RegExp('^Juno: ')), findsNothing);
    await u.end();
  });
}
