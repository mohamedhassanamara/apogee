import 'dart:io';
import 'dart:ui' as ui;

import 'package:apogee/app/router.dart' show tabPaths;
import 'package:apogee/core/ui.dart';
import 'package:apogee/features/game/celebration_plan.dart';
import 'package:apogee/features/game/stage.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui_harness.dart';

/// Pictures of every main screen: SHOTS=folder flutter test test/ui/screens
void shootAll(String device, Size size, Brightness b) {
  const screens = {
    'today': '/today', 'plan-inbox': '/plan?view=inbox', 'plan-days': '/plan?view=days', 'plan-goals': '/plan?view=goals', //
    'progress': '/progress', 'station': '/station', 'profile': '/me', 'choose': '/choose', 'close': '/close', //
    'overwhelmed': '/overwhelmed', 'session-start': '/focus', 'tools': '/tools', 'tool': '/tool/routines', 'my-plan': '/my-plan', //
    'how': '/how', 'changed': '/changed', 'habits': '/habits', 'routines': '/routines', 'settings': '/settings', //
    'advanced': '/advanced', 'laptop': '/mission', 'reset': '/review', 'insights': '/insights',
    'sleep': '/sleep',
    'wake': '/wake',
    'books': '/books',
    'sport': '/sport',
    'work': '/work',
    'notifications': '/notifications',
    'screentime': '/screentime',
    'shop': '/shop',
    'achievements': '/achievements',
    'arrange': '/arrange',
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
      if (!tabPaths.contains(Uri.parse(e.value).path)) await u.back();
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
    final routine = await first('routines');
    await u.run('routine.start', {'id': routine});
    await u.go('/player');
    await u.shot('$device-${b.name}/player');
    await u.back();
    await u.run('focus.start', {'plannedMin': 60, 'taskId': await first('tasks', "title = 'Write the services page'")});
    await u.go('/focus');
    await u.shot('$device-${b.name}/session');
    expect(tester.takeException(), isNull);
    await u.back();
    await u.go('/today');
    await u.tap(find.bySemanticsLabel('Capture something'));
    await tester.enterText(find.byType(TextField).last, 'Send report tomorrow 3pm 45m #work !high');
    await u.settle(2);
    await u.shot('$device-${b.name}/capture');
    expect(tester.takeException(), isNull);
    await u.end();
  });
}

/// Film strips of every big sequence.
void shootStages(Brightness b) => testWidgets('stages ${b.name}', (tester) async {
  await tester.runAsync(loadFonts);
  tester.view
    ..physicalSize = const Size(402 * 8, 874 * 7) / 2
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(b),
      home: RepaintBoundary(
        key: key,
        child: Builder(
          builder: (context) => Column(
            children: [
              for (final (show, args) in <(Show, Map<String, Object?>)>[
                (Show.day, {'days': 12}),
                (Show.level, {'level': 7}),
                (Show.rank, {'rank': 3}),
                (Show.module, {'module': 'workDeck', 'level': 3}),
                (Show.boss, {'title': 'The Drift'}),
                (Show.goal, {}),
                (Show.dock, {}),
              ])
                Expanded(
                  child: Row(
                    children: [
                      for (final t in const [0.12, 0.26, 0.38, 0.48, 0.56, 0.66, 0.8, 1.0])
                        Expanded(
                          child: ColoredBox(
                            color: context.c.skyTop,
                            child: ClipRect(
                              child: CustomPaint(painter: StagePainter(show, t, args, context.c, context.t), size: Size.infinite),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  await tester.runAsync(() async {
    final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final f = File('${Platform.environment['SHOTS'] ?? 'docs/screenshots'}/stages-${b.name}.png');
    await f.create(recursive: true);
    await f.writeAsBytes(data!.buffer.asUint8List());
  });
});
