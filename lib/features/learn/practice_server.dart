import 'dart:async';

import '../../data/practice.dart';
import '../../server/addresses.dart';
import '../../server/mission_server.dart';

class _Laptop extends BrowserSession {
  _Laptop(int at) : super(id: 'practice', name: 'Safari, Mac', trusted: true, hash: 'practice', lastSeenAt: at);
  @override
  bool get online => true;
}

/// Mission Control without a network: no port is opened, and the laptop is only pretended.
class PracticeServer extends MissionServer {
  PracticeServer(PracticeApp app, {required super.assets}) : _app = app, super(app: app) {
    _app.outside = (name) => switch (name) {
      'mission.start' => unawaited(start()),
      'mission.ask' => _ask(),
      _ => _answer(),
    };
  }
  final PracticeApp _app;
  final _out = StreamController<MissionState>.broadcast();
  MissionState _state = const MissionState();

  @override
  MissionState get state => _state;
  @override
  Stream<MissionState> get states => _out.stream;
  void _set(MissionStatus s, {PairRequest? pairing, bool connected = false}) {
    _state = MissionState(
      status: s,
      port: 8090,
      addresses: const [LocalAddress('192.168.1.20', 'en0', NetworkKind.wifi)],
      pairing: pairing,
      browsers: [if (connected) _Laptop(app.clock.now())],
    );
    if (!_out.isClosed) _out.add(_state);
  }

  @override
  Future<void> start() async {
    if (_state.status == MissionStatus.on) return;
    _set(MissionStatus.on);
    _app.tell('mission.start');
  }

  void _ask() => _set(MissionStatus.on, pairing: PairRequest('practice', '482105', 'Safari, Mac', '192.168.1.31', app.clock.now() + 60000));
  void _answer() => _set(MissionStatus.on, connected: true);

  @override
  Future<void> answerPairing(String secret, PairAnswer answer) async {
    _answer();
    _app.tell('mission.answer');
  }

  @override
  Future<void> stop({bool idle = false, bool laptop = false}) async => _set(MissionStatus.off);
  @override
  Future<void> suspend() async {}
  @override
  Future<void> resume() async {}
  @override
  Future<void> dispose() async {
    await _out.close();
    await super.dispose();
  }
}
