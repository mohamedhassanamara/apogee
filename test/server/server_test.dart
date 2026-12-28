import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/server/addresses.dart';
import 'package:apogee/server/api.dart';
import 'package:apogee/server/assets.dart';
import 'package:apogee/server/mission_server.dart';
import 'package:apogee/server/security.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

class _Assets implements AssetSource {
  final asked = <String>[];
  @override
  Future<Uint8List?> read(String path) async {
    asked.add(path);
    return const {'index.html', 'assets/app-1.js'}.contains(path) ? utf8.encode('content of $path') : null;
  }
}

typedef Reply = ({int status, Map<String, Object?> json, HttpHeaders headers, String text});

void main() {
  // flutter_test replaces the HTTP client; these tests need a real one.
  setUpAll(() => HttpOverrides.global = null);
  late Harness h;
  late MissionServer m;
  late _Assets assets;
  late HttpClient http;
  late String base;

  setUp(() async {
    h = await Harness.start();
    await h.app.settings.set('serverPort', 18200 + DateTime.now().microsecond % 400 * 20);
    assets = _Assets();
    m = MissionServer(app: h.app, assets: assets, findAddresses: () async => const [LocalAddress('192.168.1.23', 'en0', NetworkKind.wifi)]);
    await m.start();
    base = 'http://127.0.0.1:${m.state.port}';
    http = HttpClient();
  });
  tearDown(() async {
    http.close(force: true);
    await m.dispose();
    await h.close();
  });

  Future<Reply> call(
    String method,
    String path, {
    Object? body,
    String? cookie,
    String? origin = 'same',
    String? host,
    String type = 'application/json',
    Map<String, String>? headers,
  }) async {
    final r = await http.openUrl(method, Uri.parse('$base$path'))
      ..persistentConnection = false;
    if (origin != null && method != 'GET') r.headers.set('origin', origin == 'same' ? base : origin);
    if (cookie != null) r.headers.set('cookie', '${MissionServer.cookieName}=$cookie');
    if (host != null) r.headers.set('host', host);
    headers?.forEach(r.headers.set);
    if (method != 'GET') r.headers.set('content-type', type);
    if (body != null) r.add(body is List<int> ? body : utf8.encode(body is String ? body : jsonEncode(body)));
    final x = await r.close();
    final text = await utf8.decodeStream(x);
    Map<String, Object?> json = {};
    try {
      json = (jsonDecode(text) as Map).cast();
    } catch (_) {}
    return (status: x.statusCode, json: json, headers: x.headers, text: text);
  }

  Future<String> pair({PairAnswer answer = PairAnswer.once}) async {
    final p = await call('POST', '/api/v1/pair');
    await m.answerPairing(m.state.pairing!.secret, answer);
    final r = await call('GET', '/api/v1/pair/${p.json['id']}');
    return RegExp('${MissionServer.cookieName}=([^;]+)').firstMatch(r.headers.value('set-cookie') ?? '')?[1] ?? '';
  }

  Future<Reply> cmd(String cookie, String name, Map<String, Object?> args, [String? opId]) =>
      call('POST', '/api/v1/commands', cookie: cookie, body: {'name': name, 'args': args, 'opId': ?opId});
  Future<WebSocket> socket(String cookie, {String? origin}) => WebSocket.connect(
    'ws://127.0.0.1:${m.state.port}/api/v1/live',
    headers: {'cookie': '${MissionServer.cookieName}=$cookie', 'origin': origin ?? base},
  );

  test('every route except pairing refuses a browser that is not connected', () async {
    final id = await h.make('task.create', {'title': 'secret title'});
    var checked = 0;
    for (final r in apiRoutes(m)) {
      final path = r.path.replaceAll('<type>', 'task').replaceAll('<id>', id);
      for (final cookie in [null, 'wrong']) {
        h.forward(min: 2);
        final x = await call(
          r.method,
          path,
          body: r.method == 'GET' ? null : {'name': 'task.create'},
          cookie: cookie,
          origin: 'same',
          headers: {'origin': base},
        );
        expect(x.text, isNot(contains('secret title')), reason: r.path);
        if (!r.public) expect(x.status, 401, reason: '${r.method} ${r.path}');
      }
      checked++;
    }
    expect(checked, greaterThan(20));
    expect(apiRoutes(m).where((r) => r.public).map((r) => '${r.method} ${r.path}'), [
      'GET /api/v1/hello',
      'POST /api/v1/pair',
      'GET /api/v1/pair/<id>',
    ]);
    expect((await call('GET', '/api/v1/hello')).json, {'app': 'apogee', 'api': 1, 'paired': false});
  });

  group('pairing', () {
    test('both sides show the same code, the cookie is strict and given out once', () async {
      final p = await call(
        'POST',
        '/api/v1/pair',
        headers: {'user-agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) Chrome/120 Safari/537'},
      );
      expect(p.json['code'], matches(RegExp(r'^\d{6}$')));
      expect((m.state.pairing!.code, m.state.pairing!.name), (p.json['code'], 'Chrome, Mac'));
      expect((await call('GET', '/api/v1/pair/${p.json['id']}')).json['state'], 'pending');
      await m.answerPairing(m.state.pairing!.secret, PairAnswer.trust);
      final a = await call('GET', '/api/v1/pair/${p.json['id']}');
      final c = a.headers.value('set-cookie')!;
      expect(c, allOf(contains('HttpOnly'), contains('SameSite=Strict'), contains('Max-Age')));
      expect((await call('GET', '/api/v1/pair/${p.json['id']}')).headers.value('set-cookie'), isNull);
      final token = c.split('=')[1].split(';').first;
      final stored = (await h.app.store.list<PairedBrowser>()).single;
      expect((stored.tokenHash, stored.tokenHash.contains(token)), (hashToken(token), false));
      expect((await call('GET', '/api/v1/state', cookie: token)).status, 200);
    });
    test('denied and expired requests give nothing', () async {
      expect(await pair(answer: PairAnswer.deny), '');
      final p = await call('POST', '/api/v1/pair');
      final secret = m.state.pairing!.secret;
      h.forward(min: 2);
      expect((await call('GET', '/api/v1/pair/${p.json['id']}')).json['state'], 'expired');
      await m.answerPairing(secret, PairAnswer.trust);
      expect(await h.app.store.list<PairedBrowser>(), isEmpty);
    });
    test('five requests a minute', () async {
      for (var i = 0; i < 5; i++) {
        expect((await call('POST', '/api/v1/pair')).status, 201);
      }
      expect((await call('POST', '/api/v1/pair')).status, 429);
      h.forward(min: 2);
      expect((await call('POST', '/api/v1/pair')).status, 201);
    });
    test('trusted browsers survive a stop, "allow once" does not', () async {
      final once = await pair(), trusted = await pair(answer: PairAnswer.trust);
      await m.suspend();
      await m.resume();
      expect((await call('GET', '/api/v1/state', cookie: once)).status, 200);
      final port = m.state.port;
      await m.stop();
      await h.app.settings.set('serverPort', port);
      await m.start();
      expect((await call('GET', '/api/v1/state', cookie: once)).status, 401);
      expect((await call('GET', '/api/v1/state', cookie: trusted)).status, 200);
    });
    test('revoking closes the tab and the session', () async {
      final c = await pair(answer: PairAnswer.trust);
      final ws = await socket(c);
      final all = ws.map((e) => jsonDecode(e as String) as Map).toList();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await m.revoke(m.state.browsers.single.id);
      expect((await all).last, {'t': 'bye', 'reason': 'revoked'});
      expect((await call('GET', '/api/v1/state', cookie: c)).status, 401);
      expect(await h.app.store.list<PairedBrowser>(), isEmpty);
    });
  });

  group('request checks', () {
    test('Host must be an address of this phone', () async {
      for (final bad in ['evil.example', 'evil.example:${m.state.port}', '192.168.1.24:${m.state.port}', '192.168.1.23:1']) {
        expect((await call('GET', '/', host: bad)).status, 421, reason: bad);
      }
      expect((await call('GET', '/', host: '192.168.1.23:${m.state.port}')).status, 200);
    });
    test('Origin is checked on every write and on the socket', () async {
      final c = await pair();
      for (final r in apiRoutes(m).where((r) => r.method != 'GET')) {
        for (final o in ['http://evil.example', 'null', 'https://127.0.0.1:${m.state.port}']) {
          expect(
            (await call(
              r.method,
              r.path.replaceAll('<type>', 'task').replaceAll('<id>', 'x'),
              body: <String, Object?>{},
              cookie: c,
              origin: o,
            )).status,
            403,
            reason: '${r.path} $o',
          );
        }
        expect(
          (await call(
            r.method,
            r.path.replaceAll('<type>', 'task').replaceAll('<id>', 'x'),
            body: <String, Object?>{},
            cookie: c,
            origin: null,
          )).status,
          403,
        );
      }
      await expectLater(socket(c, origin: 'http://evil.example'), throwsA(isA<WebSocketException>()));
      await expectLater(socket('wrong'), throwsA(isA<WebSocketException>()));
    });
    test('headers: strict CSP, no CORS', () async {
      final x = await call('GET', '/');
      final csp = x.headers.value('content-security-policy')!;
      expect(csp, allOf(contains("default-src 'none'"), contains("script-src 'self'"), isNot(contains('unsafe'))));
      expect(x.headers.value('access-control-allow-origin'), isNull);
      expect(x.headers.value('x-content-type-options'), 'nosniff');
    });
    test('path traversal', () async {
      for (final p in [
        '/../pubspec.yaml',
        '/..%2f..%2fetc/passwd',
        '/%2e%2e/x',
        '/assets/..%5cx',
        '/.env',
        '/assets//x',
        '/assets/%00',
        '/index.html%00.js',
      ]) {
        final s = await Socket.connect('127.0.0.1', m.state.port!);
        s.write('GET $p HTTP/1.1\r\nHost: 127.0.0.1:${m.state.port}\r\nConnection: close\r\n\r\n');
        final text = await utf8.decodeStream(s);
        expect(text.split('\r\n').first, contains(RegExp('404|400')), reason: p);
      }
      expect(assets.asked.where((a) => a.contains('..') || a.startsWith('.')), isEmpty);
      expect((await call('GET', '/assets/app-1.js')).headers.value('cache-control'), contains('immutable'));
    });
    test('bodies: size, type and shape', () async {
      final c = await pair();
      expect((await call('POST', '/api/v1/commands', cookie: c, body: Uint8List(maxCalendar + 1))).status, 413);
      expect((await call('POST', '/api/v1/parse', cookie: c, body: Uint8List(maxBody + 1))).status, 413);
      expect((await call('POST', '/api/v1/commands', cookie: c, body: '{', type: 'application/json')).status, 400);
      expect((await call('POST', '/api/v1/commands', cookie: c, body: '{"name":"undo"}', type: 'text/plain')).status, 400);
      expect((await call('POST', '/api/v1/commands', cookie: c, body: '[1]')).status, 400);
    });
    test('calendar, rule and review helpers read without changing anything', () async {
      final c = await pair();
      const file =
          'BEGIN:VCALENDAR\nBEGIN:VEVENT\nUID:1\nSUMMARY:Dentist\nDTSTART:20260716T080000\nDTEND:20260716T090000\nEND:VEVENT\nEND:VCALENDAR';
      Future<Map<String, Object?>> json(String m, String p, [Object? b]) async {
        final r = await call(m, '/api/v1/$p', cookie: c, body: b == null ? null : jsonEncode(b));
        expect(r.status, 200, reason: '$p ${r.text}');
        return r.json;
      }

      final p = await json('POST', 'calendar/preview', {'text': file});
      expect((p['events']! as List).single, containsPair('known', false));
      expect(await h.app.store.list<TimeBlock>(), isEmpty);
      final d = await json('POST', 'rules/preview', {
        'trigger': 'launch',
        'action': 'startFocus',
        'actionArgs': {'plannedMin': 25},
      });
      expect(d['days'], isEmpty);
      expect((await call('POST', '/api/v1/rules/preview', cookie: c, body: '{"trigger":"midnight","action":"startFocus"}')).status, 400);
      expect((await json('GET', 'review'))['sums'], isA<Map<String, Object?>>());
      final ics = await call('GET', '/api/v1/export/calendar', cookie: c);
      expect(ics.text, startsWith('BEGIN:VCALENDAR'));
    });
    test('too many wrong tokens', () async {
      var last = 0;
      for (var i = 0; i < 32; i++) {
        last = (await call('GET', '/api/v1/state', cookie: 'guess$i')).status;
      }
      expect(last, 429);
    });
  });

  group('working together', () {
    test('a laptop edit reaches the phone and other tabs quickly, and the other way round', () async {
      final c = await pair();
      final ws = await socket(c);
      final messages = StreamIterator(ws.map((e) => (jsonDecode(e as String) as Map).cast<String, Object?>()));
      await messages.moveNext();
      expect(messages.current['t'], 'hello');
      final w = Stopwatch()..start();
      await h.make('task.create', {'title': 'from phone'});
      await messages.moveNext();
      expect(w.elapsedMilliseconds, lessThan(300));
      expect(
        ((messages.current['changes']! as List).firstWhere((x) => (x as Map)['type'] == 'task') as Map)['data'],
        containsPair('title', 'from phone'),
      );
      w.reset();
      final r = await cmd(c, 'task.create', {
        'data': {'title': 'from laptop'},
      });
      expect((r.status, w.elapsedMilliseconds < 300), (200, true));
      expect((await h.app.store.list<Task>()).map((t) => t.title), contains('from laptop'));
      expect(m.state.activity.first.browser, isNotNull);
      await ws.close();
    });
    test('repeated operations and conflicts', () async {
      final c = await pair();
      final a = await cmd(c, 'task.create', {
            'data': {'title': 'T'},
          }, 'op1'),
          b = await cmd(c, 'task.create', {
            'data': {'title': 'T'},
          }, 'op1');
      expect((b.json['replayed'], (b.json['value']! as Map)['id']), (true, (a.json['value']! as Map)['id']));
      final id = (a.json['value']! as Map)['id']! as String;
      await h.run('entity.update', {
        'type': 'task',
        'id': id,
        'patch': {'title': 'phone'},
      });
      final x = await call(
        'PATCH',
        '/api/v1/entities/task/$id',
        cookie: c,
        body: {
          'patch': {'title': 'laptop'},
          'base': {'title': 'T'},
          'revision': 1,
        },
      );
      expect(x.status, 409);
      expect((x.json['error']! as Map)['fields'], {
        'title': {'current': 'phone', 'wanted': 'laptop'},
      });
      expect(
        (await call(
          'PATCH',
          '/api/v1/entities/task/$id',
          cookie: c,
          body: {
            'patch': {'title': 'x'},
          },
        )).status,
        400,
      );
      await h.run('task.schedule', {'id': id, 'day': '2026-07-16', 'min': 600});
      final base = {'scheduledDay': null, 'scheduledMin': null};
      expect((await cmd(c, 'task.schedule', {'id': id, 'day': '2026-07-18', 'min': 700, 'base': base})).status, 409);
      expect((await cmd(c, 'task.schedule', {'id': id, 'day': '2026-07-16', 'min': 600, 'base': base})).status, 200);
      expect((await call('DELETE', '/api/v1/entities/task/$id', cookie: c)).status, 200);
      expect((await call('GET', '/api/v1/entities/task/$id', cookie: c)).status, 404);
    });
    test('phone-only actions stay on the phone', () async {
      final c = await pair();
      for (final n in ['data.wipe', 'data.import', 'day.roll', 'browser.trust', 'browser.revoke', 'screen.pass', 'nope']) {
        expect((await cmd(c, n, const {})).status, 403, reason: n);
      }
      expect((await cmd(c, 'settings.set', {'key': 'healthToLaptop', 'value': true})).status, 403);
      expect((await call('GET', '/api/v1/entities/pairedBrowser', cookie: c)).status, 404);
      expect((await call('GET', '/api/v1/entities/appliedOperation', cookie: c)).status, 404);
    });
    test('deleting everything waits for the phone', () async {
      final c = await pair();
      await h.make('task.create', {'title': 'x'});
      final r = await call('POST', '/api/v1/phone-requests', cookie: c, body: {'kind': 'wipe'});
      expect(r.status, 202);
      expect((await call('POST', '/api/v1/phone-requests', cookie: c, body: {'kind': 'wipe'})).status, 429);
      await m.answerPhoneRequest(r.json['id']! as String, accept: false);
      expect(await h.app.store.list<Task>(), hasLength(1));
      await call('POST', '/api/v1/phone-requests', cookie: c, body: {'kind': 'wipe'});
      await m.answerPhoneRequest(m.state.phoneRequest!.id, accept: true);
      expect(await h.app.store.list<Task>(), isEmpty);
      expect(m.state.status, MissionStatus.off, reason: 'nothing is served after a wipe');
      await m.start();
      base = 'http://127.0.0.1:${m.state.port}';
      expect((await call('GET', '/api/v1/state', cookie: c)).status, 401);
    });
    test('all reading routes answer', () async {
      final c = await pair();
      await h.make('goal.create', {'title': 'G', 'targetValue': 10.0});
      for (final p in [
        'bootstrap',
        'state',
        'days',
        'goals',
        'insights',
        'insights/link?a=focus&b=sleep',
        'ai/prompt',
        'entities/task',
        'export/backup',
        'export/tasks',
        'export/habits',
      ]) {
        final x = await call('GET', '/api/v1/$p', cookie: c);
        expect(x.status, 200, reason: '$p ${x.text}');
      }
      expect((await call('GET', '/api/v1/days?from=2026-01-01&to=2027-01-01', cookie: c)).status, 400);
      expect((await call('POST', '/api/v1/autoplan', cookie: c, body: {'from': '2026-07-15', 'to': '2026-07-17'})).json['placed'], isEmpty);
      expect((await call('POST', '/api/v1/parse', cookie: c, body: {'text': 'Call tomorrow'})).json['title'], 'Call');
    });
  });

  group('privacy', () {
    test('notes and health stay on the phone until their switch is on', () async {
      final c = await pair();
      final ws = await socket(c);
      final seen = <String>[];
      ws.listen((e) => seen.add(e as String));
      await h.run('checkin.evening', {'note': 'hidden words'});
      await h.run('review.save', {'weekStart': '2026-07-13', 'wins': 'hidden words'});
      final n = h.app.clock;
      await h.run('sleep.import', {
        'nights': [
          {'bedAt': n.at('2026-07-14', 1380), 'wakeAt': n.at('2026-07-15', 421), 'asleepMin': 477, 'externalId': 'hk-9'},
        ],
      });
      await h.run('workout.import', {
        'workouts': [
          {'externalId': 'hk-9w', 'startedAt': h.now - 3600000, 'endedAt': h.now - 60000, 'kind': 'run'},
        ],
      });
      await Future<void>.delayed(const Duration(milliseconds: 100));
      Future<String> everything() async => [
        for (final p in [
          'bootstrap',
          'state',
          'insights',
          'entities/checkIn',
          'entities/review',
          'entities/sleepLog',
          'entities/workout',
          'export/backup',
        ])
          (await call('GET', '/api/v1/$p', cookie: c)).text,
        ...seen,
      ].join();
      final before = await everything();
      expect(before, isNot(contains('hidden words')));
      expect(before, isNot(contains('hk-9')));
      expect(before, isNot(contains('"asleepMin":477')));
      expect((await cmd(c, 'review.save', {'weekStart': '2026-07-13', 'wins': ''})).status, 403);
      await h.run('settings.set', {'key': 'notesToLaptop', 'value': true});
      await h.run('settings.set', {'key': 'healthToLaptop', 'value': true});
      expect(await everything(), allOf(contains('hidden words'), contains('hk-9')));
      await ws.close();
    });
  });

  group('lifecycle', () {
    test('suspend frees the port and says so, resume uses the same one', () async {
      final c = await pair(), port = m.state.port!;
      final ws = await socket(c);
      final all = ws.map((e) => jsonDecode(e as String) as Map).toList();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await m.suspend();
      expect((await all).last, {'t': 'bye', 'reason': 'asleep'});
      final free = await ServerSocket.bind('0.0.0.0', port);
      await free.close();
      await m.resume();
      expect((m.state.port, m.state.status), (port, MissionStatus.on));
      expect((await call('GET', '/api/v1/state', cookie: c)).status, 200);
    });
    test('a taken port moves on', () async {
      await m.stop();
      final p = h.app.settings.current.integer('serverPort');
      final other = await ServerSocket.bind('0.0.0.0', p);
      await m.start();
      expect(m.state.port, p + 1);
      await other.close();
    });
    test('the laptop may end it and carry on alone', () async {
      final c = await pair();
      expect((await call('POST', '/api/v1/stop')).status, 401);
      expect((await call('POST', '/api/v1/stop', cookie: c, origin: 'http://evil.example')).status, 403);
      expect((await call('POST', '/api/v1/stop', cookie: c)).status, 200);
      await m.states.firstWhere((s) => s.status == MissionStatus.off).timeout(const Duration(seconds: 3));
      expect((m.state.stoppedByLaptop, m.state.stoppedForIdle), (true, false));
      await m.start();
      expect(m.state.stoppedByLaptop, isFalse);
    });
    test('stops after the idle time', () async {
      final states = <MissionStatus>[];
      m.states.listen((s) => states.add(s.status));
      h.forward(min: 31);
      await Future<void>.delayed(const Duration(milliseconds: 5300));
      expect((m.state.status, m.state.stoppedForIdle), (MissionStatus.off, true));
    });
  });

  test('addresses: Wi-Fi first, no mobile data, VPN or self-assigned', () {
    final r = rankAddresses([
      ('lo0', '127.0.0.1'),
      ('pdp_ip0', '10.20.1.4'),
      ('utun3', '10.8.0.2'),
      ('bridge100', '172.20.10.1'),
      ('en2', '169.254.3.3'),
      ('en0', '192.168.1.23'),
      ('en0', 'fe80::1'),
    ]);
    expect(r.map((a) => (a.ip, a.kind)), [('192.168.1.23', NetworkKind.wifi), ('172.20.10.1', NetworkKind.hotspot)]);
  });
}
