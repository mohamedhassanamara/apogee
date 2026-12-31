@Tags(['slow'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:apogee/core/ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tutorial_kit.dart';
import '../ui_harness.dart';

/// Frames for the website, taken while the real tutorials are done by hand:
///   SHOTS=folder flutter test test/ui/screens/site_demo_test.dart
class _Film {
  _Film(this.u, this.name, this.b);
  final UiHarness u;
  final String name;
  final Brightness b;
  final frames = <Map<String, Object?>>[];

  /// One picture, and where the finger goes next.
  Future<void> frame([Finder? tap]) async {
    await u.shot('demo-${b.name}/$name-${frames.length + 1}');
    if (tap == null) return frames.add({});
    final size = u.tester.view.physicalSize / u.tester.view.devicePixelRatio, at = u.tester.getCenter(tap.first);
    frames.add({'x': (at.dx / size.width * 100).round(), 'y': (at.dy / size.height * 100).round()});
    await u.tap(tap.first);
    await u.settle(4);
  }

  void save() {
    final f = File('${Platform.environment['SHOTS'] ?? 'docs/screenshots'}/demo-${b.name}/$name.json');
    f.writeAsStringSync(jsonEncode(frames));
  }
}

void main() {
  for (final b in Brightness.values) {
    testWidgets('capture ${b.name}', (t) async {
      final u = await open(t, 'capture', brightness: b), f = _Film(u, 'capture', b);
      await f.frame(find.bySemanticsLabel('Capture something'));
      for (final s in ['Call Sam', 'Call Sam Friday', 'Call Sam Friday 3pm']) {
        await t.enterText(find.byType(TextField).first, s);
        await u.settle(3);
        await f.frame(s.endsWith('3pm') ? find.text('Save') : null);
      }
      await f.frame();
      f.save();
      await u.end();
    });
    testWidgets('do ${b.name}', (t) async {
      final u = await open(t, 'method', brightness: b), f = _Film(u, 'do', b);
      await u.tap(find.bySemanticsLabel('Capture something'));
      await t.enterText(find.byType(TextField).first, 'Water the plants');
      await u.settle(2);
      await u.tap(find.text('Save'));
      await u.settle(7);
      await f.frame(find.text('Choose'));
      await f.frame(find.text('Book the dentist'));
      await f.frame(find.text('This is my day'));
      await u.settle(6);
      await f.frame(find.text('Start'));
      await u.settle(6);
      await f.frame(find.text('The task is finished'));
      await u.settle(6);
      await f.frame();
      f.save();
      await u.end();
    });
    testWidgets('close ${b.name}', (t) async {
      final u = await open(t, 'close', brightness: b), f = _Film(u, 'close', b);
      await f.frame(an('today.close'));
      await u.settle(6);
      for (var i = 0; i < 3 && find.text('Tomorrow').evaluate().isEmpty; i++) {
        await f.frame(find.text('Next'));
        await u.settle(4);
      }
      await f.frame(find.text('Tomorrow'));
      await u.settle(6);
      await f.frame();
      f.save();
      await u.end();
    });
  }

  for (final b in Brightness.values) {
    testWidgets('stuck ${b.name}', (t) async {
      final u = await UiHarness.start(t, demo: true, brightness: b);
      await u.tap(find.text('I\'m stuck'));
      await u.settle(4);
      await u.shot('demo-${b.name}/stuck');
      await u.end();
    });
  }
}
