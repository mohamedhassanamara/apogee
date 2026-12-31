import 'dart:convert';
import 'dart:math' as math;

import '../../domain/content/world.dart';
import '../../domain/entities/entities.dart';
import '../../domain/game/economy.dart';
import '../../domain/game/quests.dart';
import '../../domain/habits/habits.dart';
import '../../domain/routines/player.dart';
import '../../domain/sleep/sleep.dart';
import '../../domain/tasks/planner.dart' show PeakTime;
import '../../domain/time/day.dart';
import '../errors.dart';
import '../metrics.dart';
import 'body_commands.dart';
import 'commands.dart';
import 'derive.dart';
import 'habit_commands.dart';
import 'reward_rules.dart';
import 'screen_commands.dart';

bool routineOn(Routine r, String day) =>
    r.enabled && r.trigger != RoutineTrigger.manual && (r.days.isEmpty || r.days.contains(Day.weekday(day)));

/// Habits expected on [day], judged with the logs of that week.
Future<List<Habit>> habitsDue(Tx tx, String day) async {
  final out = <Habit>[];
  for (final h in await tx.store.list<Habit>(where: 'archived_at IS NULL')) {
    if (HabitEngine.isScheduled(
      h,
      day,
      weekDone: h.schedule == HabitSchedule.perWeek ? HabitEngine.weekDone(await logsOf(tx, h.id), day) : 0,
    )) {
      out.add(h);
    }
  }
  return out;
}

/// What was planned for a day and how much of it happened.
Future<({int kept, int commitments})> commitmentsOf(Tx tx, String day) async {
  final focus = await tx.store.list<Task>(where: 'focus_day = ? OR (completed_day = ? AND focus_day <= ?)', args: [day, day, day]);
  var all = focus.length,
      kept = focus.where((t) => t.status == TaskStatus.done && t.completedDay != null && t.completedDay!.compareTo(day) <= 0).length;
  for (final h in await habitsDue(tx, day)) {
    final log = (await tx.store.list<HabitLog>(where: 'habit_id = ? AND logical_day = ?', args: [h.id, day])).firstOrNull;
    if (log?.level == LogLevel.skipped) continue;
    if (h.schedule == HabitSchedule.perWeek && log == null && !HabitEngine.isMiss(h, await logsOf(tx, h.id), day)) continue;
    all++;
    if (log != null && HabitEngine.counts(log.level)) kept++;
  }
  for (final r in await tx.store.list<Routine>()) {
    if (!routineOn(r, day)) continue;
    all++;
    final runs = await tx.store.list<RoutineRun>(where: "routine_id = ? AND logical_day = ? AND status = 'done'", args: [r.id, day]);
    if (runs.any(RoutinePlayer.earned)) kept++;
  }
  return (kept: kept, commitments: all);
}

Future<int> altitudeNow(Tx tx) async => Economy.startAltitude + await tx.balance(LedgerKind.altitude);

Future<void> _closeDay(Tx tx, Metrics m, String day) async {
  final s = await daySummary(tx, day);
  if (s.closed) return;
  final c = await commitmentsOf(tx, day);
  final qualified = await isQualified(tx, m, day);
  final current = await altitudeNow(tx);
  final highest = math.max(Economy.startAltitude, (await m.lifetime(Metric.altitude)).round());
  final delta = Economy.altitudeDelta(
    current: current,
    highest: highest,
    qualified: qualified,
    kept: c.kept,
    commitments: c.commitments,
    lowPower: s.lowPower,
  );
  await tx.setReward('altitude:$day', LedgerKind.altitude, delta, day: day, reason: 'dayClosed');
  await tx.put(s.copyWith(closed: true, qualified: qualified, kept: c.kept, commitments: c.commitments));
  await scoreBudget(tx, day);

  final plan = await sleepPlan(tx);
  if (SleepEngine.isShifting(plan, day)) {
    final nights = <bool>[];
    for (final d in [Day.add(day, -1), day]) {
      final log = (await tx.store.list<SleepLog>(where: 'logical_day = ?', args: [d])).firstOrNull;
      if (log == null || d.compareTo(plan.shiftStartDay!) < 0) continue;
      nights.add(clockDelta(SleepEngine.wakeMinOn(plan, d), tx.clock.minuteOf(log.wakeAt)).abs() <= SleepEngine.tolerance);
    }
    if (SleepEngine.shouldHold(nights)) await tx.put(plan.copyWith(shiftHeldDays: plan.shiftHeldDays + SleepEngine.shiftEveryDays));
  } else if (plan.shiftToMin != null && plan.shiftStartDay!.compareTo(day) <= 0) {
    await tx.put(plan.copyWith(shiftFromMin: null, shiftToMin: null, shiftStartDay: null, shiftHeldDays: 0));
  }
}

