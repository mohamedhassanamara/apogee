import 'package:apogee/core/design/tokens.gen.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  double ratio(Color a, Color b) {
    final x = a.computeLuminance(), y = b.computeLuminance();
    return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
  }

  for (final (name, c) in [('dark', AppColors.dark), ('light', AppColors.light)]) {
    test('$name: text reaches AA on every surface it is used on', () {
      for (final (what, fg, on) in [
        ('text', c.text, [c.bg, c.surface, c.surfaceRaised, c.surfaceSunken]),
        ('muted', c.textMuted, [c.bg, c.surface, c.surfaceRaised, c.surfaceSunken]),
        ('faint', c.textFaint, [c.bg, c.surface, c.surfaceSunken]),
        ('primary', c.primaryText, [c.bg, c.surface, c.primarySoft]),
        ('on primary', c.onPrimary, [c.primary, c.primaryPressed]),
        ('calm', c.calmText, [c.surface, c.calmSoft]),
        ('success', c.successText, [c.surface, c.successSoft]),
        ('warning', c.warningText, [c.surface, c.warningSoft]),
        ('danger', c.dangerText, [c.surface, c.dangerSoft]),
      ]) {
        for (final b in on) {
          expect(ratio(fg, b), greaterThanOrEqualTo(4.5), reason: '$what on $b');
        }
      }
    });
  }
}
