import 'package:apogee/app/services.dart';
import 'package:apogee/core/ui.dart';
import 'package:apogee/domain/content/tutorial.dart';
import 'package:apogee/domain/content/tutorials.gen.dart';
import 'package:apogee/platform/notifications.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

/// Counts everything that would reach iOS.
class Spy implements NoteGateway {
  var calls = 0;
  @override
  Future<bool?> allowed() async => true;
  @override
  Future<void> init(void Function(String payload, String? action) onOpen) async {}
  @override
  Future<bool> request() async {
    calls++;
    return true;
  }

  @override
  Future<void> replaceAll(List<ScheduledNote> notes) async => calls++;
  @override
  Future<void> add(ScheduledNote note) async => calls++;
}

Tutorial by(String id) => tutorials.singleWhere((t) => t.id == id);

/// The whole real database as text, without the two notes a tutorial is allowed to leave: which one was offered or finished.
Future<String> dump(UiHarness u) async {
  final db = u.h.app.store, out = StringBuffer();
  for (final t in await db.rows("SELECT name n FROM sqlite_master WHERE type='table' ORDER BY name")) {
    final n = t['n']! as String;
    // The list of finished commands holds one more: the note that a tutorial is done.
    if (n.startsWith('sqlite_') || n.contains('_fts') || n.startsWith('applied_op')) continue;
    for (final r in await db.rows('SELECT * FROM "$n"')) {
      final line = '$n $r';
      if (!RegExp('learned|offered|tipDay').hasMatch(line)) out.writeln(line);
    }
  }
  return out.toString();
}

final spy = Spy();
final native = <String>[];
Future<UiHarness> open(
  WidgetTester t,
  String id, {
  Size size = proPhone,
  double scale = 1,
  bool demo = true,
  Brightness brightness = Brightness.dark,
}) async {
  spy.calls = 0;
  native.clear();
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('apogee/device'), (c) async {
    native.add(c.method);
    return null;
  });
  addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('apogee/device'), null));
  final u = await UiHarness.start(
    t,
    demo: demo,
    demoDays: 5,
    size: size,
    text: scale,
    brightness: brightness,
    overrides: [noteGatewayProvider.overrideWithValue(spy)],
  );
  await u.go('/learn/$id?go=1');
  await u.settle(6);
  expect(find.text('Practice. Nothing here is real.'), findsOneWidget, reason: id);
  return u;
}

Finder coach(Tutorial t, int i) => find.text(t.steps[i].text.text);

Future<void> endOf(UiHarness u) async {
  await u.settle(8);
  expect(find.text('That is all there is to it'), findsOneWidget);
  await u.end();
}

/// The person's way: only taps on the real pages, no skipping.
Future<void> at(UiHarness u, Tutorial t, int i) async {
  await u.settle(7);
  expect(coach(t, i), findsOneWidget, reason: 'should be at step ${i + 1}');
}

Future<void> read(UiHarness u, String label) => u.tap(find.text(label));

Finder an(String id) => find.byWidgetPredicate((w) => w is Anchor && w.id == id);
