import 'package:apogee/data/read/notes.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/domain/reading/reading.dart';
import 'package:apogee/domain/sleep/alarms.dart';
import 'package:apogee/domain/sleep/sleep.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late Harness h;
  setUp(() async {
    h = await Harness.start(min: 600);
    await h.app.settings.set('notifyOn', true);
  });
  tearDown(() => h.close());
  Future<Map<String, int>> keys() async => {
    for (final n in await NoteBook(h.app).plan())
      for (final i in n.items) '${i.key}@${h.app.clock.dayOf(i.at)}': i.at,
  };

  test('nothing is planned while notifications are off', () async {
    await h.app.settings.set('notifyOn', false);
    expect(await NoteBook(h.app).plan(), isEmpty);
  });

  test('habit reminders disappear once the habit is kept', () async {
    final id = await h.make('habit.create', {'title': 'Walk', 'reminderMin': 1080});
    expect((await keys()).keys, contains('habit:$id@2026-07-15'));
    await h.run('habit.log', {'id': id});
    expect((await keys()).keys, isNot(contains('habit:$id@2026-07-15')));
    expect((await keys()).keys, contains('habit:$id@2026-07-16'));
  });

  test('never during sleep hours', () async {
    await h.make('habit.create', {'title': 'Late', 'reminderMin': 1430});
    for (final n in await NoteBook(h.app).plan()) {
      expect(NoteBook.isAsleep(const SleepPlan(id: 'x', freeDays: [6, 7]), AgeBand.adult, h.app.clock, n.at), isFalse);
      expect(n.lead.title.args?['title'], isNot('Late'));
    }
  });

  test('at most six a day, sent ones included', () async {
    for (var i = 0; i < 12; i++) {
      await h.make('habit.create', {'title': 'H$i', 'reminderMin': 660 + i * 40});
    }
    final perDay = <String, int>{};
    for (final n in await NoteBook(h.app).plan()) {
      perDay.update(h.app.clock.dayOf(n.at), (v) => v + 1, ifAbsent: () => 1);
    }
    expect(perDay.values.every((v) => v <= 6), isTrue);
    await h.app.settings.set('notesSent', {'2026-07-15': 5});
    expect((await NoteBook(h.app).plan()).where((n) => h.app.clock.dayOf(n.at) == '2026-07-15').length, 1);
  });

  test('five silent reminders stop the reminder, one answer resets', () async {
    final id = await h.make('habit.create', {'title': 'Walk', 'reminderMin': 1080});
    for (var i = 0; i < 5; i++) {
      await h.app.settings.set('notesPlanned', [
        {
          'at': h.app.clock.at(h.app.clock.today, 1080),
          'keys': ['habit:$id'],
        },
      ]);
      h.forward(days: 1);
      await NoteBook(h.app).settlePast();
    }
    expect(h.app.settings.current.map('ignored')['habit:$id'], 5);
    expect((await keys()).keys.where((k) => k.startsWith('habit:$id')), isEmpty);
    await h.app.settings.set('notesPlanned', [
      {
        'at': h.now - 60000,
        'keys': ['habit:$id'],
      },
    ]);
    await h.run('habit.log', {'id': id});
    await NoteBook(h.app).settlePast();
    expect(h.app.settings.current.map('ignored'), isEmpty);
  });

  test('alarms repeat weekly in a stable week and are dated during a shift', () {
    const p = SleepPlan(id: 'x', freeDays: [6, 7], wakeMin: 420, freeWakeMin: 450, alarmOn: true);
    final a = AlarmPlan.of(p, h.app.clock, AgeBand.adult);
    expect(
      [
        for (final x in a) [x.minute, x.days],
      ],
      [
        [
          420,
          [1, 2, 3, 4, 5],
        ],
        [
          450,
          [6, 7],
        ],
      ],
    );
    final s = AlarmPlan.of(
      p.copyWith(shiftFromMin: 420, shiftToMin: 360, shiftStartDay: '2026-07-16', wakeMin: 360),
      h.app.clock,
      AgeBand.adult,
    );
    expect(s.first.at, h.app.clock.at('2026-07-16', 405));
    expect(s.length, 13);
    expect(AlarmPlan.of(p.copyWith(alarmOn: false), h.app.clock, AgeBand.adult), isEmpty);
  });

  test('reading pace, projection and pages per hour', () {
    const b = Book(id: 'b', title: 'T', totalPages: 300, position: 100);
    ReadingSession s(String day, double from, double to, int min) =>
        ReadingSession(id: '$day$from', bookId: 'b', logicalDay: day, startedAt: 0, minutes: min, fromPosition: from, toPosition: to);
    final r = ReadingStats.of(b, [s('2026-07-06', 0, 50, 60), s('2026-07-15', 50, 100, 40)], '2026-07-15');
    expect(r.perHour, 60);
    expect(r.finishDay, Day.add('2026-07-15', 20));
    expect(ReadingStats.of(b, [s('2026-07-15', 0, 5, 10)], '2026-07-15').perHour, isNull);
    expect(ReadingStats.pagesPerHour([b], [s('2026-07-06', 0, 50, 60)]), 50);
  });
}
