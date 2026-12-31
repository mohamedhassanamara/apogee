import 'package:apogee/app/app.dart';
import 'package:apogee/app/router.dart' show tabPaths;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

const mainPaths = [
  '/today', '/plan?view=inbox', '/plan?view=days', '/plan?view=goals', '/progress', '/focus', '/station', '/me', '/choose', '/close', //
  '/overwhelmed',
  '/tools',
  '/tool/habits',
  '/my-plan',
  '/how',
  '/learn',
  '/learn/method',
  '/changed',
  '/habits',
  '/routines',
  '/advanced',
  '/sleep',
  '/books',
  '/sport',
  '/work',
  '/notifications', //
  '/screentime',
  '/shop',
  '/achievements',
  '/arrange',
  '/goal-edit',
  '/habit-new',
  '/habit-edit',
  '/routine-new',
  '/mission',
  '/review', '/insights', '/settings', '/data', '/automations', '/archive',
];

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
    if (!tabPaths.contains(Uri.parse(p).path)) await u.back();
  }
  await u.end();
  expect(bad, isEmpty, reason: bad.join('\n'));
}, timeout: const Timeout(Duration(minutes: 1)));
