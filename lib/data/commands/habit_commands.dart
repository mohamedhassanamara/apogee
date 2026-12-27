import '../../domain/entities/entities.dart';
import '../../domain/game/economy.dart';
import '../../domain/habits/habits.dart';
import '../../domain/time/day.dart';
import '../errors.dart';
import 'commands.dart';
import 'entity_commands.dart';
import 'reward_rules.dart';

Future<Map<String, LogLevel>> logsOf(Tx tx, String habitId) async => {
  for (final l in await tx.store.list<HabitLog>(where: 'habit_id = ?', args: [habitId])) l.logicalDay: l.level,
};

Future<void> refreshStrength(Tx tx, Habit h) async {
  final s = HabitEngine.strength(h, await logsOf(tx, h.id), tx.today);
  final rounded = (s * 10).round() / 10;
  if (rounded != h.strength) await tx.put(h.copyWith(strength: rounded));
}

/// Sets the value of a habit for a day. One row and one payment per habit and day, whatever the source.
Future<HabitLog> logHabit(Tx tx, Habit h, String day, double value, {LogLevel? level, HabitSource source = HabitSource.manual}) async {
  if (day.compareTo(tx.today) > 0) throw const InvalidInput('Habits cannot be logged for future days', 'day');
  if (day.compareTo(h.startDay) < 0) await tx.put(h.copyWith(startDay: day));
  final old = (await tx.store.list<HabitLog>(where: 'habit_id = ? AND logical_day = ?', args: [h.id, day], deleted: true)).firstOrNull;
  final l = level ?? HabitEngine.levelFor(h, value);
  final log = await tx.put(
    (old ?? HabitLog(id: '${h.id}:$day', habitId: h.id, logicalDay: day)).copyWith(value: value, level: l, source: source, deletedAt: null),
  );
  tx.touchedDays.add(day);
  await pay(
    tx,
    'habit:${h.id}:$day',
    switch (l) {
      LogLevel.normal => Economy.habitNormal,
      LogLevel.minimum => Economy.habitMinimum,
      _ => 0,
    },
    day: day,
    reason: 'habit',
    refId: h.id,
  );
  await refreshStrength(tx, (await tx.store.get<Habit>(h.id))!);
  return log;
}

/// Feeds habits that follow a module: a workout, reading minutes, focus minutes.
/// Values come from the module's own records, so a workout imported twice still counts once.
Future<void> syncSourceHabits(Tx tx, HabitSource source, String day) async {
  for (final h in await tx.store.list<Habit>(where: 'source = ? AND archived_at IS NULL', args: [source.name])) {
    if (day.compareTo(h.startDay) < 0) continue;
    final manual = (await tx.store.list<HabitLog>(
      where: "habit_id = ? AND logical_day = ? AND source = 'manual'",
      args: [h.id, day],
    )).firstOrNull;
    if (manual != null) continue;
    final minutes = h.type == HabitType.duration;
    final v = await tx.store.scalar(
      switch (source) {
        HabitSource.workout =>
          'SELECT ${minutes ? 'COALESCE(SUM(minutes), 0)' : 'COUNT(*)'} FROM workouts WHERE logical_day = ? AND deleted_at IS NULL',
        HabitSource.reading =>
          minutes || h.type == HabitType.yesNo
              ? 'SELECT COALESCE(SUM(minutes), 0) FROM reading_sessions WHERE logical_day = ? AND deleted_at IS NULL'
              : 'SELECT COALESCE(SUM(MAX(0, to_position - from_position)), 0) FROM reading_sessions WHERE logical_day = ? AND deleted_at IS NULL',
        HabitSource.focus =>
          "SELECT COALESCE(SUM(focused_min), 0) FROM focus_sessions WHERE logical_day = ? AND status = 'done' AND deleted_at IS NULL",
        HabitSource.work => 'SELECT COALESCE(SUM((ended_at - started_at) / 60000), 0) FROM work_sessions WHERE logical_day = ? AND ended_at IS NOT NULL AND deleted_at IS NULL',
        _ => 'SELECT 0 WHERE ? IS NULL',
      },
      [day],
    );
    final value = h.type == HabitType.yesNo ? (v > 0 ? 1.0 : 0.0) : v.toDouble();
    final had = await tx.store.list<HabitLog>(where: 'habit_id = ? AND logical_day = ?', args: [h.id, day]);
    if (value > 0 || had.isNotEmpty) await logHabit(tx, h, day, value, source: source);
  }
}