/// Something that belongs to a finished day arrived late, such as a focus session from the laptop.
/// The altitude and the quests of that day are worked out again. The streak follows by itself.
Future<void> resettleDay(Tx tx, String day) async {
  final s = await daySummary(tx, day), today = tx.today;
  if (day.compareTo(today) >= 0 || !s.closed) return;
  final m = Metrics(tx.store), qualified = await isQualified(tx, m, day), c = await commitmentsOf(tx, day);
  // Plans that moved to another day since then still belonged to this one.
  final all = math.max(s.commitments, c.commitments), kept = math.min(all, math.max(s.kept, c.kept));
  if (all != s.commitments || kept != s.kept) await tx.put(s.copyWith(commitments: all, kept: kept));
  final rows = await tx.store.rows(
    "SELECT logical_day d, SUM(amount) a FROM ledger WHERE kind = 'altitude' AND logical_day < ? GROUP BY logical_day ORDER BY logical_day",
    [day],
  );
  var current = Economy.startAltitude, highest = Economy.startAltitude;
  for (final r in rows) {
    current += (r['a']! as num).toInt();
    highest = math.max(highest, current);
  }
  final delta = Economy.altitudeDelta(
    current: current,
    highest: highest,
    qualified: qualified,
    kept: kept,
    commitments: all,
    lowPower: s.lowPower,
  );
  await tx.setReward('altitude:$day', LedgerKind.altitude, delta, day: day, reason: 'dayClosed');

  // Quests that still run are counted after every command anyway.
  for (final q in await tx.store.list<Quest>(where: 'period_day <= ? AND end_day >= ? AND end_day < ?', args: [day, day, today])) {
    final v = (await m.values([(Metrics.byName(q.args!['metric']! as String), q.periodDay, q.endDay, q.refId)])).first;
    final p = math.min(v, q.target);
    if (p <= q.progress) continue;
    await tx.put(q.copyWith(progress: p, status: p >= q.target ? QuestStatus.done : q.status));
    if (p >= q.target) await pay(tx, 'quest:${q.id}', q.xp, day: q.endDay, reason: 'quest', refId: q.id);
  }
}

Future<QuestContext> questContext(Tx tx, Metrics m) async {
  final today = tx.today, from = Day.add(today, -14), to = Day.add(today, -1);
  final v = await m.values([(Metric.focusMin, from, to, null), (Metric.pages, from, to, null)]);
  final groups = await tx.store.list<ScreenGroup>();
  final measured = groups.where((g) => g.baselineMin != null).toList();
  final due = await habitsDue(tx, today);
  final energy = await tx.store.scalar(
    "SELECT COALESCE(AVG(energy), 3) FROM (SELECT energy FROM check_ins WHERE kind = 'morning' AND energy IS NOT NULL AND deleted_at IS NULL ORDER BY logical_day DESC LIMIT 3)",
  );
  return QuestContext(
    prioritiesToday: (await tx.store.scalar(
      "SELECT COUNT(*) FROM tasks WHERE deleted_at IS NULL AND (focus_day = ? OR (scheduled_day = ? AND priority = 3)) AND status <> 'done'",
      [today, today],
    )).toInt(),
    habitsDue: due,
    focusAvgMin: v[0] / 14,
    pagesAvg: v[1] / 14,
    readingBook: await tx.store.scalar("SELECT COUNT(*) FROM books WHERE status = 'reading' AND deleted_at IS NULL") > 0,
    oldTasks: (await tx.store.scalar(
      "SELECT COUNT(*) FROM tasks WHERE status IN ('todo','inbox') AND deleted_at IS NULL AND created_at < ?",
      [tx.now - 14 * 86400000],
    )).toInt(),
    inbox: (await tx.store.scalar("SELECT COUNT(*) FROM tasks WHERE status = 'inbox' AND deleted_at IS NULL")).toInt(),
    routinesToday: (await tx.store.list<Routine>()).where((r) => routineOn(r, today)).length,
    hasBudget: measured.any((g) => g.limitMin != null),
    workoutPlanned: due.any((h) => h.source == HabitSource.workout),
    baselineDailyMin: measured.isEmpty ? null : measured.fold<double>(0, (s, g) => s + g.baselineMin!),
    lowEnergy: energy <= 2,
    activeGoals: (await tx.store.scalar("SELECT COUNT(*) FROM goals WHERE status = 'active' AND deleted_at IS NULL")).toInt(),
  );
}

