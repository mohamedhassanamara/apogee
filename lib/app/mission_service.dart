import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/ui.dart';
import '../domain/entities/entities.dart';
import '../features/game/celebration_plan.dart';
import '../features/game/celebrations.dart';
import '../platform/boot.dart';
import '../platform/device.dart';
import '../server/mission_server.dart';
import 'providers.dart';
import 'router.dart';

final missionServerProvider = Provider<MissionServer>((ref) {
  final s = MissionServer(app: ref.watch(appProvider), assets: BundleAssets());
  ref.onDispose(s.dispose);
  return s;
});

final missionProvider = NotifierProvider<MissionControl, MissionState>(MissionControl.new);
final trustedBrowsersProvider = FutureProvider((ref) => ref.listOf<PairedBrowser>('pairedBrowser', order: 'last_seen_at DESC'));

/// Runs the server only while Apogee is on screen: awake while it is on, closed cleanly when the app leaves,
/// and back on the same port when it returns.
class MissionControl extends Notifier<MissionState> {
  MissionServer get server => ref.read(missionServerProvider);

  @override
  MissionState build() {
    final s = ref.watch(missionServerProvider), practice = ref.read(practiceProvider);
    final sub = s.states.listen(_changed);
    final life = AppLifecycleListener(onHide: () => unawaited(s.suspend()), onShow: () => unawaited(s.resume()));
    ref.onDispose(() {
      sub.cancel();
      life.dispose();
      if (!practice) unawaited(Device.keepAwake(on: false, by: 'mission'));
    });
    return s.state;
  }

  void _changed(MissionState next) {
    final old = state;
    state = next;
    final on = next.status == MissionStatus.on;
    if (!ref.read(practiceProvider) && on != (old.status == MissionStatus.on)) unawaited(Device.keepAwake(on: on, by: 'mission'));
    final asks =
        (next.pairing?.state == 'pending' && next.pairing != old.pairing) || (next.phoneRequest != null && old.phoneRequest == null);
    if (asks) {
      Feedbacks.warn();
      final r = ref.read(routerProvider);
      if (r.state.uri.path != '/mission') unawaited(r.push('/mission'));
    }
    final seen = {for (final b in old.browsers.where((b) => _online.contains(b.id))) b.id};
    _online
      ..clear()
      ..addAll([for (final b in next.browsers.where((b) => b.online)) b.id]);
    if (_online.isNotEmpty && seen.isEmpty && !_docked) {
      _docked = true;
      ref.read(celebrationsProvider.notifier).add(Celebration(show: Show.dock, title: tr('Laptop docked')));
    }
    if (next.status == MissionStatus.off) _docked = false;
  }

  final _online = <String>{};

  /// One docking sequence per launch. A reload of the page is not an arrival.
  bool _docked = false;

  Future<void> launch() => server.start();
  Future<void> stop() => server.stop();
}
