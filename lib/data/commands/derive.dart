import '../../domain/content/world.dart';
import '../../domain/entities/entities.dart';
import '../../domain/game/achievements.dart';
import '../../domain/game/economy.dart';
import '../../domain/game/quests.dart';
import '../../domain/game/streak.dart';
import '../../domain/time/day.dart';
import '../metrics.dart';
import '../store.dart';
import 'body_commands.dart';
import 'clarity_commands.dart';
import 'reward_rules.dart';
import 'tx.dart';

/// Runs after every command, inside its transaction. Everything here is computed from recorded facts,
/// so undoing or correcting an action also corrects streak, quests, station and achievements.
Future<void> derive(Tx tx, Metrics metrics) async {
  final real = tx.changes.values.any((c) => !_quiet.contains(c.type));
  if (!real && tx.touchedDays.isEmpty) return;
  await openUsedTools(tx);
  await _streak(tx, metrics);
  await _quests(tx, metrics);
  await _modules(tx, metrics);
  await _achievements(tx, metrics);
  await _levels(tx);
}

const _quiet = {'savedView', 'pairedBrowser', 'appliedOperation'};

Future<bool> isQualified(Tx tx, Metrics m, String day) async {
  final v = await m.values([(Metric.priorities, day, day, null), (Metric.habits, day, day, null), (Metric.tasks, day, day, null)]);
  if (StreakEngine.qualifies(priorities: v[0].round(), habits: v[1].round())) return true;
  return (await daySummary(tx, day)).lowPower && (v[1] >= 1 || v[2] >= 1);
}

Future<void> _streak(Tx tx, Metrics m) async {
  final today = tx.today;
  var changed = false;
  for (final day in {today, ...tx.touchedDays}) {
    if (day.compareTo(today) > 0) continue;
    final s = await daySummary(tx, day);
    final q = await isQualified(tx, m, day);
    if (q != s.qualified) {
      await tx.put(s.copyWith(qualified: q));
      changed = true;
      await tx.setReward('day:$day:coin', LedgerKind.coin, q ? Economy.coinsPerDay : 0, day: day, reason: 'day');
      if (q && day == today) tx.emit('dayComplete', {'day': day, 'coins': Economy.coinsPerDay});
    }
  }
  if (changed) await reconcileStreak(tx);
}

Future<StreakState> streakState(EntityStore store, String today, String? firstDay) async {
  final days = await store.rows('SELECT logical_day d FROM day_summaries WHERE qualified = 1 AND deleted_at IS NULL');
  final set = {for (final r in days) r['d']! as String};
  if (set.isEmpty) return const StreakState();
  return StreakEngine.replay(qualified: set, firstDay: firstDay ?? today, today: today).state;
}

/// Replays the history and writes only the difference to the ledger.
Future<StreakState> reconcileStreak(Tx tx) async {
  final rows = await tx.store.rows('SELECT logical_day d FROM day_summaries WHERE qualified = 1 AND deleted_at IS NULL');
  final result = StreakEngine.replay(
    qualified: {for (final r in rows) r['d']! as String},
    firstDay: tx.prefs.text('firstDay') ?? tx.today,
    today: tx.today,
  );
  final wanted = {for (final e in result.events) e.sourceKey: e};
  final paid = await tx.store.rows(
    "SELECT base_key k, SUM(amount) s FROM ledger WHERE kind IN ('streak','shield') GROUP BY base_key HAVING SUM(amount) <> 0",
  );
  final known = {for (final p in paid) p['k']! as String: (p['s']! as num).toInt()};
  LedgerKind kindOf(StreakEventKind k) =>
      k == StreakEventKind.shieldEarned || k == StreakEventKind.shieldUsed ? LedgerKind.shield : LedgerKind.streak;
  for (final k in known.keys.where((k) => !wanted.containsKey(k))) {
    final kind = StreakEventKind.values.byName(k.split(':').first);
    await tx.setReward(k, kindOf(kind), 0);
  }
  for (final e in result.events) {
    if (known[e.sourceKey] == e.amount) continue;
    await tx.setReward(e.sourceKey, kindOf(e.kind), e.amount, day: e.day, reason: e.kind.name);
    if (Day.diff(e.day, tx.today) > 2) continue;
    switch (e.kind) {
      case StreakEventKind.increment when e.day == tx.today:
        tx.emit('streak', {'days': result.state.current});
      case StreakEventKind.shieldEarned:
        tx.emit('shieldEarned');
      case StreakEventKind.shieldUsed:
        tx.emit('shieldUsed', {'day': e.day, 'days': result.state.current});
      case StreakEventKind.restored:
        tx.emit('comeback', {'days': result.state.current});
      default:
        break;
    }
  }
  final s = await daySummary(tx, tx.today);
  if (s.streakAfter != result.state.current) await tx.put(s.copyWith(streakAfter: result.state.current));
  return result.state;
}

