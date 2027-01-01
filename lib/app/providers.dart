import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/commands/body_commands.dart' show sleepPlanId;
import '../data/commands/commands.dart';
import '../data/read/now.dart';
import '../data/read/views.dart';
import '../data/settings.dart';
import '../domain/entities/entities.dart';
import '../domain/screentime/screentime.dart';
import '../domain/time/day.dart';

/// Set once at start-up, or by a test.
final appProvider = Provider<AppCommands>((_) => throw StateError('appProvider is not set'));

/// True inside a tutorial, where the same pages run on sample data.
final practiceProvider = Provider((_) => false);

final viewsProvider = Provider((ref) => Views(ref.watch(appProvider)));

/// Counts committed changes of one entity type. Screens watch only what they show, so unrelated edits cost nothing.
final revProvider = NotifierProvider.family<_Rev, int, String>(_Rev.new);

class _Rev extends Notifier<int> {
  _Rev(this.type);
  final String type;
  @override
  int build() {
    final sub = ref.watch(appProvider).live.listen((u) {
      if (u.changes.any((c) => c.type == type) || u.events.any((e) => e.kind == 'restored' || e.kind == 'wiped' || e.kind == 'newDay')) {
        state++;
      }
    });
    ref.onDispose(sub.cancel);
    return 0;
  }
}

final settingsProvider = NotifierProvider<_SettingsNotifier, Settings>(_SettingsNotifier.new);

class _SettingsNotifier extends Notifier<Settings> {
  @override
  Settings build() {
    final app = ref.watch(appProvider);
    final sub = app.live.listen((_) => state = app.settings.current);
    ref.onDispose(sub.cancel);
    return app.settings.current;
  }

  @override
  bool updateShouldNotify(Settings previous, Settings next) => !identical(previous, next);
}

/// Current instant, refreshed every 15 seconds and when the app returns. Timers use their own ticker.
final nowProvider = NotifierProvider<_Now, int>(_Now.new);

class _Now extends Notifier<int> {
  @override
  int build() {
    final app = ref.watch(appProvider);
    void tick() => state = app.clock.now();
    final t = Timer.periodic(const Duration(seconds: 15), (_) => tick());
    final life = AppLifecycleListener(onResume: tick);
    ref.onDispose(() {
      t.cancel();
      life.dispose();
    });
    return app.clock.now();
  }
}

final todayProvider = Provider<String>((ref) => ref.watch(appProvider).clock.dayOf(ref.watch(nowProvider)));

/// Minutes inside the logical day (01:00 = 1500), once per minute.
final minuteProvider = Provider<int>((ref) => ref.watch(appProvider).clock.logicalMinuteOf(ref.watch(nowProvider)));

extension WatchTypes on Ref {
  void watchTypes(Iterable<String> types) {
    for (final t in types) {
      watch(revProvider(t));
    }
  }

  Future<List<T>> listOf<T extends Entity>(String type, {String where = '1', List<Object?> args = const [], String? order}) {
    watch(revProvider(type));
    return watch(appProvider).store.list<T>(where: where, args: args, order: order);
  }
}

const _planTypes = ['task', 'timeBlock', 'routine', 'routineStep', 'sleepPlan', 'project'];

final dayPlanProvider = FutureProvider.autoDispose.family<DayPlan, String>((ref, day) async {
  ref
    ..watchTypes(_planTypes)
    ..watch(settingsProvider)
    ..watch(todayProvider)
    ..watch(minuteProvider);
  return (await ref.watch(viewsProvider).days(day, day)).single;
});

final areasProvider = FutureProvider((ref) => ref.listOf<Area>('area', order: 'sort_order, created_at'));
final projectsProvider = FutureProvider((ref) => ref.listOf<Project>('project', order: 'sort_order, created_at'));
final areaMapProvider = Provider((ref) => {for (final a in ref.watch(areasProvider).value ?? const <Area>[]) a.id: a});
final projectMapProvider = Provider((ref) => {for (final p in ref.watch(projectsProvider).value ?? const <Project>[]) p.id: p});
final goalsProvider = FutureProvider((ref) {
  ref
    ..watchTypes(['goal', 'milestone', 'task', 'project'])
    ..watch(todayProvider);
  return ref.watch(viewsProvider).goals();
});

