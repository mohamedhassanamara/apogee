import 'package:apogee/app/app.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

const mainPaths = [
  '/today', '/plan', '/focus', '/station', '/me', '/launch', '/landing', '/sleep', '/books', '/sport', '/work', '/notifications', //
  '/screentime',
  '/shop',
  '/achievements',
  '/arrange',
  '/goal-edit',
  '/habit-new',
  '/habit-edit',
  '/routine-new',
  '/mission',
  '/mission-tour',
  '/review', '/insights', '/settings', '/data', '/automations', '/archive',
];
const tabPaths = {'/today', '/plan', '/focus', '/station', '/me'};

/// Opens every main screen and collects layout errors.
void layoutTest(String name, Size size, {double text = 1, bool rtl = false}) => testWidgets(name, (t) async {
  final u = await UiHarness.start(
    t,
    demo: true,
    size: size,
    text: text,
    overrides: <Override>[if (rtl) localeProvider.overrideWithValue('ar')],
  );
  final bad = <String>[];
  for (final p in mainPaths) {
    await u.go(p);
    final e = t.takeException();
    if (e != null) bad.add('$p ${'$e'.split('\n').first}');
    if (!tabPaths.contains(p)) await u.back();
  }
  await u.end();
  expect(bad, isEmpty, reason: bad.join('\n'));
}, timeout: const Timeout(Duration(minutes: 1)));
