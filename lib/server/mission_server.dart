import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../data/commands/commands.dart' hide Handler;
import '../data/commands/import_commands.dart';
import '../data/read/views.dart';
import '../domain/entities/entities.dart';
import 'addresses.dart';
import 'api.dart';
import 'assets.dart';
import 'security.dart';

enum MissionStatus { off, starting, on, asleep, failed }

enum PairAnswer { once, trust, deny }

/// A connected or remembered browser.
class BrowserSession {
  BrowserSession({required this.id, required this.name, required this.trusted, required this.hash, required this.lastSeenAt});
  final String id, name, hash;
  final bool trusted;
  int lastSeenAt;
  final sockets = <WebSocketChannel>{};
  bool get online => sockets.isNotEmpty;
}

class PairRequest {
  PairRequest(this.secret, this.code, this.name, this.ip, this.expiresAt);
  final String secret, code, name, ip;
  final int expiresAt;

  /// pending, approved, denied. The token exists only until the browser collects it once.
  String state = 'pending';
  String? token;
  bool trusted = false;
}

/// Something risky asked for on the laptop that only the phone may confirm.
class PhoneRequest {
  PhoneRequest(this.id, this.kind, this.browser, [this.backup]);
  final String id, kind, browser;
  final Map<String, Object?>? backup;
}

class Activity {
  const Activity(this.at, this.text, this.args, this.browser);
  final int at;
  final String text;
  final Map<String, Object>? args;
  final String? browser;
}

/// What the phone screen shows. A new object is sent on every change.
class MissionState {
  const MissionState({
    this.status = MissionStatus.off,
    this.port,
    this.addresses = const [],
    this.browsers = const [],
    this.pairing,
    this.phoneRequest,
    this.activity = const [],
    this.error,
    this.stoppedForIdle = false,
    this.stoppedByLaptop = false,
  });
  final MissionStatus status;
  final int? port;
  final List<LocalAddress> addresses;
  final List<BrowserSession> browsers;
  final PairRequest? pairing;
  final PhoneRequest? phoneRequest;
  final List<Activity> activity;
  final String? error;
  final bool stoppedForIdle;

  /// The Focus Wall carries on alone, so the phone may rest.
  final bool stoppedByLaptop;
  String? get url => addresses.isEmpty || port == null ? null : 'http://${addresses.first.ip}:$port';
}

/// The web server inside the phone. Off unless the user launches Mission Control.
class MissionServer {
  MissionServer({required this.app, required this.assets, this.findAddresses = localAddresses, this.autoApprove = false});
  final AppCommands app;
  final AssetSource assets;
  final Future<List<LocalAddress>> Function() findAddresses;

  /// Development and end-to-end tests only. Never set by the app.
  final bool autoApprove;

  late final views = Views(app);
  final _states = StreamController<MissionState>.broadcast();
  final _sessions = <String, BrowserSession>{};
  final _pairLimit = RateLimit(5, 60000), _badLimit = RateLimit(30, 60000), _requestLimit = RateLimit(400, 10000);
  final _activity = <Activity>[];
  HttpServer? _http;
  StreamSubscription<LiveUpdate>? _live;
  Timer? _tick;
  PairRequest? _pairing;
  PhoneRequest? _phoneRequest;
  List<LocalAddress> _addresses = [];
  MissionStatus _status = MissionStatus.off;
  int? _port;
  int _lastActivity = 0;
  String? _error;
  bool _idleStop = false, _laptopStop = false;

  int get _now => app.clock.now();
  Stream<MissionState> get states => _states.stream;
  MissionState get state => MissionState(
    status: _status,
    port: _port,
    addresses: _addresses,
    browsers: _sessions.values.toList()..sort((a, b) => b.lastSeenAt.compareTo(a.lastSeenAt)),
    pairing: _pairing?.state == 'pending' ? _pairing : null,
    phoneRequest: _phoneRequest,
    activity: List.unmodifiable(_activity),
    error: _error,
    stoppedForIdle: _idleStop,
    stoppedByLaptop: _laptopStop,
  );
  void _changed() => _states.isClosed ? null : _states.add(state);

