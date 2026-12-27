import '../../domain/automation/ics.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../errors.dart';
import 'commands.dart';

/// How far a calendar file is read: one week back, half a year ahead.
IcsResult readCalendar(String text, LogicalClock clock) =>
    Ics.read(text, home: clock.location, from: Day.add(clock.today, -7), to: Day.add(clock.today, 180));

void registerCalendar(Map<String, CommandSpec> r) {
  // One command, so one undo takes the whole file back.
  r['calendar.import'] = CommandSpec((tx, a) async {
    final read = readCalendar(a.str('text', max: 5000000), tx.clock);
    final skip = a.raw['skip'] == null ? const <String>{} : a.strings('skip').toSet();
    final use = [
      for (final e in read.events)
        if (!skip.contains(e.key)) e,
    ];
    if (use.isEmpty) throw const InvalidInput('Nothing is selected', 'skip');
    final known = {for (final b in await tx.store.list<TimeBlock>(where: "external_id LIKE 'ics:%'", deleted: true)) b.externalId!: b};
    for (final e in use) {
      final old = known[e.key];
      await tx.put(
        TimeBlock(
          id: old?.id ?? tx.newId(),
          createdAt: old?.createdAt ?? 0,
          day: e.day,
          startMin: e.startMin,
          endMin: e.endMin,
          title: e.title,
          kind: old?.kind ?? BlockKind.event,
          color: old?.color,
          externalId: e.key,
        ),
      );
    }
    tx.say('{n, plural, one{# appointment imported} other{# appointments imported}}', {'n': use.length});
    return use.length;
  });
}

/// Planned tasks and appointments as a calendar file.
Future<String> calendarFile(AppCommands app, String from, String to) async {
  final c = app.clock;
  final blocks = await app.store.list<TimeBlock>(where: 'day BETWEEN ? AND ?', args: [from, to], order: 'day, start_min');
  final tasks = await app.store.list<Task>(
    where: "scheduled_day BETWEEN ? AND ? AND status NOT IN ('dropped','someday')",
    args: [from, to],
    order: 'scheduled_day, scheduled_min',
  );
  return Ics.write([
    for (final b in blocks)
      (
        uid: 'block-${b.id}',
        title: b.title.isEmpty ? 'Block' : b.title,
        day: b.day,
        startMs: c.at(b.day, b.startMin),
        endMs: c.at(b.day, b.endMin),
      ),
    for (final t in tasks)
      if (t.scheduledMin case final m?)
        (
          uid: 'task-${t.id}',
          title: t.title,
          day: t.scheduledDay!,
          startMs: c.at(t.scheduledDay!, m),
          endMs: c.at(t.scheduledDay!, m + (t.estimateMin ?? 30)),
        )
      else
        (uid: 'task-${t.id}', title: t.title, day: t.scheduledDay!, startMs: null, endMs: null),
  ], now: c.now());
}
