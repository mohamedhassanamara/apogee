import 'dart:math' as math;

import '../../domain/entities/entities.dart';
import '../../domain/game/economy.dart';
import '../../domain/goals/season.dart';
import '../../domain/time/day.dart';
import '../errors.dart';
import '../read/seasons.dart';
import 'commands.dart';
import 'reward_rules.dart';

/// Earned by a season with enough strong weeks. It has no price.
const beaconKey = 'decor.beacon';

Future<Season?> activeSeason(Tx tx) async => (await tx.store.list<Season>(where: "status = 'active'", limit: 1)).firstOrNull;

/// Writes down the weeks that are over and pays the strong ones. A week keeps the plan it ended with,
/// so moving old tasks away on Monday changes nothing. What was done but logged late still counts.
Future<void> settleSeason(Tx tx) async {
  final s = await activeSeason(tx);
  if (s == null) return;
  final now = SeasonEngine.weekOf(s, tx.today);
  final weeks = <String, Object?>{...?s.weeks};
  var changed = false;
  for (var n = 1; n < now && n <= SeasonEngine.weeks; n++) {
    final old = SeasonEngine.recorded(s, n), from = SeasonEngine.weekStart(s, n), to = SeasonEngine.weekEnd(s, n);
    if (old != null && !tx.touchedDays.any((d) => d.compareTo(from) >= 0 && d.compareTo(to) <= 0)) continue;
    final x = await weekScore(tx.store, s, n), planned = math.max(old?.planned ?? 0, x.planned);
    final score = WeekScore(planned, math.min(planned, x.done));
    if (old != null && old.planned == score.planned && old.done == score.done) continue;
    weeks['$n'] = score.toJson();
    changed = true;
    await pay(tx, 'seasonweek:${s.id}:$n', score.strong ? Economy.strongWeekXp : 0, day: tx.today, reason: 'season', refId: s.id);
    if (score.strong && !(old?.strong ?? false)) tx.emit('strongWeek', {'week': n, 'percent': (score.share! * 100).round()});
  }
  if (changed) await tx.put(s.copyWith(weeks: weeks));
}

Future<List<String>> _goals(Tx tx, Args a) async {
  final ids = a.strings('goalIds', max: 10).toSet().toList();
  if (ids.isEmpty || ids.length > SeasonEngine.maxGoals) throw const InvalidInput('Choose 1 to 3 goals', 'goalIds');
  for (final id in ids) {
    if ((await tx.need<Goal>(id)).status != GoalStatus.active) throw const InvalidInput('Choose goals that are active', 'goalIds');
  }
  return ids;
}

void registerSeasons(Map<String, CommandSpec> r) {
  r['season.start'] = CommandSpec((tx, a) async {
    if (await activeSeason(tx) != null) throw const NotAllowed('A season is already running.');
    final start = a.optDay('startDay') ?? Day.weekStart(tx.today);
    if (Day.weekday(start) != 1) throw const InvalidInput('A season starts on a Monday', 'startDay');
    if (Day.diff(Day.weekStart(tx.today), start) < 0 || Day.diff(tx.today, start) > 28) {
      throw const InvalidInput('Start this week or within the next four weeks', 'startDay');
    }
    final s = await tx.put(
      Season(id: a.optStr('id') ?? tx.newId(), title: a.str('title', max: 120).trim(), startDay: start, goalIds: await _goals(tx, a)),
    );
    tx.say('Season started');
    return s.toJson();
  });

  r['season.update'] = CommandSpec((tx, a) async {
    final s = await tx.need<Season>(a.raw['id']);
    if (s.status != SeasonStatus.active) throw const NotAllowed('This season is over.');
    tx.say('Season changed');
    return (await tx.put(s.copyWith(title: a.optStr('title', max: 120), goalIds: a.raw['goalIds'] == null ? null : await _goals(tx, a))))
        .toJson();
  });

  // The end of the twelve weeks.
  r['season.finish'] = CommandSpec((tx, a) async {
    final s = await tx.need<Season>(a.raw['id']);
    if (s.status != SeasonStatus.active) throw const NotAllowed('This season is over.');
    if (!SeasonEngine.isOver(s, tx.today)) throw const NotAllowed('The twelve weeks are not over yet.');
    await settleSeason(tx);
    final now = await tx.need<Season>(s.id), strong = SeasonEngine.strongWeeks(now), beacon = strong >= SeasonEngine.strongNeeded;
    final any = [for (var n = 1; n <= SeasonEngine.weeks; n++) SeasonEngine.recorded(now, n)?.done ?? 0].any((d) => d > 0);
    await tx.put(now.copyWith(status: SeasonStatus.done, completedAt: tx.now));
    await pay(tx, 'season:${s.id}', beacon ? Economy.seasonXp : (any ? Economy.seasonShortXp : 0), reason: 'season', refId: s.id);
    if (beacon) {
      final item = (await tx.store.list<ShopItem>(where: 'key = ?', args: [beaconKey])).firstOrNull;
      if (item != null && !item.owned) await tx.put(item.copyWith(owned: true, equipped: true));
    }
    tx
      ..say('Season landed')
      ..emit('seasonDone', {'title': s.title, 'strong': strong, 'beacon': beacon});
    return {'strong': strong, 'beacon': beacon};
  });

  // Leaving early costs nothing that was earned.
  r['season.end'] = CommandSpec((tx, a) async {
    final s = await tx.need<Season>(a.raw['id']);
    if (s.status != SeasonStatus.active) throw const NotAllowed('This season is over.');
    await tx.put(s.copyWith(status: SeasonStatus.ended, completedAt: tx.now));
    tx.say('Season ended early');
    return null;
  });
}