  bool get showNotes => app.settings.current.flag('notesToLaptop');
  bool get showHealth => app.settings.current.flag('healthToLaptop');

  // ---- lifecycle ------------------------------------------------------------------------------

  Future<void> start() async {
    if (_status == MissionStatus.on || _status == MissionStatus.starting) return;
    _status = MissionStatus.starting;
    _error = null;
    _idleStop = _laptopStop = false;
    _changed();
    for (final b in await app.store.list<PairedBrowser>()) {
      _sessions.putIfAbsent(
        b.tokenHash,
        () => BrowserSession(id: b.id, name: b.name, trusted: true, hash: b.tokenHash, lastSeenAt: b.lastSeenAt),
      );
    }
    _lastActivity = _now;
    _live ??= app.live.listen(_broadcast);
    await _bind();
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 5), (_) => _check());
  }

  Future<void> _bind() async {
    final wanted = _port ?? app.settings.current.integer('serverPort');
    // A port that is still taken moves on to the next one, twenty times at most.
    for (var p = wanted; p < wanted + 20; p++) {
      try {
        _http = await HttpServer.bind(InternetAddress.anyIPv4, p);
        break;
      } on SocketException catch (e) {
        _error = e.osError?.message ?? e.message;
      }
    }
    final http = _http;
    if (http == null) {
      _status = MissionStatus.failed;
      return _changed();
    }
    _port = http.port;
    http
      ..autoCompress = true
      ..idleTimeout = const Duration(seconds: 60);
    http.defaultResponseHeaders.clear();
    io.serveRequests(http, handle);
    _addresses = await findAddresses();
    _error = null;
    _status = MissionStatus.on;
    _changed();
  }

  /// The app left the foreground. iOS will freeze the process, so the listener closes cleanly first.
  Future<void> suspend() async {
    if (_status != MissionStatus.on) return;
    _status = MissionStatus.asleep;
    await _close('asleep');
    _changed();
  }

  /// Back in the foreground: same port, so the open tab reconnects by itself.
  Future<void> resume() async {
    if (_status != MissionStatus.asleep) return;
    _lastActivity = _now;
    await _bind();
  }

  Future<void> stop({bool idle = false, bool laptop = false}) async {
    if (_status == MissionStatus.off) return;
    _status = MissionStatus.off;
    _idleStop = idle;
    _laptopStop = laptop;
    _tick?.cancel();
    await _live?.cancel();
    _live = null;
    await _close('stopped');
    // "Allow once" ends here.
    _sessions.removeWhere((_, s) => !s.trusted);
    _pairing = null;
    _phoneRequest = null;
    _activity.clear();
    _port = null;
    _changed();
  }

  Future<void> _close(String reason) async {
    final bye = jsonEncode({'t': 'bye', 'reason': reason});
    for (final s in _sessions.values) {
      for (final c in s.sockets.toList()) {
        c.sink.add(bye);
        unawaited(c.sink.close(4000, reason).catchError((_) {}));
      }
      s.sockets.clear();
    }
    final http = _http;
    _http = null;
    if (http == null) return;
    // Lets running requests finish, but never holds the port longer than a moment.
    final finished = http.close().then<bool>((_) => true, onError: (_) => true);
    final inTime = await finished.timeout(const Duration(milliseconds: 800), onTimeout: () => false);
    if (!inTime) await http.close(force: true);
  }

  Future<void> _check() async {
    final p = _pairing;
    if (p != null && _now > p.expiresAt) {
      _pairing = null;
      _changed();
    }
    if (_status != MissionStatus.on) return;
    if (_now - _lastActivity > app.settings.current.integer('serverIdleMin') * 60000) return stop(idle: true);
    final found = await findAddresses();
    if (found.join() != _addresses.join()) {
      _addresses = found;
      _changed();
    }
  }

  Future<void> dispose() async {
    await stop();
    await _states.close();
  }

  // ---- people decide on the phone --------------------------------------------------------------

  Future<void> answerPairing(String secret, PairAnswer answer) async {
    final p = _pairing;
    if (p == null || p.secret != secret || p.state != 'pending' || _now > p.expiresAt) return;
    if (answer == PairAnswer.deny) {
      p.state = 'denied';
      return _changed();
    }
    final token = randomToken(), hash = hashToken(token);
    p
      ..trusted = answer == PairAnswer.trust
      ..token = token
      ..state = 'approved';
    final id = p.trusted
        ? (await app.run('browser.trust', {'name': p.name, 'tokenHash': hash})).value! as String
        : 'once-${hash.substring(0, 12)}';
    _sessions[hash] = BrowserSession(id: id, name: p.name, trusted: p.trusted, hash: hash, lastSeenAt: _now);
    _lastActivity = _now;
    _changed();
  }

  Future<void> revoke(String sessionId) async {
    final s = _sessions.values.where((s) => s.id == sessionId).firstOrNull;
    // While Mission Control is off only the database knows the browser.
    if (s == null) {
      await app.run('browser.revoke', {'id': sessionId});
      return;
    }
    _sessions.remove(s.hash);
    for (final c in s.sockets.toList()) {
      c.sink.add(jsonEncode({'t': 'bye', 'reason': 'revoked'}));
      unawaited(c.sink.close(4001, 'revoked').catchError((_) {}));
    }
    if (s.trusted) await app.run('browser.revoke', {'id': s.id});
    _changed();
  }

  Future<void> answerPhoneRequest(String id, {required bool accept}) async {
    final r = _phoneRequest;
    if (r == null || r.id != id) return;
    _phoneRequest = null;
    _changed();
    var ok = accept;
    if (accept) {
      try {
        if (r.kind == 'wipe') {
          await wipeAll(app);
        } else {
          await app.run('data.import', {'backup': r.backup});
          await app.run('day.roll');
        }
      } catch (_) {
        ok = false;
      }
    }
    sendAll({'t': 'phoneRequest', 'id': id, 'state': !accept ? 'denied' : (ok ? 'done' : 'failed')});
    if (accept && ok && r.kind == 'wipe') {
      await forget();
    }
  }

  /// After "Delete everything": no browser is known any more, and nothing is served.
  Future<void> forget() async {
    for (final s in _sessions.values.toList()) {
      await revoke(s.id);
    }
    await stop();
  }

  // ---- used by the API ------------------------------------------------------------------------

  PairRequest? askPairing(String ip, String? userAgent) {
    if (!_pairLimit.allow('pair', _now)) return null;
    final open = _pairing;
    // One request at a time. The same computer may replace its own.
    if (open != null && open.state == 'pending' && _now <= open.expiresAt && open.ip != ip) return null;
    final p = _pairing = PairRequest(randomToken(), pairingCode(), browserName(userAgent), ip, _now + 60000);
    _changed();
    if (autoApprove) unawaited(answerPairing(p.secret, PairAnswer.trust));
    return p;
  }

  /// Returns the state, and the token exactly once.
  ({String state, String? token, bool trusted}) collectPairing(String secret) {
    final p = _pairing;
    if (p == null || p.secret != secret) return (state: 'expired', token: null, trusted: false);
    if (p.state == 'pending') return (state: _now > p.expiresAt ? 'expired' : 'pending', token: null, trusted: false);
    _pairing = null;
    final token = p.token;
    p.token = null;
    return (state: p.state, token: token, trusted: p.trusted);
  }

  PhoneRequest? askPhone(String kind, BrowserSession by, [Map<String, Object?>? backup]) {
    if (_phoneRequest != null) return null;
    _phoneRequest = PhoneRequest(app.newId(), kind, by.name, backup);
    _changed();
    return _phoneRequest;
  }

  BrowserSession? sessionOf(Request r) {
    final token = cookieOf(r.headers['cookie'], cookieName);
    if (token == null || token.length > 100) return null;
    final s = _sessions[hashToken(token)];
    if (s == null) return null;
    _lastActivity = _now;
    if (_now - s.lastSeenAt > 600000 && s.trusted) unawaited(app.run('browser.seen', {'id': s.id}).then((_) {}, onError: (_) {}));
    s.lastSeenAt = _now;
    return s;
  }

  static const cookieName = 'apogee_session';

  Future<Response> connect(Request r, BrowserSession s) async {
    if (s.sockets.length >= 8) return fail(429, 'busy', 'Too many open tabs.');
    return await webSocketHandler((WebSocketChannel c, String? _) {
      // The session may have been revoked while the upgrade was running.
      if (_sessions[s.hash] != s || _status != MissionStatus.on) {
        c.sink.close(4001, 'revoked');
        return;
      }
      s.sockets.add(c);
      _changed();
      c.sink.add(jsonEncode({'t': 'hello', 'today': app.clock.today, 'now': _now}));
      void gone() {
        if (s.sockets.remove(c)) _changed();
      }

      c.stream.listen(
        (m) {
          if (m is! String || m.length > 1000) return;
          if (m.contains('"active"')) _lastActivity = _now;
          if (m.contains('"ping"')) c.sink.add('{"t":"pong"}');
        },
        onDone: gone,
        onError: (_) => gone(),
        cancelOnError: true,
      );
    }, pingInterval: const Duration(seconds: 15))(r);
  }

  void sendAll(Map<String, Object?> message) {
    final m = jsonEncode(message);
    for (final s in _sessions.values) {
      for (final c in s.sockets) {
        c.sink.add(m);
      }
    }
  }

  void _broadcast(LiveUpdate u) {
    if (u.label.text.isNotEmpty) {
      _activity.insert(0, Activity(_now, u.label.text, u.label.args, u.origin == 'phone' ? null : u.origin));
      if (_activity.length > 30) _activity.removeLast();
      _changed();
    }
    sendAll({
      't': 'update',
      'opId': u.opId,
      'origin': u.origin,
      'label': u.label.toJson(),
      'changes': visibleChanges(u.changes),
      'events': [for (final e in u.events) e.toJson()],
      'today': app.clock.today,
    });
  }

  // ---- privacy --------------------------------------------------------------------------------

  /// The only way records reach a laptop. Null means: not for the laptop at all.
  Map<String, Object?>? visible(String type, Map<String, Object?> json) {
    final spec = entitySpecs[type]!;
    if (spec.internal) return null;
    // What was behind an urge is nobody else's business, not even that there was one.
    if (type == 'urge') return null;
    if (!showHealth && (type == 'sleepLog' || type == 'workout') && json['source'] == DataSource.health.name) return null;
    return showNotes ? json : publicJson(json, spec);
  }

  List<Map<String, Object?>> visibleChanges(List<Change> changes) => [
    for (final c in changes)
      if (c.type != 'ledgerEntry')
        if (c.after ?? c.before case final j?)
          if (visible(c.type, j) case final v?) {'type': c.type, 'id': c.id, 'data': c.after == null ? null : v},
  ];

  static final Set<String> privateFields = {
    for (final s in entitySpecs.values)
      for (final f in s.fields.entries)
        if (f.value.private) f.key,
  };

  // ---- every request --------------------------------------------------------------------------

  late final Handler _router = buildApi(this);

  bool hostAllowed(String? host) {
    if (host == null || _port == null) return false;
    return host == 'localhost:$_port' || host == '127.0.0.1:$_port' || _addresses.any((a) => host == '${a.ip}:$_port');
  }

  Future<Response> handle(Request r) async {
    final host = r.headers['host'];
    if (!hostAllowed(host)) {
      // The address may have changed a second ago.
      _addresses = await findAddresses();
      if (!hostAllowed(host)) return fail(421, 'wrong_host', 'Open the address shown on the phone.');
    }
    final ip = (r.context['shelf.io.connection_info'] as HttpConnectionInfo?)?.remoteAddress.address ?? '?';
    late Response out;
    if (!_requestLimit.allow(ip, _now)) {
      out = fail(429, 'too_many', 'Too many requests. Wait a few seconds.');
    } else {
      try {
        out = await _router(r.change(context: {'ip': ip}));
      } on HijackException {
        rethrow;
      } catch (e) {
        out = failFor(e);
      }
      if (out.statusCode == 401 && !_badLimit.allow(ip, _now)) out = fail(429, 'too_many', 'Too many attempts. Wait a minute.');
    }
    return out.change(headers: securityHeaders(host!));
  }
}
