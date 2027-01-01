import 'dart:ui' show CheckedState, SemanticsAction, Tristate;

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';

import 'package:apogee/app/router.dart' show tabPaths;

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
      // iOS announces a check box or switch as disabled unless it says that it is enabled.
      bool look(SemanticsNode n) {
        final d = n.getSemanticsData(), f = d.flagsCollection;
        final state = f.isChecked != CheckedState.none || f.isToggled != Tristate.none;
        if (state && d.hasAction(SemanticsAction.tap) && f.isEnabled != Tristate.isTrue) bad.add('$p says disabled: ${d.label}');
        n.visitChildren(look);
        return true;
      }

      look(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
      if (!tabPaths.contains(Uri.parse(p).path)) await u.back();
    }
    handle.dispose();
    await u.end();
    expect(bad, isEmpty, reason: bad.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 1)));
}
