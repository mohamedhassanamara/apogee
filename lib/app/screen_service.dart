import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n/tr.dart';
import '../data/commands/commands.dart';
import '../data/read/views.dart';
import '../domain/entities/entities.dart';
import '../domain/routines/player.dart';
import '../domain/screentime/screentime.dart';
import '../domain/screentime/shield_plan.dart';
import '../domain/time/day.dart';
import '../platform/screen_time.dart';
import 'providers.dart';

/// Overridden at start-up with what this phone and this version can do.
final screenProviderChoice = Provider<ScreenTimeProvider>((_) => const ManualScreenTime());

class ScreenStatus {
  const ScreenStatus(this.mode, {this.allowed = false, this.failed = const []});
  final ScreenMode mode;
  final bool allowed;
  final List<String> failed;
  bool get measuring => mode != ScreenMode.manual && allowed;

  /// Android only counts. Closing apps is left to the iPhone.
  bool get closes => measuring && mode != ScreenMode.android;
}

/// One real alternative of similar length.
class SwapIdea {
  const SwapIdea(this.text, this.path);
  final String text;
  final String? path;

  static Future<SwapIdea> of(AppCommands app) async {
    final book = (await app.store.list<Book>(where: "status = 'reading'", order: 'updated_at DESC')).firstOrNull;
    if (book != null) return SwapIdea(tr('Continue {title}', {'title': book.title}), '/focus?book=${book.id}');
    final task = (await app.store.list<Task>(
      where: "status = 'todo' AND estimate_min <= 15 AND (scheduled_day IS NULL OR scheduled_day <= ?)",
      args: [app.clock.today],
      order: 'priority DESC, estimate_min',
    )).firstOrNull;
    if (task != null)
      return SwapIdea(tr('{title}, about {n} minutes', {'title': task.title, 'n': task.estimateMin!}), '/focus?task=${task.id}');
    return SwapIdea(tr('A short walk'), null);
  }
}

final screenServiceProvider = Provider((ref) {
  final s = ScreenService(ref.watch(appProvider), ref.watch(screenProviderChoice));
  ref.onDispose(s.dispose);
  return s;
});
final screenStatusProvider = NotifierProvider<_Status, ScreenStatus>(_Status.new);

class _Status extends Notifier<ScreenStatus> {
  @override
  ScreenStatus build() {
    final s = ref.watch(screenServiceProvider);
    void tell() => state = s.state.value;
    s.state.addListener(tell);
    ref.onDispose(() => s.state.removeListener(tell));
    return s.state.value;
  }
}

/// Keeps what the phone watches and blocks equal to the plan in the database, and brings measurements in.
class ScreenService {
  ScreenService(this.app, this.provider) : state = ValueNotifier(ScreenStatus(provider.mode));
  final AppCommands app;
  final ScreenTimeProvider provider;
  final ValueNotifier<ScreenStatus> state;
  void Function(String path)? open;
  StreamSubscription<LiveUpdate>? _sub;
  AppLifecycleListener? _life;
  Future<void> _chain = Future.value();
  String? _last;

  static const _types = {'screenGroup', 'sleepPlan', 'focusSession'};
  static const _events = {'settings', 'newDay', 'restored'};

  Future<void> start() async {
    if (provider.mode == ScreenMode.manual) return;
    _sub = app.live.listen((u) {
      if (u.events.any((e) => e.kind == 'wiped')) {
        _last = null;
        unawaited(provider.forget().then((_) => sync()));
      } else if (u.changes.any((c) => _types.contains(c.type)) || u.events.any((e) => _events.contains(e.kind))) {
        sync();
      }
    });
    _life = AppLifecycleListener(onResume: () => unawaited(resumed()));
    await resumed();
  }

  Future<void> resumed() async {
    await collect();
    await sync();
    final group = await provider.pendingPass();
    if (group != null) open?.call('/pass?group=$group');
  }

  /// One at a time and in order.
  Future<void> sync() => _chain = _chain.then((_) => _sync(), onError: (_) => _sync());

  Future<void> _sync() async {
    final allowed = await provider.allowed();
    var failed = state.value.failed;
    if (provider case final AndroidScreenTime android when allowed) {
      // After a restored backup or an undone removal the apps of a group are no longer known.
      final chosen = await android.chosen();
      for (final g in await app.store.list<ScreenGroup>(where: 'has_selection = 1')) {
        if (!chosen.containsKey(g.id)) await app.run('screen.group', {'id': g.id, 'hasSelection': false});
      }
    } else if (allowed) {
      final plan = await _plan(), key = jsonEncode(plan);
      if (key != _last) {
        failed = await provider.apply(plan);
        // Whatever failed is tried again next time.
        _last = failed.isEmpty ? key : null;
      }
    }
    if (allowed != app.settings.current.flag('screenOn')) await app.run('settings.set', {'key': 'screenOn', 'value': allowed});
    state.value = ScreenStatus(provider.mode, allowed: allowed, failed: failed);
  }

