import 'dart:convert';

import 'package:apogee/app/widget_service.dart';
import 'package:apogee/core/i18n/tr.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

typedef Json = Map<String, Object?>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Harness h;
  final calls = <MethodCall>[];
  var taps = <Json>[];
  setUp(() async {
    I18n.load('en', await rootBundle.loadString('assets/i18n/en.json'));
    h = await Harness.start();
    calls.clear();
    taps = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('apogee/device'), (
      c,
    ) async {
      calls.add(c);
      return c.method == 'widgetTaps' ? jsonEncode(taps) : null;
    });
  });
  tearDown(() => h.close());

  Future<Json> snap() async => (jsonDecode(jsonEncode(await WidgetSnapshot.build(h.app))) as Map).cast<String, Object?>();
  List<Json> days(Json s) => (s['days']! as List).map((d) => (d as Map).cast<String, Object?>()).toList();
  List<Json> of(Json day, String k) => (day[k]! as List).map((d) => (d as Map).cast<String, Object?>()).toList();

  test('tells ahead what comes next today and tomorrow', () async {
    await h.run('checkin.morning');
    await h.make('task.create', {'title': 'Essay', 'scheduledDay': '2026-07-15', 'scheduledMin': 660, 'estimateMin': 60});
    await h.make('task.create', {'title': 'Letter', 'scheduledDay': '2026-07-16', 'scheduledMin': 600, 'estimateMin': 30});
    final d = days(await snap()), m = of(d[0], 'moments');
    expect(d.map((x) => x['day']), ['2026-07-15', '2026-07-16']);
    expect(m.first['title'], 'Essay');
    expect(m.first['label'], 'Up next at 11:00');
    final running = m.firstWhere((x) => x['label'] == 'Now' && x['title'] == 'Essay');
    expect(running['at'], h.app.clock.at('2026-07-15', 660));
    expect(running['detail'], 'until 12:00');
    expect(m.map((x) => x['kind']), contains('landing'));
    expect(
      [for (final x in m) x['at']],
      [
        ...[for (final x in m) x['at']! as int]..sort(),
      ],
    );
    expect(of(d[1], 'moments').map((x) => x['title']), containsAllInOrder(['Set the course for today', 'Letter']));
    expect(of(d[0], 'list').single['title'], 'Essay');
  });

  test('a running timer is followed by what comes after it', () async {
    await h.run('checkin.morning');
    await h.run('focus.start', {'plannedMin': 25, 'intention': 'Outline'});
    final m = of(days(await snap())[0], 'moments');
    expect([m[0]['title'], m[0]['detail']], ['Outline', 'until 10:25']);
    expect(m[1]['at'], h.app.clock.at('2026-07-15', 625));
    expect(m[1]['kind'], isNot('focus'));
  });

  test('with the app lock on, no title leaves the app', () async {
    await h.make('task.create', {'title': 'Secret', 'scheduledDay': '2026-07-15', 'scheduledMin': 660});
    await h.make('habit.create', {'title': 'Secret too'});
    await h.app.settings.set('faceId', true);
    final s = await snap();
    expect(jsonEncode(s), isNot(contains('Secret')));
    expect(of(days(s)[0], 'habits').single['tap'], isFalse);
  });

  test('a tap on a widget becomes a command once, and still counts for yesterday', () async {
    final id = await h.make('habit.create', {'title': 'Read'});
    taps = [
      {'op': 'tap-1', 'habit': id, 'day': '2026-07-15', 'on': true},
      {'op': 'tap-2', 'habit': 'gone', 'day': '2026-07-15', 'on': true},
    ];
    h.forward(days: 1);
    await applyWidgetTaps(h.app);
    await h.run('day.roll');
    final log = (await h.app.store.list<HabitLog>()).single;
    expect([log.logicalDay, log.level], ['2026-07-15', LogLevel.normal]);
    final xp = await h.sum(LedgerKind.xp);
    expect(xp, greaterThan(0));
    expect(calls.last.arguments, ['tap-1', 'tap-2']);
    // Not acknowledged, so it arrives again.
    await h.run('habit.clear', {'id': id, 'day': '2026-07-15'});
    await applyWidgetTaps(h.app);
    expect((await h.app.store.list<HabitLog>()).where((l) => l.level == LogLevel.normal), isEmpty);
    expect((await h.app.store.list<DaySummary>(where: "logical_day = '2026-07-15'")), isNotEmpty);
  });

  test('the Lock Screen timer follows the session', () async {
    final s = WidgetService(h.app);
    await s.start();
    List<Object?> live() => [
      for (final c in calls)
        if (c.method == 'liveFocus') c.arguments,
    ];
    expect(live(), [null], reason: 'clears what an earlier run left');
    calls.clear();
    await h.run('focus.start', {'plannedMin': 25, 'intention': 'Outline'});
    await pumpEventQueue();
    expect((live().single! as Map)['end'], h.now + 25 * 60000);
    h.forward(min: 5);
    await h.run('focus.pause');
    await pumpEventQueue();
    expect((live().last! as Map)['pausedSec'], 20 * 60);
    await h.run('focus.cancel');
    await pumpEventQueue();
    expect(live().last, isNull);
    s.dispose();
  });

  test('only pages of the app can be opened', () {
    expect(widgetPath('/task/ab-12'), '/task/ab-12');
    for (final bad in [null, '', 'https://x.y', '/a/b/c', '/task/../x', '//x']) {
      expect(widgetPath(bad), isNull);
    }
  });
}
