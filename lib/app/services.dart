import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/ui.dart';
import '../domain/msg.dart';
import '../platform/device.dart';
import '../platform/health.dart';
import '../platform/notifications.dart';
import '../platform/wake_service.dart';
import 'providers.dart';
import 'router.dart';
import 'screen_service.dart';
import 'widget_service.dart';

final noteGatewayProvider = Provider<NoteGateway>((_) => IosNotes());
final wakeServiceProvider = Provider((ref) {
  final s = WakeService(ref.watch(appProvider));
  ref.onDispose(s.dispose);
  return s;
});
final wakeStateProvider = NotifierProvider<_Wake, WakeState>(_Wake.new);

class _Wake extends Notifier<WakeState> {
  @override
  WakeState build() {
    final s = ref.watch(wakeServiceProvider);
    void tell() => state = s.state.value;
    s.state.addListener(tell);
    ref.onDispose(() => s.state.removeListener(tell));
    return s.state.value;
  }
}

final servicesProvider = Provider(AppServices.new);

/// Everything that works beside the screens: reminders, alarms, Health. Started once, after the first frame.
class AppServices {
  AppServices(this.ref);
  final Ref ref;
  NoteScheduler? _notes;
  AppLifecycleListener? _life;
  WidgetService? _widgets;

  Future<void> start() async {
    final app = ref.read(appProvider), wake = ref.read(wakeServiceProvider), gateway = ref.read(noteGatewayProvider);
    wake.onCheck = () => _open('/wake');
    await gateway.init((payload, action) async {
      if (action != null) {
        final again = await applyNoteAction(app, payload, action);
        if (again != null) await gateway.add(again);
        return;
      }
      if (payload.isNotEmpty) _open((jsonDecode(payload) as Map)['path'] as String? ?? '/today');
    });
    _notes = NoteScheduler(app, gateway, wakeNotes: wake.usesNotes);
    await wake.start();
    await _notes!.refresh();
    final screen = ref.read(screenServiceProvider)..open = _open;
    await screen.start();
    final widgets = _widgets = WidgetService(app);
    _life = AppLifecycleListener(onResume: () => unawaited(HealthImport.run(app)), onInactive: () => unawaited(widgets.refresh()));
    final rules = app.live.listen((u) {
      for (final e in u.events.where((e) => e.kind == 'rule')) {
        final m = Msg.fromJson((e.data['message']! as Map).cast<String, Object?>());
        toast('${e.data['name']}: ${tr(m.text, m.args)}');
      }
    });
    await widgets.start();
    Future<void> opened() async {
      final path = widgetPath(await Device.takeOpen());
      if (path != null) _open(path);
    }

    Device.onOpen(() => unawaited(opened()));
    await opened();
    if (app.settings.current.flag('whatChanged')) _open('/changed');
    await HealthImport.run(app);
    ref.onDispose(() {
      _notes?.dispose();
      _life?.dispose();
      _widgets?.dispose();
      unawaited(rules.cancel());
    });
  }

  Future<void> refreshNotes() async => _notes?.refresh();

  void _open(String path) {
    final r = ref.read(routerProvider);
    if (r.state.uri.path == path) return;
    if (tabPaths.contains(Uri.parse(path).path)) {
      r.go(path);
    } else {
      unawaited(r.push(path));
    }
  }
}

/// Asks for notifications only when something needs them, and says why first.
Future<bool> ensureNotifications(BuildContext context, WidgetRef ref, {required String why}) async {
  final app = ref.read(appProvider), gateway = ref.read(noteGatewayProvider);
  if (app.settings.current.flag('notifyOn') && await gateway.allowed() != false) return true;
  if (!context.mounted) return false;
  final yes = await confirm(
    context,
    title: tr('Allow reminders?'),
    body:
        '$why ${tr('Apogee sends at most {n} a day, never while you sleep or during a session.', {'n': app.settings.current.integer('notifyMax')})}',
    action: tr('Continue'),
  );
  if (!yes) return false;
  if (await gateway.request()) {
    await app.run('settings.set', {'key': 'notifyOn', 'value': true});
    return true;
  }
  toast(tr('Notifications are off for Apogee in iOS Settings.'), action: tr('Open'), onAction: Device.openSettings);
  return false;
}
