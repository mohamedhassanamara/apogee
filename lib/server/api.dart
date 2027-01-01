import 'dart:async';
import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../data/commands/commands.dart' hide Handler;
import '../data/commands/calendar_commands.dart';
import '../data/commands/import_commands.dart';
import '../data/read/seasons.dart';
import '../data/read/views.dart';
import '../data/errors.dart';
import '../data/settings.dart';
import '../domain/automation/ai_plan.dart';

import '../domain/automation/rules.dart';
import '../domain/entities/entities.dart';
import '../domain/insights/insights.dart';
import '../domain/tasks/capture_parser.dart';
import '../domain/time/day.dart';
import 'assets.dart';
import 'mission_server.dart';

const apiVersion = 1;
const _json = {'content-type': 'application/json; charset=utf-8', 'cache-control': 'no-store'};
const maxBody = 2 * 1024 * 1024, maxBackup = 40 * 1024 * 1024, maxCalendar = 6 * 1024 * 1024;

Response ok(Object? data, {int status = 200, Map<String, String>? headers}) =>
    Response(status, body: jsonEncode(data), headers: {..._json, ...?headers});
Response fail(int status, String code, String message, [Map<String, Object?>? more]) => Response(
  status,
  body: jsonEncode({
    'error': {'code': code, 'message': message, ...?more},
  }),
  headers: _json,
);

Response failFor(Object e) => switch (e) {
  Conflict() => Response(409, body: jsonEncode({'error': e.toJson()}), headers: _json),
  InvalidInput() => Response(400, body: jsonEncode({'error': e.toJson()}), headers: _json),
  NotFound() => Response(404, body: jsonEncode({'error': e.toJson()}), headers: _json),
  NotAllowed() => Response(403, body: jsonEncode({'error': e.toJson()}), headers: _json),
  _TooLarge() => fail(413, 'too_large', 'This is too large.'),
  // Details stay on the phone. The laptop never sees internals.
  _ => fail(500, 'internal', 'Something went wrong on the phone.'),
};

class _TooLarge implements Exception {}

/// One entry of the public contract. docs/API.md and the authorization test are written from this list.
class ApiRoute {
  const ApiRoute(this.method, this.path, this.handler, {this.public = false, this.limit = maxBody});
  final String method, path;
  final Future<Response> Function(Request r, BrowserSession? s, List<String> p) handler;
  final bool public;
  final int limit;
}

Future<Map<String, Object?>> _body(Request r, int limit) async {
  if (!(r.headers['content-type'] ?? '').startsWith('application/json')) throw const InvalidInput('Send JSON', 'content-type');
  // An oversized body is read and thrown away (up to a point), otherwise the browser sees a broken connection instead of the reason.
  final bytes = <int>[];
  var seen = 0;
  await for (final c in r.read()) {
    seen += c.length;
    if (seen <= limit) bytes.addAll(c);
    if (seen > limit * 3) break;
  }
  if (seen > limit) throw _TooLarge();
  try {
    final j = jsonDecode(utf8.decode(bytes));
    if (j is Map) return j.cast<String, Object?>();
  } on FormatException catch (_) {}
  throw const InvalidInput('Send a JSON object');
}

/// Kinds a dashboard loads at the start, `:n` meaning n days ago. Long histories are limited; insights read them on the phone.
const _bootstrap = <String, String>{
  'area': '1',
  'goal': '1',
  'season': '1',
  'milestone': '1',
  'project': '1',
  'task': '1',
  'subtask': '1',
  'timeBlock': 'day >= :60',
  'habit': '1',
  'habitLog': 'logical_day >= :400',
  'routine': '1',
  'routineStep': '1',
  'routineRun': 'logical_day >= :60',
  'sleepPlan': '1',
  'sleepLog': 'logical_day >= :60',
  'focusSession': 'logical_day >= :60',
  'screenGroup': '1',
  'book': '1',
  'bookNote': '1',
  'workSession': 'logical_day >= :60',
  'checkIn': 'logical_day >= :60',
  'review': '1',
  'quest': 'end_day >= :14',
  'stationModule': '1',
  'shopItem': '1',
  'achievement': '1',
  'daySummary': 'logical_day >= :400',
  'savedView': '1',
  'rule': '1',
  'ruleRun': '1',
};

