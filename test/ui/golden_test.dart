@TestOn('mac-os')
library;

import 'package:apogee/core/ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

/// The main screens must not change by accident. After a wanted change: flutter test test/ui/golden_test.dart --update-goldens
void main() {
  const pages = {
    'today': '/today', 'plan': '/plan?view=inbox', 'days': '/plan?view=days', 'progress': '/progress', //
    'choose': '/choose', 'close': '/close', 'tools': '/tools',
  };
  for (final (name, size, b) in [('small-light', smallPhone, Brightness.light), ('large-dark', largePhone, Brightness.dark)]) {
    testWidgets('main screens, $name', (t) async {
      final u = await UiHarness.start(t, size: size, brightness: b, demo: true);
      for (final p in pages.entries) {
        await u.go(p.value);
        await u.settle(4);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name-${p.key}.png'));
        if (p.key == 'choose' || p.key == 'close' || p.key == 'tools') await u.back();
      }
      await u.end();
    });
  }
}
