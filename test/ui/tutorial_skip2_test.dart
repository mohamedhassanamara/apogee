import 'dart:io';

import 'package:apogee/core/ui.dart';
import 'package:apogee/domain/content/tutorials.gen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tutorial_kit.dart';

void main() {
  final phone = tutorials.where((t) => t.phone).toList();

  for (final (n, tut) in phone.indexed) {
    if (n % 3 != 1) continue;
    testWidgets('${tut.id}: skipping leads to the end, and the real data stays as it was', (t) async {
      final u = await open(t, tut.id);
      final before = await u.real(() => dump(u)), notes = spy.calls;
      native.clear();
      for (final (i, s) in tut.steps.indexed) {
        expect(coach(tut, i), findsOneWidget, reason: 'step ${i + 1}');
        // What the step talks about is on the screen, unless a menu has to be opened first.
        if (s.ring.isNotEmpty) {
          final shown = s.ring.where((r) => find.byWidgetPredicate((w) => w is Anchor && w.id == r).evaluate().isNotEmpty);
          expect(shown, isNotEmpty, reason: 'step ${i + 1}: none of ${s.ring} is there');
        }
        if (Platform.environment['SHOTS'] != null) await u.shot('${tut.id}-${i + 1}');
        await u.tap(find.text(s.until.isEmpty ? (i + 1 == tut.steps.length ? 'Finish' : 'Next') : 'Skip this step'));
        await u.settle(6);
      }
      expect(find.text('That is all there is to it'), findsOneWidget);
      expect(await u.real(() => dump(u)), before);
      expect(u.h.app.settings.current.strings('learned'), contains(tut.id));
      expect(spy.calls, notes, reason: 'No reminder may leave a practice');
      expect(native.where((m) => m.startsWith('alarm') || m.startsWith('screen')), isEmpty);
      await u.end();
    });
  }
}
