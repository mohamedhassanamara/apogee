@Tags(['slow'])
library;

import 'package:apogee/app/screen_service.dart';
import 'package:apogee/core/ui.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/platform/screen_time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui_harness.dart';

/// The measuring state of Screen Time, which the demo data alone does not show.
void main() {
  for (final b in Brightness.values) {
    testWidgets('screen time ${b.name}', (tester) async {
      final fake = FakeScreenTime(permission: true);
      final u = await UiHarness.start(tester, demo: true, brightness: b, overrides: [screenProviderChoice.overrideWithValue(fake)]);
      final groups = await u.real(() => u.h.app.store.list<ScreenGroup>());
      for (final g in groups) {
        await u.run('screen.group', {'id': g.id, 'hasSelection': true});
        fake.use(g.id, 25, u.h.now);
      }
      await u.real(() => u.container.read(screenServiceProvider).start());
      await u.go('/screentime');
      await u.shot('st-${b.name}/1-top');
      expect(tester.takeException(), isNull);
      await u.seek(find.text('Remove all blocks now'));
      await tester.ensureVisible(find.text('Remove all blocks now'));
      await u.settle(1);
      await u.shot('st-${b.name}/2-blocks');
      await u.tap(find.text('Add'));
      await u.shot('st-${b.name}/3-period');
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.text('New closed time'))).pop();
      await u.settle(2);
      await u.go('/pass?group=${groups.first.id}');
      await tester.pump(const Duration(seconds: 2));
      await u.shot('st-${b.name}/4-breath');
      await tester.pump(const Duration(seconds: 9));
      await u.settle(2);
      await u.shot('st-${b.name}/5-pass');
      expect(tester.takeException(), isNull);
      await u.end();
    });
  }
}
