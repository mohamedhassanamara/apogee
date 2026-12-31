import 'package:apogee/app/mission_service.dart';
import 'package:apogee/app/providers.dart';
import 'package:apogee/core/ui.dart';
import 'package:apogee/server/addresses.dart';
import 'package:apogee/server/mission_server.dart';
import 'package:flutter_test/flutter_test.dart';

import '../entry_test.dart' show NoAssets;
import '../ui_harness.dart';

/// Welcome, Mission Control and everything reached from Me.
void shootEntry(String name, Size size, Brightness b) {
  final dir = 'entry-$name-${b.name}';
  testWidgets('$dir welcome', (t) async {
    final u = await UiHarness.start(t, size: size, brightness: b, onboarded: false);
    await u.shot('$dir/w1');
    await u.tap(find.text('Let\'s start'));
    await u.tap(find.text('Pass my exams').last);
    await u.shot('$dir/w2');
    await u.tap(find.text('Next'));
    await t.enterText(find.byType(TextField).first, 'List the topics I have to study');
    await u.settle(2);
    await u.shot('$dir/w3');
    await u.tap(find.text('Next'));
    await u.tap(find.text('My phone distracts me'));
    await u.shot('$dir/w4');
    await u.tap(find.text('Next'));
    await u.tap(find.text('18 or older'));
    await u.shot('$dir/w5');
    await u.tap(find.text('See my plan'));
    await u.shot('$dir/w5-plan');
    expect(t.takeException(), isNull);
    await u.tap(find.text('Start with my first step'));
    await u.shot('$dir/w6-today');
    expect(t.takeException(), isNull);
    await u.end();
  });
  testWidgets('$dir pages', (t) async {
    late MissionServer server;
    final u = await UiHarness.start(
      t,
      size: size,
      brightness: b,
      demo: true,
      overrides: [
        missionServerProvider.overrideWith(
          (ref) => server = MissionServer(
            app: ref.watch(appProvider),
            assets: NoAssets(),
            findAddresses: () async => const [LocalAddress('192.168.1.23', 'en0', NetworkKind.wifi)],
          ),
        ),
      ],
    );
    for (final p in ['me', 'insights', 'settings', 'data', 'archive', 'review', 'mission']) {
      await u.go('/$p');
      await u.shot('$dir/p-$p');
      expect(t.takeException(), isNull, reason: p);
      if (p == 'settings' || p == 'insights' || p == 'review') {
        await t.drag(find.byType(Scrollable).last, const Offset(0, -600));
        await u.settle(2);
        await u.shot('$dir/p-$p-2');
        expect(t.takeException(), isNull, reason: p);
      }
      if (p != 'me' && p != 'mission') await u.back();
    }
    await u.real(() => u.h.app.settings.set('serverPort', 19600 + b.index * 40 + size.width.round() % 40));
    await u.real(() => server.start());
    await u.settle(6);
    await u.shot('$dir/m1-live');
    server.askPairing('192.168.1.50', 'Mozilla/5.0 (Macintosh) Safari/605');
    await u.settle(3);
    await u.shot('$dir/m2-pair');
    await u.tap(find.text('Allow once'));
    await t.pump(const Duration(seconds: 41));
    await u.settle(6);
    await u.shot('$dir/m3-quiet');
    await u.real(() => server.stop());
    await u.go('/today');
    expect(t.takeException(), isNull);
    await u.end();
  });
}
