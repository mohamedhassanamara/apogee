import 'dart:convert';
import 'dart:typed_data';

import 'package:apogee/app/providers.dart';
import 'package:apogee/app/screen_service.dart';
import 'package:apogee/core/ui.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:apogee/platform/screen_time.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

/// The system side of Android: usage access, the apps of the phone and when they were open.
class _Phone {
  bool allowed = false;
  String? chosen;
  final visits = <(String, int, int)>[];

  void install() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('apogee/device'),
    (c) async => switch (c.method) {
      'screenAllowed' => allowed,
      'screenRequest' => (allowed = true) ? null : 'canceled',
      'screenApps' => [
        for (final n in ['Clips', 'Feed', 'Maps']) {'id': n.toLowerCase(), 'name': n, 'icon': _dot},
      ],
      'screenChosen' => chosen,
      'screenChoose' => () {
        chosen = c.arguments as String?;
        return null;
      }(),
      'screenEvents' => _events((c.arguments as Map)['from'] as int, ((c.arguments as Map)['apps'] as List).cast<String>()),
      _ => null,
    },
  );

  Map<String, Object> _events(int from, List<String> apps) {
    final names = apps.map((a) => '$a/Main').toList();
    final all = [
      for (final (app, a, b) in visits)
        if (apps.contains(app)) ...[(1, a, app), (0, b, app)],
    ].where((e) => e.$2 >= from).toList()..sort((a, b) => a.$2.compareTo(b.$2));
    return {
      'kinds': Int32List.fromList([for (final e in all) e.$1]),
      'times': Int64List.fromList([for (final e in all) e.$2]),
      'pages': Int32List.fromList([for (final e in all) names.indexOf('${e.$3}/Main')]),
      'names': names,
    };
  }

  static final _dot = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');
}

void main() {
  const min = 60000;
  Future<(UiHarness, _Phone)> open(WidgetTester tester, {bool allowed = false}) async {
    final phone = _Phone()..allowed = allowed;
    final u = await UiHarness.start(tester, overrides: [screenProviderChoice.overrideWithValue(const AndroidScreenTime())]);
    phone.install();
    await u.real(() => u.container.read(screenServiceProvider).start());
    await u.go('/screentime');
    return (u, phone);
  }

  Future<List<(String, int)>> kept(UiHarness u) async => [
    for (final s in await u.real(() => u.h.app.store.list<ScreenSample>(where: 'accepted = 1', order: 'at'))) (s.logicalDay, s.minutes),
  ];

  testWidgets('access, a group with apps from the list, measured minutes, and nothing about closing', (tester) async {
    final (u, phone) = await open(tester);
    final now = u.h.now;
    phone.visits.addAll([('clips', now - 50 * min, now - 30 * min), ('maps', now - 20 * min, now - 5 * min)]);
    await u.tap(find.text('Allow usage access'));
    expect(find.text('Allow usage access'), findsNothing);
    toastClear();
    await u.settle(2);
    await u.tap(find.text('Create a group'));
    expect(find.text('Close the apps at the limit'), findsNothing);
    await tester.enterText(find.byType(TextField).last, 'Short videos');
    await u.settle(1);
    await u.tap(find.text('Continue to choosing apps'));
    await u.settle(2);
    await tester.enterText(find.byType(TextField).last, 'cli');
    await u.settle(1);
    expect(find.text('Maps'), findsNothing);
    await u.tap(find.text('Clips'));
    await u.tap(find.text('Use 1 app'));
    await u.settle(2);
    expect(find.text('≈ 20m'), findsOneWidget);
    expect(find.text('Closed times'), findsNothing);
    expect(find.text('Choose apps'), findsNothing);
    expect(u.container.read(settingsProvider).flag('screenOn'), isTrue);
    // The database, and with it exports and the laptop, never learns which apps they are.
    expect(jsonEncode([for (final g in await u.real(() => u.h.app.store.list<ScreenGroup>())) g.toJson()]), isNot(contains('clips')));
    await u.end();
  });

  testWidgets('asking again adds nothing, new minutes do, and earlier days keep their old apps', (tester) async {
    final (u, phone) = await open(tester, allowed: true);
    final service = u.container.read(screenServiceProvider), today = u.h.app.clock.today, now = u.h.now;
    final id = (await u.real(() async => ((await u.h.run('screen.group', {'name': 'Feeds'})).value! as Map)['id']! as String));
    final yesterday = u.h.app.clock.at(Day.add(today, -1), 720);
    phone.visits.addAll([('feed', yesterday, yesterday + 30 * min), ('feed', now - 20 * min, now - 10 * min)]);
    await u.real(() => service.choose(id, {'feed'}));
    expect(await kept(u), [(today, 10)]);
    await u.real(service.resumed);
    expect(await kept(u), [(today, 10)]);
    phone.visits.add(('feed', now - 5 * min, now - 1 * min));
    await u.real(service.resumed);
    expect(await kept(u), [(today, 10), (today, 14)]);
    expect(await u.real(() => u.h.app.store.list<ScreenSample>(where: 'accepted = 0')), isEmpty);
    await u.end();
  });

  testWidgets('a group whose apps are no longer known asks for them again', (tester) async {
    final (u, phone) = await open(tester, allowed: true);
    await u.run('screen.group', {'name': 'Feeds', 'hasSelection': true});
    await u.real(u.container.read(screenServiceProvider).resumed);
    await u.settle();
    expect(find.text('Choose apps'), findsOneWidget);
    expect(phone.chosen, isNull);
    await u.end();
  });
}