Handler buildApi(MissionServer m) {
  final router = Router(notFoundHandler: (_) => fail(404, 'not_found', 'There is nothing here.'));
  for (final route in apiRoutes(m)) {
    final names = RegExp('<([a-z]+)>').allMatches(route.path).map((x) => x[1]!).toList();
    Future<Response> run(Request r) async {
      final write = route.method != 'GET', socket = route.path.endsWith('/live');
      if (write || socket) {
        final origin = r.headers['origin'];
        if (origin == null || origin != 'http://${r.headers['host']}') {
          return fail(403, 'wrong_origin', 'Requests must come from the Mission Control page.');
        }
      }
      final s = route.public ? null : m.sessionOf(r);
      if (!route.public && s == null) return fail(401, 'not_paired', 'This browser is not connected.');
      return route.handler(r, s, [for (final n in names) r.params[n]!]);
    }

    router.add(route.method, route.path, (Request r) => run(r));
  }
  router.get('/<file|.*>', (Request r) => _asset(m, r));
  return router.call;
}

Future<Response> _asset(MissionServer m, Request r) async {
  // The raw path is checked, because a parsed one already has its dots resolved.
  final path = safePath(r.requestedUri.path.replaceFirst('/', ''));
  if (path == null || path.startsWith('api/')) return fail(404, 'not_found', 'There is nothing here.');
  final data = await m.assets.read(path);
  if (data == null) return fail(404, 'not_found', 'There is nothing here.');
  return Response.ok(
    data,
    headers: {
      'content-type': mimeTypes[path.split('.').last] ?? 'application/octet-stream',
      // Hashed file names never change their content.
      'cache-control': path.startsWith('assets/') ? 'public, max-age=31536000, immutable' : 'no-cache',
    },
  );
}