Future<void> _makeQuests(Tx tx, Metrics m) async {
  final today = tx.today, week = Day.weekStart(today);
  for (final q in await tx.store.list<Quest>(where: "status = 'active' AND end_day < ?", args: [today])) {
    await tx.put(q.copyWith(status: QuestStatus.expired));
  }
  Future<void> add(QuestDraft d, String from, String to, String id) => tx.put(
    Quest(
      id: id,
      kind: d.kind,
      template: d.template,
      periodDay: from,
      endDay: to,
      title: d.title.text,
      args: {'metric': d.metric.name, ...?d.title.args},
      target: d.target,
      xp: d.xp,
      coins: Economy.coinsFor(d.xp),
      refId: d.refId,
    ), //
  );
  Future<bool> missing(String id) async => await tx.store.getByType('quest', id) == null;
  if (await missing('q-$today-0')) {
    final ctx = await questContext(tx, m);
    final recent = {
      for (final q in await tx.store.list<Quest>(where: "kind = 'daily' AND period_day >= ?", args: [Day.add(today, -2)])) q.template,
    };
    for (final (i, d) in QuestMaker.daily(ctx, today, recent: recent).indexed) {
      await add(d, today, today, 'q-$today-$i');
    }
    if (await missing('w-$week')) await add(QuestMaker.weekly(ctx, week), week, Day.add(week, 6), 'w-$week');
    if (await missing('b-$week')) await add(QuestMaker.boss(ctx), week, Day.add(week, 6), 'b-$week');
  }
}

/// Never miss twice: the day after a missed one gets a small mission of its own.
Future<void> _makeComeback(Tx tx) async {
  final today = tx.today, id = 'c-$today';
  if (await tx.store.getByType('quest', id) != null) return;
  final y = (await tx.store.list<DaySummary>(where: 'logical_day = ?', args: [Day.add(today, -1)])).firstOrNull;
  if (y == null || !y.closed || y.qualified) return;
  // Somebody who never had a good day yet has nothing to come back to.
  if (await tx.store.scalar('SELECT COUNT(*) FROM day_summaries WHERE qualified = 1 AND deleted_at IS NULL') == 0) return;
  final d = QuestMaker.comeback;
  await tx.put(
    Quest(
      id: id,
      kind: d.kind,
      template: d.template,
      periodDay: today,
      endDay: today,
      title: d.title.text,
      args: {'metric': d.metric.name},
      xp: d.xp,
      coins: Economy.coinsFor(d.xp),
    ),
  );
}

/// Safe to call at any time. Closes finished days, prepares today and empties old trash.
Future<int> rollDay(Tx tx) async {
  tx.undoable = false;
  final m = Metrics(tx.store), today = tx.today;
  if (tx.prefs.text('firstDay') == null) await tx.settings.set('firstDay', today);
  final last = tx.prefs.text('lastRolledDay') ?? today;
  var closed = 0;
  // A year of absence is closed as a year, but never more.
  for (var d = Day.max(last, Day.add(today, -366)); d.compareTo(today) < 0; d = Day.add(d, 1)) {
    await _closeDay(tx, m, d);
    closed++;
  }
  await updateBaselines(tx);
  await _seedShop(tx);
  await _makeQuests(tx, m);
  await _makeComeback(tx);
  // The newest mark wins. An unfinished frog stays one only while no other was chosen.
  final frogs = await tx.store.list<Task>(
    where: "frog_day <= ? AND status NOT IN ('done','dropped')",
    args: [today],
    order: 'frog_day DESC, sort_order',
  );
  for (final t in frogs.skip(1)) {
    await tx.put(t.copyWith(frogDay: null));
  }
  if (closed > 0 || tx.prefs.text('lastRolledDay') == null) {
    await reconcileStreak(tx);
    for (final h in await tx.store.list<Habit>(where: 'archived_at IS NULL')) {
      await refreshStrength(tx, h);
    }
    final old = tx.now - 30 * 86400000;
    for (final spec in entitySpecs.values.where((s) => !s.internal && !s.readonly)) {
      for (final r in await tx.store.rows('SELECT id FROM ${spec.table} WHERE deleted_at IS NOT NULL AND deleted_at < ?', [old])) {
        await tx.store.erase(spec.name, r['id']! as String);
      }
    }
    await tx.store.db.customStatement('DELETE FROM applied_operations WHERE at < ?', [old]);
  }
  await tx.settings.set('lastRolledDay', today);
  if (closed > 0) tx.emit('newDay', {'closed': closed});
  return closed;
}