  Future<Map<String, Object?>> _plan() async {
    final s = app.settings.current, views = Views(app);
    final focus = (await app.store.list<FocusSession>(where: "status IN ('running','paused')")).firstOrNull;
    int? until;
    if (focus != null && s.flag('blockFocus') && focus.status == RunStatus.running) {
      // Open-ended sessions get an end as well: four hours is the most that counts.
      until = focus.countUp ? focus.startedAt + focus.pausedMs + 4 * 3600000 : FocusTimer.endsAt(focus);
      if (until <= app.clock.now()) until = null;
    }
    return ShieldPlanner.plan(
      groups: await app.store.list<ScreenGroup>(order: 'sort_order, created_at'),
      periods: ShieldPlanner.periods(
        sleep: await views.sleepPlan(),
        age: s.age,
        today: app.clock.today,
        windDown: s.flag('blockWindDown'),
        morning: s.flag('blockMorning'),
        custom: [for (final b in s['blockCustom']! as List) ?BlockPeriod.parse(b)],
      ),
      dayStartMin: s.integer('dayStartMin'),
      notify: s.flag('notifyOn'),
      focusUntil: until,
      texts: {
        'half': tr('Half of today\'s time is used.'),
        'most': tr('≈ {left} minutes left for today.'),
        'max': tr('Today\'s time is used. Tomorrow it starts fresh.'),
        'shield.title.limit': tr('Enough for today'),
        'shield.title.windDown': tr('Time to wind down'),
        'shield.title.morning': tr('Good morning'),
        'shield.title.focus': tr('You are focusing'),
        'shield.title.custom': tr('A quiet moment'),
        'shield.limit': tr('You set this limit for {name}. It opens again tomorrow.'),
        'shield.windDown': tr('This rests until you wake up. So can you.'),
        'shield.morning': tr('The first half hour belongs to you.'),
        'shield.focus': tr('It opens again when the session ends.'),
        'shield.custom': tr('You chose to keep this time free.'),
        'shield.close': tr('Close'),
        'shield.need': tr('I need it'),
        'pass.title': tr('Take a breath first'),
        'pass.body': tr('Tap here for a ten second pause, then open it for a few minutes.'),
        'swap': tr('Instead: {idea}', {'idea': (await SwapIdea.of(app)).text}),
      },
    );
  }

  Future<void> collect() async {
    final clock = app.clock, now = clock.now(), today = clock.today;
    final raw = await provider.samples([
      for (var i = 6; i >= 0; i--)
        if (Day.add(today, -i) case final d) (clock.startOf(d), math.min(clock.startOf(Day.add(d, 1)) - 1, now)),
    ]);
    if (provider.mode == ScreenMode.android) {
      // Asked again and again, so only what grew is news.
      final known = {
        for (final r in await app.store.rows(
          'SELECT group_id, logical_day, MAX(minutes) m FROM screen_samples WHERE accepted = 1 AND deleted_at IS NULL AND logical_day >= ? GROUP BY group_id, logical_day',
          [Day.add(today, -6)],
        ))
          (r['group_id'], r['logical_day']): r['m']! as int,
      };
      raw.removeWhere((s) => s.minutes <= (known[(s.groupId, clock.dayOf(s.at))] ?? 0));
    }
    if (raw.isEmpty) return;
    await app.run('screen.samples', {
      'samples': [
        for (final s in ScreenTimeEngine.collapse(raw))
          {
            'groupId': s.groupId,
            'minutes': s.minutes,
            'at': s.at,
            'exact': provider.mode == ScreenMode.android,
            'source': (provider.mode == ScreenMode.fake ? DataSource.simulated : DataSource.ladder).name,
          },
      ],
    });
    await provider.ack();
  }

  /// Android only. What the old apps added up to until now is kept.
  Future<void> choose(String groupId, Set<String> apps) async {
    if (provider case final AndroidScreenTime android) {
      await collect();
      await android.choose(groupId, apps, now: app.clock.now());
      await app.run('screen.group', {'id': groupId, 'hasSelection': apps.isNotEmpty});
      await collect();
    }
  }

  Future<String?> request() async {
    final error = await provider.request();
    await sync();
    return error;
  }

  /// The one-tap way out: opens everything now and switches the blocks off. Measuring goes on.
  Future<void> removeAllBlocks() async {
    await provider.lift();
    for (final k in const ['blockWindDown', 'blockMorning', 'blockFocus']) {
      await app.run('settings.set', {'key': k, 'value': false});
    }
    await app.run('settings.set', {'key': 'blockCustom', 'value': <Object?>[]});
    for (final g in await app.store.list<ScreenGroup>(where: 'shield_on = 1')) {
      await app.run('screen.group', {'id': g.id, 'shieldOn': false});
    }
    await sync();
  }

  void dispose() {
    _sub?.cancel();
    _life?.dispose();
    state.dispose();
  }
}
