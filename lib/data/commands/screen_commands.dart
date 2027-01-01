import '../../domain/entities/entities.dart';
import '../../domain/game/economy.dart';
import '../../domain/screentime/screentime.dart';
import '../../domain/screentime/urges.dart';
import '../../domain/time/day.dart';
import '../errors.dart';
import 'commands.dart';
import 'reward_rules.dart';

Future<int?> usedMinutes(Tx tx, String groupId, String day) async {
  final r = await tx.store.rows(
    'SELECT MAX(minutes) m FROM screen_samples WHERE group_id = ? AND logical_day = ? AND accepted = 1 AND deleted_at IS NULL',
    [groupId, day],
  );
  return r.first['m'] as int?;
}

/// Pays for a finished day within every limit. Days without data only count when the phone was measuring.
Future<void> scoreBudget(Tx tx, String day) async {
  if (day.compareTo(tx.today) >= 0) return;
  final groups = (await tx.store.list<ScreenGroup>())
      .where((g) => g.limitMin != null && g.baselineMin != null && g.baselineStart.compareTo(day) <= 0)
      .toList();
  if (groups.isEmpty) return;
  var ok = true;
  for (final g in groups) {
    final used = await usedMinutes(tx, g.id, day) ?? (tx.prefs.flag('screenOn') && g.hasSelection ? 0 : null);
    if (used == null || used > g.limitMin!) ok = false;
  }
  await pay(tx, 'budget:$day', ok ? Economy.underBudget : 0, day: day, reason: 'budget');
}

Future<double?> _baseline(Tx tx, ScreenGroup g) async {
  final rows = await tx.store.rows(
    'SELECT logical_day, MAX(minutes) m FROM screen_samples WHERE group_id = ? AND logical_day >= ? AND logical_day < ? AND accepted = 1 AND deleted_at IS NULL GROUP BY logical_day ORDER BY logical_day',
    [g.id, g.baselineStart, tx.today],
  );
  return ScreenTimeEngine.baseline(rows.map((r) => r['m']! as int), daysElapsed: Day.diff(g.baselineStart, tx.today));
}

Future<void> updateBaselines(Tx tx) async {
  for (final g in await tx.store.list<ScreenGroup>(where: 'baseline_min IS NULL')) {
    final b = await _baseline(tx, g);
    if (b != null) {
      await tx.put(g.copyWith(baselineMin: b));
      tx.emit('baseline', {'groupId': g.id, 'name': g.name, 'minutes': b.round()});
    }
  }
}

Future<void> _urge(Tx tx, Feeling f, {String? groupId, required bool opened}) =>
    tx.put(Urge(id: tx.newId(), groupId: groupId, logicalDay: tx.today, feeling: f.name, opened: opened, at: tx.now));

