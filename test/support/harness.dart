import 'package:apogee/data/commands/commands.dart';
import 'package:apogee/data/db/database.dart';
import 'package:apogee/data/settings.dart';
import 'package:apogee/data/store.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// The real data layer on an in-memory database with a clock the test moves.
class Harness {
  Harness._(this.app, this._now);
  final AppCommands app;
  final List<int> _now;
  var _id = 0;

  static Future<Harness> start({String day = '2026-07-15', int min = 600, String zone = 'Europe/Paris'}) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    tzdata.initializeTimeZones();
    final db = AppDatabase(NativeDatabase.memory());
    final settings = SettingsStore(db);
    await settings.load();
    final loc = tz.getLocation(zone);
    final now = [LogicalClock(loc).at(day, min)];
    late Harness h;
    final app = AppCommands(
      store: EntityStore(db),
      settings: settings,
      clock: LogicalClock(loc, now: () => now[0]),
      newId: () => 'id${h._id++}',
    );
    h = Harness._(app, now);
    await app.run('day.roll');
    return h;
  }

  int get now => _now[0];
  void forward({int days = 0, int min = 0}) {
    if (days > 0) _now[0] = app.clock.at(Day.add(app.clock.today, days), app.clock.minuteOf(now));
    _now[0] += min * 60000;
  }

  Future<CommandResult> run(String n, [Map<String, Object?> a = const {}, String? op, String origin = 'phone']) =>
      app.run(n, a, op, origin);
  Future<String> make(String n, Map<String, Object?> data) async => ((await run(n, {'data': data})).value! as Map)['id']! as String;
  Future<int> sum(LedgerKind k) async =>
      (await app.store.scalar('SELECT COALESCE(SUM(amount),0) FROM ledger WHERE kind = ?', [k.name])).toInt();
  Future<int> xpOf(String base) async =>
      (await app.store.scalar('SELECT COALESCE(SUM(amount),0) FROM ledger WHERE base_key = ?', [base])).toInt();
  Future<T> get<T extends Entity>(String id) async => (await app.store.get<T>(id))!;
  Future<void> close() async {
    await app.dispose();
    await app.store.db.close();
  }
}
