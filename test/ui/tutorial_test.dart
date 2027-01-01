import 'dart:io';

import 'package:apogee/app/format.dart';
import 'package:apogee/core/ui.dart';
import 'package:apogee/domain/content/tutorials.gen.dart';
import 'package:apogee/features/learn/learn_page.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tutorial_kit.dart';
import 'ui_harness.dart';

void main() {
  final phone = tutorials.where((t) => t.phone).toList();

  test('every major feature and every tool has a tutorial', () {
    final own = {for (final t in phone) t.id};
    expect(
      own,
      containsAll([
        'flight', 'today', 'capture', 'launch', 'focus', 'stuck', 'landing', 'day', 'goals', 'habits', 'routines', 'sleep', 'social', //
        'reading', 'sport', 'work', 'station', 'review', 'laptop', 'frog', 'comeback', 'limit', 'season', 'identity', 'urge',
      ]),
    );
    expect({for (final t in tutorials) t.id}.length, tutorials.length);
    for (final t in tutorials) {
      expect(t.steps.length, inInclusiveRange(2, 5), reason: t.id);
      expect(t.sec, lessThanOrEqualTo(60), reason: t.id);
      if (t.phone) expect(lineIcon(t.icon), isNot(LucideIcons.circle), reason: t.id);
    }
  });

  test('every step points at something that exists', () {
    final code = [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')))
        f.readAsStringSync(),
    ].join('\n');
    final anchors = {for (final m in RegExp(r"Anchor\(\s*(?:n == 0 \? )?'([a-z.]+)'").allMatches(code)) m[1]!};
    final commands = {for (final m in RegExp(r"r\['([\w.]+)'\]").allMatches(code)) m[1]!, 'mission.start', 'mission.answer', 'undo'};
    for (final t in phone) {
      for (final s in t.steps) {
        expect(anchors, containsAll(s.ring), reason: '${t.id}: ${s.text.text}');
        expect(commands, containsAll(s.until.where((u) => !u.startsWith('path:'))), reason: t.id);
      }
    }
    final web = [
      for (final f in Directory('web_dashboard/src').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.tsx')))
        f.readAsStringSync(),
    ].join('\n');
    for (final t in tutorials.where((t) => !t.phone)) {
      for (final r in t.steps.expand((s) => s.ring)) {
        expect(web.contains("'$r'") || web.contains('"$r"') || r.startsWith('nav.'), isTrue, reason: '${t.id} points at $r');
      }
    }
  });

  testWidgets('back repeats a step, and leaving halfway leaves nothing behind', (t) async {
    final u = await open(t, 'flight'), x = by('flight');
    final before = await u.real(() => dump(u));
    await read(u, 'Skip this step');
    await at(u, x, 1);
    await read(u, 'Back');
    await at(u, x, 0);
    await read(u, 'Skip this step');
    await u.settle(5);
    await read(u, 'Skip this step');
    await at(u, x, 2);
    await u.tap(find.bySemanticsLabel('Leave the practice'));
    await u.settle(5);
    expect(find.text('Practice. Nothing here is real.'), findsNothing);
    expect(await u.real(() => dump(u)), before);
    expect(u.h.app.settings.current.strings('learned'), isEmpty);
    await u.end();
  });

  testWidgets('small phone, very large text: every tutorial fits', (t) async {
    for (final id in ['flight', 'landing', 'today', 'social']) {
      final u = await open(t, id, size: smallPhone, scale: 1.8);
      expect(t.takeException(), isNull, reason: id);
      for (final s in by(id).steps) {
        await u.tap(find.text(s.until.isEmpty ? (s == by(id).steps.last ? 'Finish' : 'Next') : 'Skip this step'));
        await u.settle(6);
        expect(t.takeException(), isNull, reason: '$id: ${s.text.text}');
      }
      await u.end();
    }
  });

  testWidgets('the library finds, marks and opens', (t) async {
    final u = await UiHarness.start(t, demo: true);
    await u.run('learn.done', {'id': 'capture'});
    await u.go('/me');
    await u.tap(find.text('Learn'));
    expect(find.byType(LearnPage), findsOneWidget);
    expect(find.text('Done, try it again any time'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'bed');
    await u.settle(2);
    expect(find.text('Sleep and the alarm'), findsOneWidget);
    expect(find.text('Your first flight'), findsNothing);
    await u.tap(find.text('Sleep and the alarm'));
    expect(find.text('When to use it'), findsOneWidget);
    await u.end();
  });

  testWidgets('one offer a day, once per feature, never in a session', (t) async {
    final u = await UiHarness.start(t, demo: true, offers: true);
    final offer = find.text('Not now');
    await u.go('/work');
    await u.settle(4);
    expect(offer, findsOneWidget);
    await u.tap(offer);
    await u.back();
    await u.go('/sleep');
    await u.settle(4);
    expect(offer, findsNothing, reason: 'Only one a day');
    await u.back();
    u.h.forward(days: 1);
    await u.run('day.roll');
    await u.go('/work');
    await u.settle(4);
    expect(offer, findsNothing, reason: 'Only once');
    await u.back();
    await u.run('focus.start', {'plannedMin': 25});
    await u.go('/sleep');
    await u.settle(4);
    expect(offer, findsNothing, reason: 'Never during a session');
    await u.back();
    await u.run('focus.cancel');
    await u.go('/sleep');
    await u.settle(4);
    expect(offer, findsOneWidget);
    expect(find.text('Show me (45 sec)'), findsOneWidget);
    await u.end();
  });
}
