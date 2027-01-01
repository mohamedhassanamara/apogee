// Writes the sample data for the practices on the laptop: real answers of the real server about an invented plan.
import 'dart:convert';
import 'dart:io';

import 'package:apogee/data/commands/commands.dart';
import 'package:apogee/data/db/database.dart';
import 'package:apogee/data/dev/seeder.dart';
import 'package:apogee/data/settings.dart';
import 'package:apogee/data/store.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:apogee/server/assets.dart';
import 'package:apogee/server/mission_server.dart';
import 'package:drift/native.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

const day = '2026-07-14';
const kept = {
  'task',
  'subtask',
  'goal',
  'project',
  'milestone',
  'area',
  'routine',
  'routineStep',
  'timeBlock',
  'habit',
  'habitLog',
  'screenGroup',
  'sleepPlan',
  'focusSession',
};
const measures = ['tasksDone', 'focusMin', 'sleepMin', 'habits', 'screenMin'];

Future<void> main() async {
  tzdata.initializeTimeZones();
  final loc = tz.getLocation('Europe/Paris'), db = AppDatabase(NativeDatabase.memory()), settings = SettingsStore(db);
  await settings.load();
  var n = 0;
  final now = LogicalClock(loc).at(day, 600);
  final app = AppCommands(
    store: EntityStore(db),
    settings: settings,
    clock: LogicalClock(loc, now: () => now),
    newId: () => 'p${n++}',
  );
  await app.run('day.roll');
  await seedDemo(app, days: 60);
  await settings.set('serverPort', 28650);
  final m = MissionServer(app: app, assets: FolderAssets('assets/dashboard'), autoApprove: true);
  await m.start();
  final base = 'http://127.0.0.1:${m.state.port}', http = HttpClient();
  var cookie = '';
  Future<Map<String, Object?>> call(String method, String path, [Object? body]) async {
    final r = await http.openUrl(method, Uri.parse('$base/api/v1/$path'));
    if (cookie.isNotEmpty) r.headers.set('cookie', '${MissionServer.cookieName}=$cookie');
    if (method != 'GET') {
      r.headers
        ..set('origin', base)
        ..set('content-type', 'application/json');
      r.write(jsonEncode(body ?? {}));
    }
    final x = await r.close();
    cookie = RegExp('${MissionServer.cookieName}=([^;]+)').firstMatch(x.headers.value('set-cookie') ?? '')?[1] ?? cookie;
    final text = await utf8.decodeStream(x);
    if (x.statusCode >= 300) throw StateError('$path ${x.statusCode} $text');
    return (jsonDecode(text) as Map).cast();
  }

  final p = await call('POST', 'pair');
  await call('GET', 'pair/${p['id']}');
  final monday = Day.add(day, 1 - Day.weekday(day));
  final boot = await call('GET', 'bootstrap'), entities = (boot['entities']! as Map).cast<String, Object?>();
  entities.removeWhere((k, _) => !kept.contains(k));
  entities['focusSession'] = <Object>[];
  // The practice starts its own season.
  boot['season'] = null;
  bool open(Map<Object?, Object?> t) =>
      t['status'] == 'todo' || t['status'] == 'inbox' || (t['completedDay'] as String? ?? '').compareTo(Day.add(monday, -7)) >= 0;
  entities['task'] = [
    for (final t in (entities['task']! as List).cast<Map<Object?, Object?>>())
      if (open(t)) t,
  ];
  entities['habitLog'] = [
    for (final l in entities['habitLog']! as List)
      if (((l as Map)['logicalDay'] as String).compareTo(Day.add(monday, -7)) >= 0) l,
  ];
  final ids = {for (final t in entities['task']! as List) (t as Map)['id']};
  entities['subtask'] = [
    for (final s in entities['subtask']! as List)
      if (ids.contains((s as Map)['taskId'])) s,
  ];
  final from = Day.add(day, -89);
  final insights = await call('GET', 'insights?from=$from&to=$day');
  final names = (insights['measures']! as Map).keys.toList();
  final use = [...measures.where(names.contains), ...names.where((x) => !measures.contains(x))].take(5).toList();
  (insights['measures']! as Map).removeWhere((k, _) => !use.contains(k));
  (insights['series']! as Map).removeWhere((k, _) => !use.contains(k));
  final links = {
    for (final (i, a) in use.indexed)
      for (final b in use.skip(i + 1)) '$a|$b': await call('GET', 'insights/link?a=$a&b=$b&from=${Day.add(day, -89)}&to=$day'),
  };
  final out = {
    'bootstrap': boot,
    'days': (await call('GET', 'days?from=${Day.add(monday, -7)}&to=${Day.add(monday, 27)}'))['days'],
    'goals': await call('GET', 'goals'),
    'review': await call('GET', 'review?from=${Day.add(monday, -7)}&to=${Day.add(monday, -1)}'),
    'insights': insights,
    'links': links,
    'autoplan': await call('POST', 'autoplan', {'from': day, 'to': Day.add(monday, 6)}),
    'prompt': (await call('GET', 'ai/prompt'))['prompt'],
  };
  final f = File('web_dashboard/src/learn/practice.gen.json')..writeAsStringSync('${jsonEncode(out)}\n');
  stdout.writeln(
    '${f.path}: ${f.lengthSync() ~/ 1024} KB, tasks ${(entities['task']! as List).length}, measures $use, placed ${((out['autoplan']! as Map)['placed'] as List).length}',
  );
  exit(0);
}
