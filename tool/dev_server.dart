// The whole backend on the Mac: same database code, commands and server as on the phone.
//   dart run tool/dev_server.dart [--port 8090] [--approve] [--demo] [--db file] [--assets folder] [--control]
// --approve  accepts every browser (development and end-to-end tests)
// --control  reads commands from stdin, one JSON per line: {"run":"task.create","args":{…}} | {"do":"suspend|resume|answer|state"}
import 'dart:async';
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

Future<void> main(List<String> args) async {
  String? opt(String n) => args.contains('--$n') ? args[args.indexOf('--$n') + 1] : null;
  tzdata.initializeTimeZones();
  final zone = Platform.environment['TZ'] ?? (await Link('/etc/localtime').target()).split('zoneinfo/').last;
  final db = AppDatabase(opt('db') == null ? NativeDatabase.memory() : NativeDatabase(File(opt('db')!)));
  final settings = SettingsStore(db);
  await settings.load();
  var ahead = 0; // tests let hours pass
  final app = AppCommands(
    store: EntityStore(db),
    settings: settings,
    clock: LogicalClock(tz.getLocation(zone), now: () => DateTime.now().millisecondsSinceEpoch + ahead),
  );
  await app.run('day.roll');
  if (args.contains('--demo') && settings.current['onboarded'] != true) await seedDemo(app);
  if (opt('port') != null) await settings.set('serverPort', int.parse(opt('port')!));
  final server = MissionServer(
    app: app,
    assets: FolderAssets(opt('assets') ?? 'assets/dashboard'),
    autoApprove: args.contains('--approve'),
  );
  server.states.listen((s) {
    if (s.pairing != null && !args.contains('--approve')) {
      stdout.writeln(jsonEncode({'pairing': s.pairing!.code, 'browser': s.pairing!.name}));
    }
  });
  await server.start();
  stdout.writeln(jsonEncode({'ready': true, 'port': server.state.port, 'url': server.state.url}));
  if (!args.contains('--control')) return;
  stdin.transform(utf8.decoder).transform(const LineSplitter()).listen((line) async {
    try {
      final j = (jsonDecode(line) as Map).cast<String, Object?>();
      if (j['run'] != null) {
        final r = await app.run(j['run']! as String, (j['args'] as Map?)?.cast<String, Object?>() ?? const {});
        stdout.writeln(jsonEncode({'id': j['id'], 'value': r.value}));
        return;
      }
      switch (j['do']) {
        case 'suspend':
          await server.suspend();
        case 'resume':
          await server.resume();
        case 'start':
          await server.start();
        case 'forward':
          ahead += (j['min']! as int) * 60000;
          await app.run('day.roll');
        case 'answer':
          final p = server.state.pairing;
          if (p != null) await server.answerPairing(p.secret, PairAnswer.values.byName(j['with']! as String));
        case 'phone':
          final p = server.state.phoneRequest;
          if (p != null) await server.answerPhoneRequest(p.id, accept: j['with'] == 'yes');
      }
      stdout.writeln(jsonEncode({'id': j['id'], 'status': server.state.status.name}));
    } catch (e) {
      stdout.writeln(jsonEncode({'error': '$e'}));
    }
  });
}