void registerHabits(Map<String, CommandSpec> r) {
  r['habit.create'] = CommandSpec((tx, a) async {
    final last = await tx.store.scalar('SELECT COALESCE(MAX(sort_order), 0) FROM habits');
    final h = await createEntity<Habit>(
      tx,
      {'sortOrder': last + 1, 'startDay': tx.today, ...a.map('data')},
      id: a.optStr('id'),
      extra: {'startDay'},
    );
    checkHabit(h);
    tx.say('Habit added');
    return h.toJson();
  });

  r['habit.update'] = CommandSpec((tx, a) async {
    final h = await patchEntity(tx, 'habit', a.str('id'), a.map('patch'), revision: a.optInt('revision')) as Habit;
    checkHabit(h);
    await refreshStrength(tx, h);
    tx.say('Habit updated');
    return null;
  });

  r['habit.log'] = CommandSpec((tx, a) async {
    final h = await tx.need<Habit>(a.raw['id']);
    final day = a.optDay('day') ?? tx.today;
    final old = (await tx.store.list<HabitLog>(where: 'habit_id = ? AND logical_day = ?', args: [h.id, day])).firstOrNull;
    final double value;
    LogLevel? level;
    if (a.flag('minimum')) {
      value = h.type == HabitType.yesNo || h.type == HabitType.avoid ? 1 : h.minTarget;
      level = LogLevel.minimum;
    } else if (a.raw['delta'] != null) {
      value = ((old?.level == LogLevel.skipped ? 0 : old?.value ?? 0) + a.number('delta')).clamp(0, 100000).toDouble();
    } else {
      value = a.raw['value'] == null
          ? (h.type == HabitType.yesNo || h.type == HabitType.avoid ? 1 : h.target)
          : a.number('value', min: 0, max: 100000);
    }
    final log = await logHabit(tx, h, day, value, level: level);
    tx.say(HabitEngine.counts(log.level) ? 'Habit kept' : 'Progress saved');
    return log.toJson();
  });

  r['habit.skip'] = CommandSpec((tx, a) async {
    final h = await tx.need<Habit>(a.raw['id']);
    await logHabit(tx, h, a.optDay('day') ?? tx.today, 0, level: LogLevel.skipped);
    tx.say('Skipped for today');
    return null;
  });

  r['habit.clear'] = CommandSpec((tx, a) async {
    final h = await tx.need<Habit>(a.raw['id']);
    final day = a.optDay('day') ?? tx.today;
    final log = (await tx.store.list<HabitLog>(where: 'habit_id = ? AND logical_day = ?', args: [h.id, day])).firstOrNull;
    if (log == null) return null;
    await pay(tx, 'habit:${h.id}:$day', 0);
    await tx.trash(log);
    tx.touchedDays.add(day);
    await refreshStrength(tx, h);
    tx.say('Habit entry removed');
    return null;
  });

  r['habit.archive'] = CommandSpec((tx, a) async {
    final h = await tx.need<Habit>(a.raw['id']);
    await tx.put(h.copyWith(archivedAt: a.flag('on', or: true) ? tx.now : null));
    tx.say(a.flag('on', or: true) ? 'Habit archived' : 'Habit active again');
    return null;
  });
}

void checkHabit(Habit h) {
  if (h.target <= 0 || h.minTarget <= 0 || h.minTarget > h.target) {
    throw const InvalidInput('The minimum must be above zero and not above the target', 'minTarget');
  }
  if (h.perWeek < 1 || h.perWeek > 7) throw const InvalidInput('Choose 1 to 7 times a week', 'perWeek');
  if (h.schedule == HabitSchedule.days && (h.days.isEmpty || h.days.any((d) => d < 1 || d > 7))) {
    throw const InvalidInput('Choose at least one day', 'days');
  }
  if (h.reminderMin != null && (h.reminderMin! < 0 || h.reminderMin! > 1439)) {
    throw const InvalidInput('Invalid reminder time', 'reminderMin');
  }
}

String weekKey(String day) => Day.weekStart(day);
