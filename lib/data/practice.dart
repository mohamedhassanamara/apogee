import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';

import '../domain/content/tutorial.dart';
import '../domain/time/day.dart';
import 'commands/commands.dart';
import 'db/database.dart';
import 'errors.dart';
import 'settings.dart';
import 'store.dart';

/// A second Apogee that lives in memory only. Tutorials run on it, so nothing they do can reach the real data.
class PracticeApp extends AppCommands {
  PracticeApp._({required super.store, required super.settings, required super.clock});
  final _ran = StreamController<String>.broadcast();
  final _names = <String, String>{};

  /// Handles names that are not commands of the data layer, like switching on the pretend Mission Control.
  void Function(String name)? outside;

  /// Every command the person finished, by name.
  Stream<String> get ran => _ran.stream;

  static Future<PracticeApp> open(Tutorial t, LogicalClock real, {Map<String, Object?> look = const {}}) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = AppDatabase(NativeDatabase.memory()), settings = SettingsStore(db);
    await settings.load();
    final started = DateTime.now().millisecondsSinceEpoch, at = real.at(real.today, t.clock);
    final app = PracticeApp._(
      store: EntityStore(db),
      settings: settings,
      clock: LogicalClock(real.location, dayStartMin: real.dayStartMin, now: () => at + DateTime.now().millisecondsSinceEpoch - started),
    );
    for (final e in {
      ...look,
      'dayStartMin': real.dayStartMin,
      'onboarded': true,
      'setupOff': true,
      'askFirstStep': false,
      'serverNoticeSeen': true,
      'clarity': 1,
      if (t.tool != null) 'tools': [t.tool!.name],
    }.entries) {
      await settings.set(e.key, e.value);
    }
    await app.run('day.roll');
    await app.all(t.seeds);
    return app;
  }

  @override
  Future<CommandResult> run(String name, [Map<String, Object?> args = const {}, String? opId, String origin = 'phone']) async {
    final r = await super.run(name, args, opId, origin);
    if (!_ran.isClosed) _ran.add(name);
    return r;
  }

  void tell(String name) => _ran.isClosed ? null : _ran.add(name);

  Object? resolve(Object? v) => switch (v) {
    final String s when s.startsWith(r'$today') => Day.add(clock.today, int.parse(s.length > 6 ? s.substring(6) : '0')),
    final String s when s.startsWith(r'$') => _names[s.substring(1)] ?? (throw StateError('Unknown name $s')),
    final String s when s.contains(r'=$') => s.replaceAllMapped(RegExp(r'\$(\w+)'), (m) => _names[m[1]]!),
    final String s when s.contains(r'/$') => s.replaceAllMapped(RegExp(r'\$(\w+)'), (m) => _names[m[1]]!),
    final List<Object?> l => [for (final x in l) resolve(x)],
    final Map<String, Object?> m => {for (final e in m.entries) e.key: resolve(e.value)},
    _ => v,
  };

  /// Runs practice data or the steps somebody skipped. What does not apply any more is left out.
  Future<void> all(Iterable<PracticeCommand> l, {bool strict = true}) async {
    for (final c in l) {
      if (c.run.startsWith('mission.')) {
        outside?.call(c.run);
        continue;
      }
      try {
        final r = await run(c.run, (resolve(c.args)! as Map).cast<String, Object?>());
        if (c.as != null) _names[c.as!] = (r.value! as Map)['id']! as String;
      } on AppError {
        if (strict) rethrow;
      }
    }
  }

  Future<void> close() async {
    await _ran.close();
    await dispose();
    await store.db.close();
  }
}