Future<void> _seedShop(Tx tx) async {
  final have = {for (final i in await tx.store.list<ShopItem>(deleted: true)) i.key: i};
  for (final c in shopCatalog) {
    if (!have.containsKey(c.key)) {
      await tx.put(ShopItem(id: 'shop-${c.key}', key: c.key, kind: c.kind, title: c.title.text, price: c.price));
    }
  }
}

void registerGame(Map<String, CommandSpec> r) {
  r['day.roll'] = CommandSpec((tx, a) => rollDay(tx), laptop: false);

  r['shop.buy'] = CommandSpec((tx, a) async {
    final item = await tx.need<ShopItem>(a.raw['id']);
    if (item.price <= 0) throw const NotAllowed('This one is earned, not bought.');
    final once = item.kind != ShopKind.reward && item.kind != ShopKind.boost;
    if (once && item.owned) throw const NotAllowed('You already own this.');
    if (item.kind == ShopKind.boost && item.lastBoughtDay != null && Day.weekStart(item.lastBoughtDay!) == Day.weekStart(tx.today)) {
      throw const NotAllowed('One boost a week. The next one is ready on Monday.');
    }
    final coins = await tx.balance(LedgerKind.coin);
    if (coins < item.price) throw NotAllowed('You need ${item.price - coins} more coins.');
    final n = item.timesBought + 1;
    await tx.setReward('buy:${item.id}:${tx.newId()}', LedgerKind.coin, -item.price, reason: 'shop', refId: item.id);
    await tx.put(item.copyWith(owned: once ? true : item.owned, timesBought: n, lastBoughtDay: tx.today));
    tx
      ..say('Bought {title}', {'title': item.title})
      ..emit('purchase', {'title': item.title, 'kind': item.kind.name});
    return null;
  });

  r['shop.equip'] = CommandSpec((tx, a) async {
    final item = await tx.need<ShopItem>(a.raw['id']);
    final on = a.flag('on', or: true);
    if (!item.owned) throw const NotAllowed('Buy it first.');
    if (on && (item.kind == ShopKind.theme || item.kind == ShopKind.outfit)) {
      for (final o in await tx.store.list<ShopItem>(where: 'kind = ? AND equipped = 1', args: [item.kind.name])) {
        await tx.put(o.copyWith(equipped: false));
      }
    }
    await tx.put(item.copyWith(equipped: on));
    tx.say(on ? 'In use now' : 'Put away');
    return null;
  });

  r['reward.save'] = CommandSpec((tx, a) async {
    final id = a.optStr('id');
    final old = id == null ? null : await tx.store.get<ShopItem>(id);
    if (old != null && !old.custom) throw const NotAllowed('Only your own rewards can be edited.');
    final title = a.str('title', max: 120), price = a.integer('price', min: 1, max: 100000);
    if (RegExp(
      r'\b(instagram|tiktok|snapchat|facebook|youtube|twitter|reddit|social media|scroll(ing)?)\b',
      caseSensitive: false,
    ).hasMatch(title)) {
      throw const NotAllowed('Social media time is never for sale here. Pick something that really refreshes you.');
    }
    final newId = id ?? tx.newId();
    tx.say('Reward saved');
    return (await tx.put(
      (old ?? ShopItem(id: newId, key: 'reward.$newId', kind: ShopKind.reward, title: title, price: price, custom: true)).copyWith(
        title: title,
        price: price,
      ),
    )).toJson();
  });
  r['reward.delete'] = CommandSpec((tx, a) async {
    final i = await tx.need<ShopItem>(a.raw['id']);
    if (!i.custom) throw const NotAllowed('Only your own rewards can be removed.');
    await tx.trash(i);
    tx.say('Reward removed');
    return null;
  });

  r['station.arrange'] = CommandSpec((tx, a) async {
    final owned = {for (final i in await tx.store.list<ShopItem>(where: "kind = 'decoration' AND owned = 1")) i.key};
    final known = {for (final m in await tx.store.list<StationModule>()) m.key.name: m};
    final slots = <int>{}, placed = <String>{};
    for (final m in a.maps('modules', max: 7)) {
      final x = Args(m);
      final mod = known[x.str('key')] ?? (throw const InvalidInput('Unknown module', 'modules'));
      final slot = x.integer('slot', min: 0, max: 6);
      final decor = x.strings('decorations', max: 3);
      if (!slots.add(slot)) throw const InvalidInput('Two modules cannot share a place', 'modules');
      for (final d in decor) {
        if (!owned.contains(d) || !placed.add(d)) throw const InvalidInput('This decoration is not available', 'modules');
      }
      await tx.put(mod.copyWith(slot: slot, decorations: decor));
    }
    tx.say('Station rearranged');
    return null;
  });

  r['undo'] = CommandSpec((tx, a) async {
    final id = a.optStr('opId');
    final op = id != null
        ? await tx.store.get<AppliedOperation>(id)
        : (await tx.store.list<AppliedOperation>(
            where: 'undoable = 1 AND undone_at IS NULL',
            order: 'at DESC, rowid DESC',
            limit: 1,
          )).firstOrNull;
    if (op == null || !op.undoable) throw const NotAllowed('Nothing to undo.');
    if (op.undoneAt != null) return null;
    final changes = [for (final c in jsonDecode(op.changes) as List) Change.fromJson((c as Map).cast<String, Object?>())];
    for (final c in changes.reversed) {
      await _revert(tx, c);
    }
    await tx.store.write(op.copyWith(undoneAt: tx.now));
    tx
      ..undoable = false
      ..emit('undone', {'opId': op.id, 'label': jsonDecode(op.label)});
    return op.id;
  });
}