List<ApiRoute> apiRoutes(MissionServer m) {
  final app = m.app, views = m.views;
  const v = '/api/v$apiVersion';

  String dayOf(Request r, String key, String or) {
    final d = r.url.queryParameters[key];
    if (d == null) return or;
    if (!Day.isValid(d)) throw InvalidInput('$key must be a day like 2026-01-31', key);
    return d;
  }

  (String, String) span(Request r, {int max = 800, int back = 0, int ahead = 0}) {
    final today = app.clock.today;
    final from = dayOf(r, 'from', Day.add(today, -back)), to = dayOf(r, 'to', Day.add(today, ahead));
    final n = Day.diff(from, to);
    if (n < 0 || n > max) throw const InvalidInput('This range is not possible', 'to');
    return (from, to);
  }

  Object? clean(Object? value) => m.showNotes || value is! Map
      ? value
      : {
          for (final e in value.entries)
            if (!MissionServer.privateFields.contains(e.key)) e.key: e.value,
        };

  Future<Response> command(BrowserSession s, String name, Map<String, Object?> args, String? opId) async {
    if (!app.allowedOnLaptop(name)) {
      throw NotAllowed(app.names.contains(name) ? 'This can only be done on the phone.' : 'Unknown command $name');
    }
    if (!m.showNotes) {
      for (final part in [args, args['patch'], args['data'], args['base']]) {
        if (part is Map && part.keys.any(MissionServer.privateFields.contains)) {
          throw const NotAllowed(
            'Notes are hidden from the laptop. You can change this on the phone, in Mission Control under What a laptop may see.',
          );
        }
      }
    }
    final r = await app.run(name, args, opId, s.name);
    return ok({
      'opId': r.opId,
      'value': clean(r.value),
      'label': r.label.toJson(),
      'changes': m.visibleChanges(r.changes),
      'events': [for (final e in r.events) e.toJson()],
      'undoable': r.undoable,
      'replayed': r.replayed,
    });
  }

  Future<List<Map<String, Object?>>> listOf(String type, String where) async => [
    for (final e in await app.store.listByType(type, where: where)) ?m.visible(type, e.toJson()),
  ];

  String typeOf(String type) {
    final s = entitySpecs[type];
    if (s == null || s.internal) throw NotFound('type $type');
    return type;
  }

  Future<Map<String, Object?>> stateJson() async => {
    'today': app.clock.today,
    'now': app.clock.now(),
    'utcOffsetMin': app.clock.local(app.clock.now()).timeZoneOffset.inMinutes,
    'dayStartMin': app.clock.dayStartMin,
    'settings': {for (final k in Settings.laptop.followedBy(Settings.laptopReads)) k: app.settings.current[k]},
    'ageBand': app.settings.current.text('ageBand'),
    'notesVisible': m.showNotes,
    'healthVisible': m.showHealth,
    'station': (await views.station()).toJson(),
    'season': (await SeasonView.active(app.store, app.clock.today))?.toJson(),
    'identities': [for (final i in await IdentityVotes.all(app.store, app.clock.today)) i.toJson()],
    'reclaimedWeekMin': await views.reclaimedMinutes(Day.weekStart(app.clock.today), app.clock.today),
    'sleep': (await views.sleepStats(health: m.showHealth))?.toJson(),
  };

  Response download(String name, String type, Object body) => Response.ok(
    body,
    headers: {'content-type': type, 'content-disposition': 'attachment; filename="$name"', 'cache-control': 'no-store'},
  );

  return [
    // ---- before pairing: no data at all, not even counts -------------------------------------
    ApiRoute(
      'GET',
      '$v/hello',
      (r, _, _) async => ok({'app': 'apogee', 'api': apiVersion, 'paired': m.sessionOf(r) != null}),
      public: true,
    ),
    ApiRoute('POST', '$v/pair', (r, _, _) async {
      final p = m.askPairing(r.context['ip']! as String, r.headers['user-agent']);
      if (p == null) return fail(429, 'too_many', 'Another request is open or there were too many. Try again in a minute.');
      return ok({'id': p.secret, 'code': p.code, 'name': p.name, 'expiresInMs': p.expiresAt - app.clock.now()}, status: 201);
    }, public: true),
    ApiRoute('GET', '$v/pair/<id>', (r, _, p) async {
      final x = m.collectPairing(p[0]);
      return ok(
        {'state': x.state, 'trusted': x.trusted},
        headers: x.token == null
            ? null
            : {
                'set-cookie':
                    '${MissionServer.cookieName}=${x.token}; Path=/; HttpOnly; SameSite=Strict${x.trusted ? '; Max-Age=15552000' : ''}',
              },
      );
    }, public: true),

    // ---- session ------------------------------------------------------------------------------
    ApiRoute('GET', '$v/live', (r, s, _) => m.connect(r, s!)),
    ApiRoute('DELETE', '$v/session', (r, s, _) async {
      await m.revoke(s!.id);
      return ok({'ok': true}, headers: {'set-cookie': '${MissionServer.cookieName}=; Path=/; HttpOnly; SameSite=Strict; Max-Age=0'});
    }),

    ApiRoute('POST', '$v/stop', (r, _, _) async {
      // The answer has to leave before the server closes.
      Timer(const Duration(milliseconds: 150), () => unawaited(m.stop(laptop: true)));
      return ok({'ok': true});
    }),

    // ---- reading ------------------------------------------------------------------------------
    ApiRoute('GET', '$v/bootstrap', (r, s, _) async {
      final entities = <String, Object?>{
        for (final e in _bootstrap.entries)
          e.key: await listOf(
            e.key,
            e.value.replaceAllMapped(RegExp(r':(\d+)'), (x) => "'${Day.add(app.clock.today, -int.parse(x[1]!))}'"),
          ),
      };
      return ok({
        'browser': {'name': s!.name, 'trusted': s.trusted},
        ...await stateJson(),
        'entities': entities,
      });
    }),
    ApiRoute('GET', '$v/state', (r, _, _) async => ok(await stateJson())),
    ApiRoute('GET', '$v/entities/<type>', (r, _, p) async => ok({'items': await listOf(typeOf(p[0]), '1')})),
    ApiRoute('GET', '$v/entities/<type>/<id>', (r, _, p) async {
      final e = await app.store.getByType(typeOf(p[0]), p[1]);
      final j = e == null || e.deletedAt != null ? null : m.visible(p[0], e.toJson());
      return j == null ? fail(404, 'not_found', '${p[0]} ${p[1]}') : ok(j);
    }),
    ApiRoute('GET', '$v/days', (r, _, _) async {
      final (from, to) = span(r, max: 45, ahead: 6);
      return ok({
        'days': [for (final d in await views.days(from, to)) d.toJson()],
      });
    }),
    ApiRoute(
      'GET',
      '$v/goals',
      (r, _, _) async => ok({
        'goals': [
          for (final g in await views.goals()) {'id': g.goal.id, 'pace': g.pace.toJson()},
        ],
      }),
    ),
    ApiRoute('GET', '$v/insights', (r, _, _) async {
      final (from, to) = span(r, back: 89);
      return ok({
        'from': from,
        'to': to,
        'measures': {for (final e in Views.measures.entries) e.key: e.value.toJson()},
        'series': await views.series(from, to, health: m.showHealth),
        'timeByArea': await views.timeByArea(from, to, health: m.showHealth),
        'plannedVsActual': await views.plannedVsActual(from, to),
      });
    }),
    ApiRoute('GET', '$v/insights/link', (r, _, _) async {
      final (from, to) = span(r, back: 89);
      final a = r.url.queryParameters['a'] ?? '', b = r.url.queryParameters['b'] ?? '';
      final names = Views.measures;
      if (!names.containsKey(a) || !names.containsKey(b) || a == b) throw const InvalidInput('Choose two different measures', 'b');
      final series = await views.series(from, to, health: m.showHealth);
      final x = series[a]!, y = series[b]!;
      final days = x.keys.where(y.containsKey).length;
      final link = Link.between(x, y);
      return ok({
        'days': days,
        'minDays': Honesty.minDays,
        'enough': days >= Honesty.minDays,
        'r': link?.r,
        'strength': link?.strength.name,
        'text': link?.describe(names[a]!.text, names[b]!.text).toJson(),
        'points': [
          for (final d in x.keys)
            if (y.containsKey(d)) {'day': d, 'a': x[d], 'b': y[d]},
        ],
      });
    }),

    ApiRoute('GET', '$v/review', (r, _, _) async {
      final (from, to) = span(r, max: 45, back: 6);
      return ok({...(await views.period(from, to, health: m.showHealth)).toJson(), 'to': to});
    }),

    // ---- helpers without side effects ---------------------------------------------------------
    ApiRoute('POST', '$v/autoplan', (r, _, _) async {
      final a = Args(await _body(r, maxBody));
      final from = a.day('from'), to = a.day('to');
      if (Day.diff(from, to) > 31) throw const InvalidInput('Plan one month at most', 'to');
      return ok((await views.autoPlan(from: from, to: to, taskIds: a.raw['taskIds'] == null ? null : a.strings('taskIds'))).toJson());
    }),
    ApiRoute('POST', '$v/parse', (r, _, _) async {
      final a = Args(await _body(r, maxBody));
      final c = CaptureParser(today: app.clock.today).parse(a.str('text', max: 1000, allowEmpty: true));
      return ok({
        'title': c.title,
        'parts': [for (final p in c.parts) p.toJson()],
      });
    }),
    ApiRoute('GET', '$v/ai/prompt', (r, _, _) async => ok({'prompt': AiPlan.prompt(app.clock.today)})),
    ApiRoute(
      'POST',
      '$v/ai/preview',
      (r, _, _) async =>
          ok(AiPlan.parse(Args(await _body(r, maxBody)).str('text', max: 500000, allowEmpty: true), today: app.clock.today).toJson()),
    ),

    ApiRoute('POST', '$v/rules/preview', (r, _, _) async {
      final a = Args(await _body(r, maxBody));
      final rule = Rule(
        id: a.optStr('id', max: 80) ?? 'preview',
        name: '-',
        trigger: a.choice('trigger', RuleTrigger.values).name,
        triggerArgs: a.raw['triggerArgs'] == null ? null : a.map('triggerArgs'),
        action: a.choice('action', RuleAction.values).name,
        actionArgs: a.raw['actionArgs'] == null ? null : a.map('actionArgs'),
      );
      const back = 28;
      return ok({
        'back': back,
        'days': await views.ruleHistory(rule, days: back),
        'loops': Rules.loops(rule, await app.store.list<Rule>()),
        'maxPerDay': Rules.maxPerDay,
      });
    }),
    ApiRoute('POST', '$v/calendar/preview', (r, _, _) async {
      final read = readCalendar(Args(await _body(r, maxCalendar)).str('text', max: 5000000, allowEmpty: true), app.clock);
      final known = {for (final x in await app.store.list<TimeBlock>(where: "external_id LIKE 'ics:%'")) x.externalId};
      return ok({
        'events': [
          for (final e in read.events) {...e.toJson(), 'known': known.contains(e.key)},
        ],
        'notes': [for (final n in read.notes) n.toJson()],
      });
    }, limit: maxCalendar),

    // ---- writing: always a command, always idempotent through opId -----------------------------
    ApiRoute('POST', '$v/commands', (r, s, _) async {
      final a = Args(await _body(r, maxCalendar));
      return command(s!, a.str('name', max: 60), a.raw['args'] == null ? const {} : a.map('args'), a.optStr('opId', max: 80));
    }, limit: maxCalendar),
    ApiRoute('POST', '$v/entities/<type>', (r, s, p) async {
      final b = await _body(r, maxBody);
      return command(s!, 'entity.create', {'type': typeOf(p[0]), 'data': b['data'], 'id': ?b['id']}, b['opId'] as String?);
    }),
    ApiRoute('PATCH', '$v/entities/<type>/<id>', (r, s, p) async {
      final b = await _body(r, maxBody);
      if (b['revision'] == null) throw const InvalidInput('revision is required', 'revision');
      return command(s!, 'entity.update', {
        'type': typeOf(p[0]),
        'id': p[1],
        'patch': b['patch'],
        'revision': b['revision'],
        'base': ?b['base'],
      }, b['opId'] as String?);
    }),
    ApiRoute('DELETE', '$v/entities/<type>/<id>', (r, s, p) => command(s!, 'entity.delete', {'type': typeOf(p[0]), 'id': p[1]}, null)),

    // ---- files --------------------------------------------------------------------------------
    ApiRoute('GET', '$v/export/backup', (r, _, _) async {
      final b = await exportBackup(app, includePrivate: m.showNotes);
      if (!m.showHealth) {
        final e = (b['entities']! as Map).cast<String, Object?>();
        for (final t in const ['sleepLog', 'workout']) {
          e[t] = [
            for (final x in e[t]! as List)
              if ((x as Map)['source'] != DataSource.health.name) x,
          ];
        }
      }
      return download('apogee-backup-${app.clock.today}.json', 'application/json', jsonEncode(b));
    }),
    ApiRoute(
      'GET',
      '$v/export/tasks',
      (r, _, _) async => download('apogee-tasks-${app.clock.today}.csv', 'text/csv; charset=utf-8', '\uFEFF${await tasksCsv(app)}'),
    ),
    ApiRoute(
      'GET',
      '$v/export/habits',
      (r, _, _) async => download('apogee-habits-${app.clock.today}.csv', 'text/csv; charset=utf-8', '\uFEFF${await habitsCsv(app)}'),
    ),

    ApiRoute('GET', '$v/export/calendar', (r, _, _) async {
      final (from, to) = span(r, max: 400, ahead: 27);
      return download('apogee-calendar-$from.ics', 'text/calendar; charset=utf-8', await calendarFile(app, from, to));
    }),

    // ---- only the phone can say yes -------------------------------------------------------------
    ApiRoute('POST', '$v/phone-requests', (r, s, _) async {
      final a = Args(await _body(r, maxBackup));
      final kind = a.str('kind');
      if (kind != 'wipe' && kind != 'restore') throw const InvalidInput('kind must be wipe or restore', 'kind');
      if (kind == 'restore' && a.map('backup')['format'] != backupFormat) {
        throw const InvalidInput('This is not an Apogee backup', 'backup');
      }
      final q = m.askPhone(kind, s!, kind == 'restore' ? a.map('backup') : null);
      return q == null ? fail(429, 'busy', 'The phone is already asking something.') : ok({'id': q.id, 'state': 'waiting'}, status: 202);
    }, limit: maxBackup),
  ];
}