Future<void> _quests(Tx tx, Metrics metrics) async {
  final open = await tx.store.list<Quest>(where: "status <> 'expired' AND end_day >= ?", args: [tx.today]);
  if (open.isEmpty) return;
  final values = await metrics.values([
    for (final q in open) (Metrics.byName(q.args!['metric']! as String), q.periodDay, q.endDay, q.refId),
  ]);
  for (final (i, q) in open.indexed) {
    final p = values[i] > q.target ? q.target : values[i];
    final done = p >= q.target;
    if (p == q.progress && done == (q.status == QuestStatus.done)) continue;
    await tx.put(q.copyWith(progress: p, status: done ? QuestStatus.done : QuestStatus.active));
    await pay(tx, 'quest:${q.id}', done ? q.xp : 0, reason: 'quest', refId: q.id);
    if (done && q.status != QuestStatus.done) {
      tx.emit(q.kind == QuestKind.boss ? 'bossDefeated' : 'questDone', {'id': q.id, 'title': q.title, 'args': q.args});
    }
  }
}

Future<void> _modules(Tx tx, Metrics metrics) async {
  const day0 = '0000-01-01', end = '9999-12-31';
  final v = await metrics.values([
    for (final m in const [
      Metric.sleepOnPlan,
      Metric.workouts,
      Metric.readingMin,
      Metric.tasks,
      Metric.workShutdowns,
      Metric.focusMin,
      Metric.onBudgetDays,
      Metric.reclaimedMin,
      Metric.habits, //
    ])
      (m, day0, end, null),
  ]);
  final work = await tx.store.scalar(
    'SELECT COALESCE(SUM((ended_at - started_at) / 3600000.0), 0) FROM work_sessions WHERE ended_at IS NOT NULL AND deleted_at IS NULL',
  );
  final nights = await tx.store.scalar('SELECT COUNT(*) FROM sleep_logs WHERE deleted_at IS NULL');
  final points = <ModuleKey, double>{
    ModuleKey.sleepPod: v[0] * 2 + nights,
    ModuleKey.gymBay: v[1] * 3,
    ModuleKey.library: v[2] / 15,
    ModuleKey.workDeck: v[3] * 0.4 + v[4] + work,
    ModuleKey.focusDome: v[5] / 25,
    ModuleKey.commsTower: v[6] * 3 + v[7] / 60,
    ModuleKey.greenhouse: v[8] * 0.7,
  };
  final known = {for (final m in await tx.store.list<StationModule>()) m.key: m};
  for (final (i, e) in points.entries.indexed) {
    final m = known[e.key] ?? StationModule(id: 'module-${e.key.name}', key: e.key, slot: i);
    final p = (e.value * 100).round() / 100;
    if (known.containsKey(e.key) && p == m.points) continue;
    await tx.put(m.copyWith(points: p, lastActiveDay: p > m.points ? tx.today : m.lastActiveDay));
    final before = Economy.moduleLevel(m.points), after = Economy.moduleLevel(p);
    if (after > before) tx.emit('moduleUp', {'module': e.key.name, 'title': World.modules[e.key]!.text, 'level': after});
  }
}

Future<void> _achievements(Tx tx, Metrics metrics) async {
  final have = {for (final a in await tx.store.list<Achievement>()) a.key};
  final locked = achievements.where((a) => !have.contains(a.key)).toList();
  if (locked.isEmpty) return;
  final wanted = {for (final a in locked) a.metric}.toList();
  final values = await metrics.values([for (final m in wanted) (m, '0000-01-01', '9999-12-31', null)]);
  final byMetric = {for (final (i, m) in wanted.indexed) m: values[i]};
  for (final a in locked) {
    if (byMetric[a.metric]! < a.threshold) continue;
    await tx.put(Achievement(id: 'achievement-${a.key}', key: a.key, unlockedDay: tx.today));
    tx.emit('achievement', {'key': a.key, 'title': a.title.text, 'detail': a.detail.text});
  }
}

Future<void> _levels(Tx tx) async {
  var delta = 0;
  for (final c in tx.changes.values) {
    if (c.type == 'ledgerEntry' && c.before == null && c.after!['kind'] == 'xp') delta += c.after!['amount']! as int;
  }
  if (delta == 0) return;
  final now = await tx.balance(LedgerKind.xp), before = now - delta;
  for (var l = Economy.levelOf(before); l > Economy.levelOf(now); l--) {
    await tx.setReward('level:$l:coin', LedgerKind.coin, 0, reason: 'level');
  }
  if (delta < 0) return;
  for (var l = Economy.levelOf(before) + 1; l <= Economy.levelOf(now); l++) {
    await tx.setReward('level:$l:coin', LedgerKind.coin, Economy.coinsPerLevel, reason: 'level');
  }
  final a = Economy.rankOf(before, World.ranks.length), b = Economy.rankOf(now, World.ranks.length);
  if (b.index > a.index) {
    tx.emit(b.rank > a.rank ? 'rankUp' : 'divisionUp', {'title': World.ranks[b.rank].text, 'rank': b.rank, 'division': b.division});
  }
  final l = Economy.levelOf(now);
  if (l > Economy.levelOf(before)) tx.emit('levelUp', {'level': l, 'coins': Economy.coinsPerLevel});
}
