import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:apogee/app/app.dart';
import 'package:apogee/app/providers.dart';
import 'package:apogee/app/router.dart';
import 'package:apogee/core/ui.dart';
import 'package:apogee/data/dev/seeder.dart';
import 'package:apogee/features/learn/offer.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

const smallPhone = Size(375, 667), largePhone = Size(440, 956), proPhone = Size(402, 874);

Future<void>? _fonts;
Future<void> loadFonts() => _fonts ??= () async {
  Future<void> load(String family, List<String> files) async {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(File(f).readAsBytes().then((b) => ByteData.view(b.buffer)));
    }
    await l.load();
  }

  await load('Figtree', [
    for (final w in [400, 500, 600, 700]) 'assets/fonts/Figtree-$w.ttf',
  ]);
  await load('Bricolage', [
    for (final w in [600, 700, 800]) 'assets/fonts/Bricolage-$w.ttf',
  ]);
  final config = File('.dart_tool/package_config.json').readAsStringSync();
  final root = Uri.parse(RegExp(r'"name": "lucide_icons_flutter",\s*"rootUri": "([^"]+)"').firstMatch(config)!.group(1)!).toFilePath();
  for (final f in Directory('$root/assets').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.ttf'))) {
    final name = f.uri.pathSegments.last.replaceAll('.ttf', '');
    await load('packages/lucide_icons_flutter/$name', [f.path]);
  }
}();

/// The real app on the real data layer, with a clock the test moves.
class UiHarness {
  UiHarness(this.tester, this.h, this.overrides, {this.offers = false});
  final List<Override> overrides;

  /// Tutorial offers would stand in the way of tests about something else.
  final bool offers;
  final WidgetTester tester;
  final Harness h;
  final boundary = GlobalKey();

  static Future<UiHarness> start(
    WidgetTester tester, {
    Size size = proPhone,
    int min = 600,
    bool demo = false,
    int demoDays = 60,
    Brightness brightness = Brightness.dark,
    String? at,
    double text = 1,
    bool onboarded = true,
    List<Override> overrides = const [],
    bool offers = false,
  }) async {
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2
      ..padding = const FakeViewPadding(top: 94, bottom: 56)
      ..viewPadding = const FakeViewPadding(top: 94, bottom: 56);
    tester.platformDispatcher
      ..platformBrightnessTestValue = brightness
      ..textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    late UiHarness u;
    await tester.runAsync(() async {
      await loadFonts();
      final h = await Harness.start(min: min);
      if (demo) {
        await seedDemo(h.app, days: demoDays);
      } else if (onboarded) {
        await h.app.settings.set('onboarded', true);
      }
      u = UiHarness(tester, h, overrides, offers: offers);
    });
    await u._mount();
    if (at != null) await u.go(at);
    return u;
  }

  Future<void> _mount() async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: ProviderScope(
          overrides: [appProvider.overrideWithValue(h.app), offersOnProvider.overrideWithValue(offers), ...overrides],
          child: const ApogeeApp(),
        ),
      ),
    );
    await settle();
  }

  /// As if iOS had ended the app: every widget and provider is new, only the database stays.
  Future<void> restart() async {
    await tester.pumpWidget(const SizedBox());
    await _mount();
  }

  /// Lets the database answer and animations finish.
  Future<void> settle([int rounds = 5]) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 12)));
      await tester.pump(const Duration(milliseconds: 400));
      expect(strayText(), isEmpty, reason: 'Text outside a Material gets double yellow lines');
    }
  }

  /// Text that fell back to Flutter's warning style, on any page, sheet or layer above them.
  List<String> strayText() => [
    for (final e in find.byType(RichText, skipOffstage: false).evaluate())
      if ((e.widget as RichText).text case final span when span.style?.decorationStyle == TextDecorationStyle.double) span.toPlainText(),
  ];

  ProviderContainer get container => ProviderScope.containerOf(tester.element(find.byType(ApogeeApp)));

  Future<void> go(String path) async {
    final r = container.read(routerProvider);
    tabPaths.contains(Uri.parse(path).path) ? r.go(path) : r.push(path);
    await settle();
  }

  Future<void> run(String n, [Map<String, Object?> a = const {}]) async {
    await real(() => h.run(n, a));
    await settle(3);
  }

  /// Runs [f] in real time while the app keeps moving. Waiting for it inside runAsync would block forever when the app
  /// itself has a write in the queue that was started on the test clock.
  Future<T> real<T>(Future<T> Function() f) async {
    T? value;
    (Object, StackTrace)? error;
    var done = false;
    Future<void> go() async {
      try {
        value = await f();
      } catch (e, s) {
        error = (e, s);
      }
      done = true;
    }

    await tester.runAsync(() async => unawaited(go()));
    for (var i = 0; i < 100 && !done; i++) {
      await settle(1);
    }
    if (error case final e?) Error.throwWithStackTrace(e.$1, e.$2);
    if (!done) fail('Still not finished after 100 rounds');
    return value as T;
  }

  Future<void> back() async {
    container.read(routerProvider).pop();
    await settle(2);
  }

  /// Scrolls the visible page down until [f] is built.
  Future<void> seek(Finder f) async {
    for (var i = 0; i < 12 && f.evaluate().isEmpty; i++) {
      final list = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable();
      if (list.evaluate().isEmpty) return;
      await tester.drag(list.last, const Offset(0, -350));
      await settle(1);
    }
  }

  Future<void> tap(Finder f) async {
    await seek(f);
    if (f.evaluate().isEmpty) {
      fail('Nothing to tap: $f\nOn screen: ${find.byType(Text).evaluate().map((e) => (e.widget as Text).data).nonNulls.join(' | ')}');
    }
    await tester.ensureVisible(f.first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(f.first);
    await settle();
  }

  Future<void> shot(String name) async {
    await tester.runAsync(() async {
      final image = await (boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final f = File('${Platform.environment['SHOTS'] ?? 'docs/screenshots'}/$name.png');
      await f.create(recursive: true);
      await f.writeAsBytes(data!.buffer.asUint8List());
    });
  }

  Future<void> end() async {
    toastClear();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    await tester.runAsync(h.close);
  }
}

void toastClear() => messengerKey.currentState?.clearSnackBars();