final taskProvider = FutureProvider.autoDispose.family<Task?, String>((ref, id) {
  ref.watch(revProvider('task'));
  return ref.watch(appProvider).store.get<Task>(id);
});
final subtasksProvider = FutureProvider.autoDispose.family<List<Subtask>, String>(
  (ref, id) => ref.listOf<Subtask>('subtask', where: 'task_id = ?', args: [id], order: 'sort_order, created_at'),
);

/// Ordered ids of today's priorities with their tasks.
final prioritiesProvider = FutureProvider((ref) {
  final today = ref.watch(todayProvider);
  return ref.listOf<Task>(
    'task',
    where: "focus_day = ? OR (focus_day < ? AND status = 'todo')",
    args: [today, today],
    order: "status = 'done', frog_day IS NOT NULL AND frog_day <= '$today' DESC, priority DESC, sort_order",
  );
});
final summaryProvider = FutureProvider((ref) async {
  final today = ref.watch(todayProvider);
  return (await ref.listOf<DaySummary>('daySummary', where: 'logical_day = ?', args: [today])).firstOrNull;
});
final checkInsProvider = FutureProvider((ref) async {
  final today = ref.watch(todayProvider);
  final l = await ref.listOf<CheckIn>('checkIn', where: 'logical_day = ?', args: [today]);
  return {for (final c in l) c.kind: c};
});

// ---- habits and routines ------------------------------------------------------------------------

final habitsProvider = FutureProvider((ref) => ref.listOf<Habit>('habit', where: 'archived_at IS NULL', order: 'sort_order'));
final habitLogsProvider = FutureProvider((ref) {
  ref.watch(revProvider('habitLog'));
  return ref.watch(viewsProvider).habitLogs(from: Day.add(ref.watch(todayProvider), -400));
});
final routinesProvider = FutureProvider((ref) => ref.listOf<Routine>('routine', order: 'sort_order, created_at'));
final stepsProvider = FutureProvider((ref) async {
  final out = <String, List<RoutineStep>>{};
  for (final s in await ref.listOf<RoutineStep>('routineStep', order: 'sort_order')) {
    (out[s.routineId] ??= []).add(s);
  }
  return out;
});
final activeRunProvider = FutureProvider(
  (ref) async =>
      (await ref.listOf<RoutineRun>('routineRun', where: "status IN ('running','paused')", order: 'started_at DESC')).firstOrNull,
);
final todayRunsProvider = FutureProvider(
  (ref) => ref.listOf<RoutineRun>('routineRun', where: "logical_day = ? AND status = 'done'", args: [ref.watch(todayProvider)]),
);
final activeFocusProvider = FutureProvider(
  (ref) async =>
      (await ref.listOf<FocusSession>('focusSession', where: "status IN ('running','paused')", order: 'started_at DESC')).firstOrNull,
);

// ---- body, books, work --------------------------------------------------------------------------

final sleepPlanProvider = FutureProvider((ref) async {
  final l = await ref.listOf<SleepPlan>('sleepPlan');
  return l.firstOrNull ?? const SleepPlan(id: sleepPlanId, freeDays: [6, 7]);
});
final sleepLogsProvider = FutureProvider(
  (ref) =>
      ref.listOf<SleepLog>('sleepLog', where: 'logical_day > ?', args: [Day.add(ref.watch(todayProvider), -30)], order: 'logical_day DESC'),
);
final sleepStatsProvider = FutureProvider((ref) {
  ref
    ..watchTypes(['sleepLog', 'sleepPlan'])
    ..watch(todayProvider);
  return ref.watch(viewsProvider).sleepStats();
});
final readingSessionsProvider = FutureProvider((ref) => ref.listOf<ReadingSession>('readingSession', order: 'started_at DESC'));
final bookNotesProvider = FutureProvider.autoDispose.family<List<BookNote>, String>(
  (ref, id) => ref.listOf<BookNote>('bookNote', where: 'book_id = ?', args: [id], order: 'created_at DESC'),
);
final workoutsProvider = FutureProvider(
  (ref) =>
      ref.listOf<Workout>('workout', where: 'logical_day > ?', args: [Day.add(ref.watch(todayProvider), -120)], order: 'started_at DESC'),
);
final workSessionsProvider = FutureProvider(
  (ref) => ref.listOf<WorkSession>(
    'workSession',
    where: 'logical_day > ?',
    args: [Day.add(ref.watch(todayProvider), -70)],
    order: 'started_at DESC',
  ),
);
final booksProvider = FutureProvider((ref) => ref.listOf<Book>('book', order: 'sort_order, created_at DESC'));

