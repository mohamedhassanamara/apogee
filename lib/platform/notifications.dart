import 'dart:async';
import 'dart:convert';
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/i18n/tr.dart';
import '../data/commands/commands.dart';
import '../data/read/notes.dart';
import '../domain/entities/entities.dart';
import '../domain/msg.dart';
import '../domain/notify/planner.dart';
import '../domain/routines/player.dart';
import 'boot.dart';
import 'device.dart';

const _snoozeMs = 10 * 60000;

/// What the scheduler needs from the phone. Tests use a fake.
abstract interface class NoteGateway {
  /// Whether the phone currently lets the app send notifications. Null when unknown.
  Future<bool?> allowed();
  Future<void> init(void Function(String payload, String? action) onOpen);
  Future<bool> request();
  Future<void> replaceAll(List<ScheduledNote> notes);
  Future<void> add(ScheduledNote note);
}

class ScheduledNote {
  const ScheduledNote({
    required this.id,
    required this.at,
    required this.title,
    this.body,
    this.actions = const [],
    this.payload,
    this.timeSensitive = false,
    this.alarm = false,
  });
  final int id, at;
  final String title;
  final String? body, payload;
  final List<String> actions;
  final bool timeSensitive, alarm;
}

class PhoneNotes implements NoteGateway {
  final _plugin = FlutterLocalNotificationsPlugin();

  static String _label(String action) => switch (action) {
    'done' => tr('Done'),
    'minimum' => tr('Minimum version'),
    _ => tr('Snooze 10 minutes'),
  };

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  static DarwinNotificationCategory _category(String id, List<String> actions) =>
      DarwinNotificationCategory(id, actions: [for (final a in actions) DarwinNotificationAction.plain(a, _label(a))]);

  static const sets = {
    'done.snooze': ['done', 'snooze'],
    'done.minimum.snooze': ['done', 'minimum', 'snooze'],
    'snooze': ['snooze'],
  };

  @override
  Future<void> init(void Function(String payload, String? action) onOpen) async {
    try {
      await _plugin.initialize(
        settings: InitializationSettings(
          android: const AndroidInitializationSettings(_icon),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
            notificationCategories: [for (final e in sets.entries) _category(e.key, e.value)],
          ),
        ),
        onDidReceiveNotificationResponse: (r) => onOpen(r.payload ?? '', r.actionId),
        onDidReceiveBackgroundNotificationResponse: noteActionInBackground,
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      final r = launch?.notificationResponse;
      if ((launch?.didNotificationLaunchApp ?? false) && r != null) onOpen(r.payload ?? '', r.actionId);
    } on MissingPluginException {
      return;
    }
  }

  @override
  Future<bool?> allowed() async => Device.android
      ? await _android?.areNotificationsEnabled()
      : (await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.checkPermissions())?.isEnabled;

  @override
  Future<bool> request() async => Device.android
      ? await _android?.requestNotificationsPermission() ?? false
      : await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
              alert: true,
              sound: true,
              badge: false,
            ) ??
            false;

  /// Without the right to exact alarms, Android may bring a note a few minutes late.
  static Future<AndroidScheduleMode> _mode(FlutterLocalNotificationsPlugin p) async =>
      Device.android &&
          (await p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.canScheduleExactNotifications() ??
              false)
      ? AndroidScheduleMode.exactAllowWhileIdle
      : AndroidScheduleMode.inexactAllowWhileIdle;

  /// Three channels, so the system settings can treat a reminder, a timer and the wake-up differently.
  static AndroidNotificationDetails _androidDetails(ScheduledNote n) {
    final (id, name) = n.alarm
        ? ('wake', tr('Wake-up'))
        : n.timeSensitive
        ? ('timers', tr('Timers'))
        : ('reminders', tr('Reminders'));
    final loud = n.alarm || n.timeSensitive;
    return AndroidNotificationDetails(
      id,
      name,
      icon: _icon,
      importance: loud ? Importance.high : Importance.defaultImportance,
      priority: loud ? Priority.high : Priority.defaultPriority,
      category: n.alarm ? AndroidNotificationCategory.alarm : AndroidNotificationCategory.reminder,
      sound: n.alarm ? const UriAndroidNotificationSound('content://settings/system/alarm_alert') : null,
      audioAttributesUsage: n.alarm ? AudioAttributesUsage.alarm : AudioAttributesUsage.notification,
      actions: [for (final a in n.actions) AndroidNotificationAction(a, _label(a))],
    );
  }

  static const _icon = 'ic_notify';

  @override
  Future<void> replaceAll(List<ScheduledNote> notes) async {
    await _plugin.cancelAllPendingNotifications();
    final mode = await _mode(_plugin);
    for (final n in notes) {
      await _schedule(_plugin, n, mode);
    }
  }

  @override
  Future<void> add(ScheduledNote note) async => _schedule(_plugin, note, await _mode(_plugin));

  static Future<void> _schedule(FlutterLocalNotificationsPlugin p, ScheduledNote n, AndroidScheduleMode mode) => p.zonedSchedule(
    id: n.id,
    scheduledDate: tz.TZDateTime.fromMillisecondsSinceEpoch(tz.UTC, n.at),
    title: n.title,
    body: n.body,
    payload: n.payload,
    androidScheduleMode: mode,
    notificationDetails: NotificationDetails(
      android: _androidDetails(n),
      iOS: DarwinNotificationDetails(
        categoryIdentifier: sets.containsKey(n.actions.join('.')) ? n.actions.join('.') : null,
        sound: n.alarm ? 'alarm.caf' : null,
        interruptionLevel: n.timeSensitive ? InterruptionLevel.timeSensitive : InterruptionLevel.active,
      ),
    ),
  );
}

