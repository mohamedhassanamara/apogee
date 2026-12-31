import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../app/widget_service.dart' show applyWidgetTaps;
import '../data/commands/commands.dart';
import '../data/db/database.dart';
import '../data/settings.dart';
import '../data/store.dart';
import '../domain/time/day.dart';
import '../server/assets.dart';

/// Dashboard files from the app bundle, so Mission Control needs no internet.
class BundleAssets implements AssetSource {
  @override
  Future<Uint8List?> read(String path) async {
    try {
      final d = await rootBundle.load('assets/dashboard/$path');
      return d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes);
    } on Object {
      return null; // Flutter throws when an asset does not exist.
    }
  }
}

Future<tz.Location> _zone() async {
  try {
    return tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier);
  } on Object {
    return tz.UTC;
  }
}

String _copyPath(Directory dir) => '${dir.path}/apogee-before-clarity.sqlite';

/// A complete copy of the database from before the redesign, made once and never replaced.
Future<void> _keepCopy(AppDatabase db, Settings s, Directory dir) async {
  if (!s.flag('onboarded') || s.integer('clarity') > 0 || File(_copyPath(dir)).existsSync()) return;
  await copyDatabase(db, _copyPath(dir));
}

/// Opens the database on a background isolate and prepares the day.
Future<AppCommands> openApp({bool roll = true}) async {
  tzdata.initializeTimeZones();
  final dir = await getApplicationSupportDirectory();
  await dir.create(recursive: true);
  final db = AppDatabase(NativeDatabase.createInBackground(File('${dir.path}/apogee.sqlite')));
  final settings = SettingsStore(db);
  await settings.load();
  await _keepCopy(db, settings.current, dir);
  final app = AppCommands(
    store: EntityStore(db),
    settings: settings,
    clock: LogicalClock(await _zone(), dayStartMin: settings.current.integer('dayStartMin')),
  );
  if (roll) {
    // Before the new day begins, so a habit kept on a widget last evening still counts for that day.
    await applyWidgetTaps(app);
    await app.run('day.roll');
  }
  return app;
}

/// Keeps the clock and the day right: travel, a new day start, midnight, and every return to the app.
class DayKeeper {
  DayKeeper(this.app) {
    _sub = app.live.listen((u) {
      _applyDayStart();
      // "Delete everything" means the old copy too, and an older backup has to learn the new structure.
      if (u.events.any((e) => e.kind == 'wiped')) unawaited(_dropCopy());
      if (u.events.any((e) => e.kind == 'restored')) unawaited(app.run('day.roll'));
    });
    _life = AppLifecycleListener(onResume: refresh);
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _rollIfNeeded());
    _day = app.clock.today;
    unawaited(app.store.rows('PRAGMA data_version').then((r) => _version = r.first['data_version'] as int?));
  }
  final AppCommands app;
  late final StreamSubscription<LiveUpdate> _sub;
  late final AppLifecycleListener _life;
  late final Timer _timer;
  late String _day;

  void _applyDayStart() {
    final m = app.settings.current.integer('dayStartMin');
    if (m != app.clock.dayStartMin) app.clock = LogicalClock(app.clock.location, dayStartMin: m, now: app.clock.now);
  }

  Future<void> refresh() async {
    app.clock = LogicalClock(await _zone(), dayStartMin: app.settings.current.integer('dayStartMin'), now: app.clock.now);
    final v = (await app.store.rows('PRAGMA data_version')).first['data_version'] as int?;
    if (_version != null && v != _version) await app.changedOutside();
    _version = v;
    await applyWidgetTaps(app);
    await _roll();
  }

  Future<void> _dropCopy() async {
    final f = File(_copyPath(await getApplicationSupportDirectory()));
    if (f.existsSync()) await f.delete();
  }

  int? _version;
  Future<void> _rollIfNeeded() async {
    if (app.clock.today != _day) await _roll();
  }

  Future<void> _roll() async {
    _day = app.clock.today;
    await app.run('day.roll');
  }

  void dispose() {
    unawaited(_sub.cancel());
    _life.dispose();
    _timer.cancel();
  }
}