// ---- game ---------------------------------------------------------------------------------------

final stationProvider = FutureProvider((ref) {
  ref
    ..watchTypes(['ledgerEntry', 'stationModule', 'quest', 'daySummary'])
    ..watch(todayProvider);
  return ref.watch(viewsProvider).station();
});

/// Everything in the shop, own rewards first.
final shopProvider = FutureProvider((ref) => ref.listOf<ShopItem>('shopItem', order: 'custom DESC, price'));

/// Key of the theme in use, null for the one the app comes with.
final accentProvider = FutureProvider(
  (ref) async => (await ref.listOf<ShopItem>('shopItem', where: "kind = 'theme' AND equipped = 1")).firstOrNull?.key.split('.').last,
);
final achievementsProvider = FutureProvider((ref) {
  ref.watchTypes(['achievement', 'ledgerEntry']);
  return ref.watch(viewsProvider).achievementList();
});

// ---- screen time --------------------------------------------------------------------------------

class GroupUse {
  const GroupUse(this.group, this.used, this.source);
  final ScreenGroup group;

  /// Null until something is known about today.
  final int? used;
  final DataSource? source;
  bool get observing => group.baselineMin == null;
}

final screenProvider = FutureProvider((ref) async {
  ref.watchTypes(['screenGroup', 'screenSample']);
  final today = ref.watch(todayProvider), store = ref.watch(appProvider).store;
  final samples = await store.list<ScreenSample>(where: 'logical_day = ? AND accepted = 1', args: [today], order: 'minutes');
  return [
    for (final g in await store.list<ScreenGroup>(order: 'sort_order, created_at'))
      GroupUse(g, samples.where((s) => s.groupId == g.id).lastOrNull?.minutes, samples.where((s) => s.groupId == g.id).lastOrNull?.source),
  ];
});

/// Minutes of all groups per day, and what was won back against the first week.
final screenSeriesProvider = FutureProvider((ref) async {
  ref.watchTypes(['screenGroup', 'screenSample']);
  final today = ref.watch(todayProvider);
  final s = await ref.watch(viewsProvider).series(Day.add(today, -27), today);
  return (social: s['social'] ?? const <String, double>{}, reclaimed: s['reclaimed'] ?? const <String, double>{});
});
final passesTodayProvider = FutureProvider(
  (ref) => ref.listOf<ScreenPass>('screenPass', where: 'logical_day = ?', args: [ref.watch(todayProvider)]),
);
const maxScreenGroups = ScreenTimeEngine.maxGroups;

// ---- what now -----------------------------------------------------------------------------------

final nowItemProvider = Provider<NowItem?>((ref) {
  final today = ref.watch(todayProvider);
  final plan = ref.watch(dayPlanProvider(today)).value,
      pr = ref.watch(prioritiesProvider).value,
      checks = ref.watch(checkInsProvider).value;
  final runs = ref.watch(todayRunsProvider).value;
  if (plan == null || pr == null || checks == null || runs == null) return null;
  return resolveNow(
    plan: plan,
    minute: ref.watch(minuteProvider),
    priorities: pr,
    launched: checks.containsKey(CheckInKind.morning),
    landed: checks.containsKey(CheckInKind.evening),
    doneRoutines: {for (final r in runs) r.routineId},
    run: ref.watch(activeRunProvider).value,
    focus: ref.watch(activeFocusProvider).value,
  );
});