/// Actions arrive in their own isolate while the app is asleep. It opens the same database and runs the same command.
@pragma('vm:entry-point')
Future<void> noteActionInBackground(NotificationResponse r) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await loadTexts();
  final app = await openApp(roll: false);
  try {
    final snoozed = await applyNoteAction(app, r.payload ?? '', r.actionId);
    if (snoozed != null) await PhoneNotes().add(snoozed);
  } finally {
    await app.store.db.close();
  }
}

/// Payload: {"path": "/habit/x", "key": "habit:x", "at": 123, "title": …}
Future<ScheduledNote?> applyNoteAction(AppCommands app, String payload, String? action) async {
  if (payload.isEmpty || action == null) return null;
  final p = (jsonDecode(payload) as Map).cast<String, Object?>();
  final key = p['key'] as String? ?? '', id = key.contains(':') ? key.substring(key.indexOf(':') + 1) : '';
  // The same tap delivered twice is applied once.
  final op = 'note:$key:${p['at']}:$action'.replaceAll(RegExp(r'[^\w:.-]'), '');
  final opId = op.length > 80 ? op.substring(op.length - 80) : op;
  switch (action) {
    case 'snooze':
      return ScheduledNote(
        id: 900000 + key.hashCode.abs() % 90000,
        at: app.clock.now() + _snoozeMs,
        title: p['title'] as String? ?? '',
        payload: payload,
        actions: (p['actions'] as List?)?.cast<String>() ?? const ['snooze'],
      );
    case 'done' when key.startsWith('task:'):
      await app.run('task.complete', {'id': id}, opId);
    case 'done' when key.startsWith('habit:'):
      await app.run('habit.log', {'id': id}, opId);
    case 'minimum':
      await app.run('habit.log', {'id': id, 'minimum': true}, opId);
  }
  return null;
}

/// Keeps the pending notifications equal to the plan: after every change, every return, never more than iOS holds.
class NoteScheduler {
  NoteScheduler(this.app, this.gateway, {this.wakeNotes}) {
    _sub = app.live.listen((_) => _soon());
    _life = AppLifecycleListener(onResume: _soon, onPause: refresh);
  }
  final AppCommands app;
  final NoteGateway gateway;
  final Future<bool> Function()? wakeNotes;
  late final StreamSubscription<LiveUpdate> _sub;
  late final AppLifecycleListener _life;
  Timer? _timer;
  Future<void> _running = Future.value();

  void _soon() {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 2), refresh);
  }

  static String _t(Msg m) => tr(m.text, m.args);

  Future<void> refresh() {
    _timer?.cancel();
    return _running = _running.then((_) => _refresh()).catchError((Object _) {});
  }

  Future<void> _refresh() async {
    final book = NoteBook(app, wakeNotes: await wakeNotes?.call() ?? false);
    await book.settlePast();
    final plan = await book.plan();
    await app.settings.set('notesPlanned', [
      for (final n in plan)
        {
          'at': n.at,
          'keys': [for (final i in n.items) i.key],
        },
    ]);
    await gateway.replaceAll([for (final (i, n) in plan.indexed) _note(i + 1, n), ...await _timers()]);
  }

  static ScheduledNote _note(int id, PlannedNote n) {
    final c = n.lead;
    final title = n.merged ? tr('{n} things for now', {'n': n.items.length}) : _t(c.title);
    return ScheduledNote(
      id: id,
      at: n.at,
      title: title,
      body: n.merged ? n.items.map((i) => _t(i.title)).join(', ') : (c.body == null ? null : _t(c.body!)),
      actions: n.merged ? const ['snooze'] : c.actions,
      alarm: c.isAlarm,
      timeSensitive: c.isAlarm,
      payload: jsonEncode({
        'path': n.merged ? '/today' : c.payload,
        'key': c.key,
        'at': n.at,
        'title': title,
        'actions': n.merged ? const ['snooze'] : c.actions,
      }),
    );
  }

  /// End of a focus session or a routine step. Asked for by starting it, so outside the daily maximum.
  Future<List<ScheduledNote>> _timers() async {
    final now = app.clock.now(), out = <ScheduledNote>[];
    final f = (await app.store.list<FocusSession>(where: "status = 'running' AND count_up = 0")).firstOrNull;
    if (f != null && FocusTimer.endsAt(f) > now) {
      out.add(
        ScheduledNote(
          id: 800001,
          at: FocusTimer.endsAt(f),
          title: tr('Focus finished'),
          body: tr('A {n} minute break now helps the next session.', {'n': f.breakMin}),
          payload: jsonEncode({'path': '/focus'}),
          timeSensitive: true,
        ),
      );
    }
    final r = (await app.store.list<RoutineRun>(where: "status = 'running'")).firstOrNull;
    if (r != null) {
      final steps = RoutinePlayer.stepsFor(
        await app.store.list<RoutineStep>(where: 'routine_id = ?', args: [r.routineId], order: 'sort_order'),
        r.version,
      );
      if (r.stepIndex < steps.length && steps[r.stepIndex].hasTimer) {
        final at = now + RoutinePlayer.remainingSec(r, steps[r.stepIndex], now) * 1000;
        final next = steps.elementAtOrNull(r.stepIndex + 1);
        if (at > now) {
          out.add(
            ScheduledNote(
              id: 800002,
              at: at,
              title: tr('{title}: time is up', {'title': steps[r.stepIndex].title}),
              body: next == null ? null : tr('Next: {title}', {'title': next.title}),
              payload: jsonEncode({'path': '/player'}),
              timeSensitive: true,
            ),
          );
        }
      }
    }
    return out;
  }

  void dispose() {
    _timer?.cancel();
    _sub.cancel();
    _life.dispose();
  }
}