/// Derived records are recomputed after the undo, so their old images are not restored.
const _derived = {'quest', 'daySummary', 'stationModule', 'achievement'};

Future<void> _revert(Tx tx, Change c) async {
  if (c.type == 'ledgerEntry') {
    final base = c.after!['baseKey']! as String, kind = LedgerKind.values.byName(c.after!['kind']! as String);
    if (kind == LedgerKind.streak || kind == LedgerKind.shield || kind == LedgerKind.altitude || base.startsWith('quest:')) return;
    final now = await tx.store.scalar('SELECT COALESCE(SUM(amount), 0) FROM ledger WHERE base_key = ?', [base]);
    await tx.setReward(base, kind, now.toInt() - (c.after!['amount']! as int));
    return;
  }
  for (final j in [c.before, c.after]) {
    for (final k in const ['logicalDay', 'completedDay']) {
      final d = j?[k];
      if (d is String) tx.touchedDays.add(d);
    }
  }
  if (_derived.contains(c.type) && c.type != 'daySummary') return;
  final current = await tx.store.getByType(c.type, c.id);
  if (current == null) {
    if (c.before != null) await tx.put(entitySpecs[c.type]!.fromJson(c.before!));
    return;
  }
  if (c.before == null) {
    if (c.type == 'daySummary') return;
    await tx.trash(current);
    return;
  }
  // Only fields this action changed go back. Later edits to other fields stay.
  final restored = current.toJson();
  for (final k in c.before!.keys) {
    if (k == 'revision' || k == 'updatedAt') continue;
    if (c.type == 'daySummary' && k != 'lowPower') continue;
    if (jsonEncode(c.before![k]) != jsonEncode(c.after?[k])) restored[k] = c.before![k];
  }
  await tx.put(entitySpecs[c.type]!.fromJson(restored));
}

/// Kept here so settings and planner agree on the names.
const peakTimes = PeakTime.values;
