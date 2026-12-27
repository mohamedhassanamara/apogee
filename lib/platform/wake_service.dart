import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../core/i18n/tr.dart';
import '../data/commands/commands.dart';
import '../data/read/views.dart';
import '../domain/entities/entities.dart';
import '../domain/sleep/alarms.dart';
import '../domain/sleep/sleep.dart';
import 'alarms.dart';

class WakeState {
  const WakeState(this.mode, this.access, {this.accepted = true});
  final AlarmMode mode;
  final AlarmAccess access;

  /// False when iOS refused an alarm we asked for.
  final bool accepted;
  bool get rings => mode == AlarmMode.system && access == AlarmAccess.granted && accepted;
}

/// Keeps the alarms iOS holds equal to the sleep plan.
class WakeService {
  WakeService(this.app, [this.bridge = const AlarmBridge()]);
  final AppCommands app;
  final AlarmBridge bridge;
  final state = ValueNotifier(const WakeState(AlarmMode.notification, AlarmAccess.unknown));

  /// Called when an alarm was stopped and its short check is still open.
  VoidCallback? onCheck;
  StreamSubscription<LiveUpdate>? _sub;
  AppLifecycleListener? _life;
  String? _last;

  Future<void> start() async {
    _sub = app.live.listen((u) {
      if (u.changes.any((c) => c.type == 'sleepPlan') ||
          u.events.any((e) => const {'settings', 'newDay', 'restored', 'wiped'}.contains(e.kind)))
        sync();
    });
    _life = AppLifecycleListener(onResume: resumed);
    await resumed();
  }

  Future<void> resumed() async {
    await sync();
    if (await checkDue()) onCheck?.call();
  }

  Future<void> sync() async {
    final plan = await Views(app).sleepPlan();
    final mode = await bridge.mode(), access = await bridge.access();
    var ok = state.value.accepted;
    if (mode == AlarmMode.system) {
      final specs = access == AlarmAccess.granted ? AlarmPlan.of(plan, app.clock, app.settings.current.age) : const <AlarmSpec>[];
      final check = plan.wakeCheck != WakeCheck.none;
      final key = jsonEncode([specs, check, app.clock.location.name]);
      if (key != _last) {
        ok = await bridge.set(
          specs,
          title: tr('Good morning'),
          stop: tr('Stop'),
          wakeCheck: check,
          checkTitle: tr('Still there? Finish the wake check'),
        );
        _last = ok ? key : null;
      }
    }
    state.value = WakeState(mode, access, accepted: ok);
  }

  Future<bool> usesNotes() async => await bridge.mode() == AlarmMode.notification || await bridge.access() != AlarmAccess.granted;

  Future<bool> checkDue() async {
    final plan = await Views(app).sleepPlan(), c = app.clock, now = c.now();
    if (!plan.alarmOn || plan.wakeCheck == WakeCheck.none) return false;
    if (await bridge.pendingCheck() != null) return true;
    if (!await usesNotes()) return false;
    final l = c.local(now), m = l.hour * 60 + l.minute;
    final wake = SleepEngine.nightFor(plan, c.today, app.settings.current.age).wakeMin;
    return m >= wake && m < wake + 30 && app.settings.current.text('wakeCheckedDay') != c.today;
  }

  Future<void> checked() async {
    await bridge.checkDone();
    await app.run('settings.set', {'key': 'wakeCheckedDay', 'value': app.clock.today});
  }

  Future<AlarmAccess> request() async {
    final a = await bridge.request();
    await sync();
    return a;
  }

  void dispose() {
    unawaited(_sub?.cancel());
    _life?.dispose();
    state.dispose();
  }
}