void registerScreen(Map<String, CommandSpec> r) {
  r['screen.group'] = CommandSpec((tx, a) async {
    final id = a.optStr('id');
    final old = id == null ? null : await tx.store.get<ScreenGroup>(id);
    if (old == null && (await tx.store.list<ScreenGroup>()).length >= ScreenTimeEngine.maxGroups) {
      throw const NotAllowed('You can have up to 4 groups.');
    }
    var g = old ?? ScreenGroup(id: id ?? tx.newId(), name: a.str('name', max: 60), baselineStart: tx.today);
    g = g.copyWith(
      name: a.optStr('name', max: 60),
      color: a.optInt('color', min: 1, max: 8),
      goalMin: a.optInt('goalMin', min: 0, max: 600),
      shieldOn: a.raw['shieldOn'] == null ? null : a.flag('shieldOn'),
      hasSelection: a.raw['hasSelection'] == null ? null : a.flag('hasSelection'),
    );
    if (a.raw.containsKey('limitMin')) {
      if (g.baselineMin == null) throw const NotAllowed('Limits start after the observation week.');
      g = g.copyWith(limitMin: a.optInt('limitMin', min: 5, max: 600));
      // Remembers when the last step was taken, or refused, so the next one is offered a week later.
      await tx.settings.set('limitSteps', {...tx.prefs.map('limitSteps'), g.id: tx.today});
    }
    tx.say('Group saved');
    return (await tx.put(g)).toJson();
  }, laptop: false);

  r['screen.removeGroup'] = CommandSpec((tx, a) async {
    await tx.trash(await tx.need<ScreenGroup>(a.raw['id']));
    tx.say('Group removed');
    return null;
  }, laptop: false);

  // Threshold events from the monitor extension. Rejected ones are kept, marked, for honesty and debugging.
  r['screen.samples'] = CommandSpec((tx, a) async {
    tx.undoable = false;
    final items = a.maps('samples')..sort((x, y) => ((x['at'] as num?) ?? 0).compareTo((y['at'] as num?) ?? 0));
    final days = <String>{};
    for (final s in items) {
      final x = Args(s);
      final g = await tx.store.get<ScreenGroup>(x.str('groupId'));
      if (g == null) continue;
      final at = x.integer('at'), minutes = x.integer('minutes');
      final day = tx.clock.dayOf(at);
      final known = await tx.store.list<ScreenSample>(where: 'group_id = ? AND logical_day = ?', args: [g.id, day]);
      if (known.any((k) => k.minutes == minutes && k.at == at) || known.any((k) => k.source == DataSource.manual)) continue;
      final ok = ScreenTimeEngine.isPlausible(
        UsageSample(minutes, at),
        dayStart: tx.clock.startOf(day),
        accepted: [
          // A measured total may jump, for example after one more app joined the group. Thresholds may not.
          if (!x.flag('exact'))
            for (final k in known)
              if (k.accepted) UsageSample(k.minutes, k.at),
        ],
      );
      await tx.put(
        ScreenSample(
          id: tx.newId(),
          groupId: g.id,
          logicalDay: day,
          minutes: minutes,
          at: at,
          accepted: ok,
          source: x.optChoice('source', DataSource.values) ?? DataSource.ladder,
        ),
      );
      days.add(day);
    }
    for (final d in days) {
      await scoreBudget(tx, d);
    }
    if (days.any((d) => d.compareTo(tx.today) < 0)) {
      // The rest of a finished day arrives after the day changed. Until a limit is built on it, the normal week follows.
      for (final g in await tx.store.list<ScreenGroup>(where: 'baseline_min IS NOT NULL AND limit_min IS NULL')) {
        final b = await _baseline(tx, g);
        if (b != null && b != g.baselineMin) await tx.put(g.copyWith(baselineMin: b));
      }
      await updateBaselines(tx);
    }
    return null;
  }, laptop: false);

  r['screen.manual'] = CommandSpec((tx, a) async {
    final g = await tx.need<ScreenGroup>(a.raw['groupId']);
    final day = a.day('day');
    if (day.compareTo(tx.today) > 0) throw const InvalidInput('This day has not happened yet', 'day');
    final minutes = a.integer('minutes', min: 0, max: 1440);
    for (final s in await tx.store.list<ScreenSample>(where: 'group_id = ? AND logical_day = ?', args: [g.id, day])) {
      await tx.trash(s);
    }
    await tx.put(ScreenSample(id: tx.newId(), groupId: g.id, logicalDay: day, minutes: minutes, at: tx.now, source: DataSource.manual));
    if (g.baselineMin == null && day.compareTo(g.baselineStart) < 0) await tx.put(g.copyWith(baselineStart: day));
    await updateBaselines(tx);
    await scoreBudget(tx, day);
    tx.say('Usage saved');
    return null;
  });

  // The app stayed closed, or there is no block and somebody just wanted to notice the urge.
  r['screen.urge'] = CommandSpec((tx, a) async {
    final group = a.optStr('groupId');
    if (group != null) await tx.need<ScreenGroup>(group);
    await _urge(tx, a.choice('feeling', Feeling.values), groupId: group, opened: a.flag('opened'));
    tx.undoable = false;
    return null;
  }, laptop: false);

  r['screen.pass'] = CommandSpec((tx, a) async {
    final g = await tx.need<ScreenGroup>(a.raw['groupId']);
    final minutes = a.integer('minutes');
    if (!ScreenTimeEngine.passMinutes.contains(minutes)) throw const InvalidInput('Choose 5, 10 or 15 minutes', 'minutes');
    final used = await tx.store.scalar('SELECT COUNT(*) FROM screen_passes WHERE logical_day = ? AND deleted_at IS NULL', [tx.today]);
    if (used >= ScreenTimeEngine.passesPerDay) throw const NotAllowed('All 3 passes of today are used.');
    tx.undoable = false;
    final feeling = a.optChoice('feeling', Feeling.values);
    if (feeling != null) await _urge(tx, feeling, groupId: g.id, opened: true);
    return (await tx.put(
      ScreenPass(
        id: tx.newId(),
        groupId: g.id,
        logicalDay: tx.today,
        minutes: minutes,
        reason: a.optStr('reason', max: 200) ?? '',
        grantedAt: tx.now,
      ),
    )).toJson();
  }, laptop: false);
}
