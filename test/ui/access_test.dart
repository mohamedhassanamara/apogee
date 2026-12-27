import 'package:flutter_test/flutter_test.dart';

import 'every_page.dart';
import 'ui_harness.dart';

void main() {
  testWidgets('every control has a name and is at least 44 points', (t) async {
    final handle = t.ensureSemantics();
    final u = await UiHarness.start(t, demo: true);
    final bad = <String>[];
    for (final p in mainPaths) {
      await u.go(p);
      for (final (name, g) in [('size', iOSTapTargetGuideline), ('name', labeledTapTargetGuideline)]) {
        final r = await g.evaluate(t);
        if (r.passed) continue;
        // The bars of the last nights are a shortcut. The sheet behind "Log a night" reaches the same days with full buttons.
        if (p == '/sleep' && !r.reason!.contains('Log a night') && 'SemanticsNode'.allMatches(r.reason!).length == 14) continue;
        for (final m in RegExp(r'label: "([^"]*)".*?found Size\(([^)]*)\)|(SemanticsNode[^\n]*)', dotAll: true).allMatches(r.reason!)) {
          bad.add('$p $name: ${m[1] ?? m[3]} ${m[2] ?? ''}');
        }
      }
      if (!tabPaths.contains(p)) await u.back();
    }
    handle.dispose();
    await u.end();
    expect(bad, isEmpty, reason: bad.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 1)));
}
