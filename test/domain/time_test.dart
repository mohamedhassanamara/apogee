import 'package:apogee/domain/tasks/recurrence.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  tzdata.initializeTimeZones();
  final paris = tz.getLocation('Europe/Paris'), ny = tz.getLocation('America/New_York');
  int at(tz.Location l, int y, int m, int d, int h, [int min = 0]) => tz.TZDateTime(l, y, m, d, h, min).millisecondsSinceEpoch;

  group('logical day', () {
    final c = LogicalClock(paris);
    test('01:00 belongs to the evening before', () {
      expect(c.dayOf(at(paris, 2026, 7, 16, 1)), '2026-07-15');
      expect(c.dayOf(at(paris, 2026, 7, 16, 3, 59)), '2026-07-15');
      expect(c.dayOf(at(paris, 2026, 7, 16, 4)), '2026-07-16');
      expect(c.logicalMinuteOf(at(paris, 2026, 7, 16, 1)), 1500);
    });
    test('month and year borders', () => expect(c.dayOf(at(paris, 2027, 1, 1, 2)), '2026-12-31'));
    test('custom start hour', () => expect(LogicalClock(paris, dayStartMin: 0).dayOf(at(paris, 2026, 7, 16, 1)), '2026-07-16'));
    test('the same instant is another day after travelling', () {
      final ms = at(paris, 2026, 7, 16, 9);
      expect(c.dayOf(ms), '2026-07-16');
      expect(LogicalClock(ny).dayOf(ms), '2026-07-15');
    });
    test('spring change: 23 hour day keeps its borders', () {
      // Paris moves 02:00 -> 03:00 on 29 March 2026.
      expect(c.endOf('2026-03-28') - c.startOf('2026-03-28'), 23 * 3600000);
      expect(c.dayOf(at(paris, 2026, 3, 29, 3, 59)), '2026-03-28');
      expect(c.dayOf(at(paris, 2026, 3, 29, 4)), '2026-03-29');
    });
    test('autumn change: 25 hour day keeps its borders', () {
      expect(c.endOf('2026-10-24') - c.startOf('2026-10-24'), 25 * 3600000);
      expect(c.dayOf(c.startOf('2026-10-25')), '2026-10-25');
      expect(c.dayOf(c.startOf('2026-10-25') - 1), '2026-10-24');
    });
    test('a skipped wall clock time still gives a valid instant', () {
      final ms = c.at('2026-03-29', 150);
      expect(c.minuteOf(ms), anyOf(210, 90));
    });
    test('times after midnight roll into the next calendar day', () => expect(c.at('2026-07-15', 1500), at(paris, 2026, 7, 16, 1)));
    test('every day of a year round trips in both zones', () {
      for (final loc in [paris, ny]) {
        final k = LogicalClock(loc);
        var d = '2026-01-01';
        for (var i = 0; i < 366; i++) {
          expect(k.dayOf(k.startOf(d)), d);
          expect(k.dayOf(k.endOf(d) - 1), d);
          d = Day.add(d, 1);
        }
      }
    });
  });

  group('Day', () {
    test('validity', () {
      expect(Day.isValid('2026-02-28'), isTrue);
      for (final bad in ['2026-02-30', '2026-13-01', '26-01-01', 'x', '2026-1-1']) {
        expect(Day.isValid(bad), isFalse, reason: bad);
      }
    });
    test('week start and range', () {
      expect(Day.weekStart('2026-07-19'), '2026-07-13');
      expect(Day.range('2026-02-27', '2026-03-01'), ['2026-02-27', '2026-02-28', '2026-03-01']);
    });
    test('duration text', () => expect([5, 60, 95].map(durationText), ['5m', '1h', '1h 35m']));
  });

  group('recurrence', () {
    String next(Recurrence r, String planned, [String? done]) => r.next(planned: planned, doneOn: done ?? planned);
    test('daily', () => expect(next(const Recurrence(RecurrenceKind.daily), '2026-12-31'), '2027-01-01'));
    test('late completion does not create a backlog', () {
      expect(next(const Recurrence(RecurrenceKind.daily), '2026-07-01', '2026-07-10'), '2026-07-11');
      expect(next(const Recurrence(RecurrenceKind.everyN, interval: 3), '2026-07-01', '2026-07-08'), '2026-07-10');
    });
    test('weekdays', () {
      const r = Recurrence(RecurrenceKind.weekdays, days: [1, 5]);
      expect(next(r, '2026-07-17'), '2026-07-20');
      expect(next(r, '2026-07-20'), '2026-07-24');
    });
    test('monthly on the 31st uses the last day of short months and returns to the 31st', () {
      const r = Recurrence(RecurrenceKind.monthly, monthDay: 31);
      expect(next(r, '2026-01-31'), '2026-02-28');
      expect(next(r, '2026-02-28'), '2026-03-31');
      expect(next(r, '2026-12-31'), '2027-01-31');
      expect(next(r, '2028-01-31'), '2028-02-29');
    });
    test(
      'completed early',
      () => expect(next(const Recurrence(RecurrenceKind.monthly, monthDay: 20), '2026-07-20', '2026-07-18'), '2026-08-20'),
    );
    test(
      'after completion',
      () => expect(next(const Recurrence(RecurrenceKind.afterDone, interval: 10), '2026-07-01', '2026-07-05'), '2026-07-15'),
    );
    test('across a clock change', () => expect(next(const Recurrence(RecurrenceKind.everyN, interval: 2), '2026-03-28'), '2026-03-30'));
    test('json round trip and bad input', () {
      for (final r in const [
        Recurrence(RecurrenceKind.daily),
        Recurrence(RecurrenceKind.weekdays, days: [2, 4]),
        Recurrence(RecurrenceKind.monthly, monthDay: 31),
        Recurrence(RecurrenceKind.everyN, interval: 9),
      ]) {
        expect(Recurrence.fromJson(r.toJson()), r);
      }
      expect(Recurrence.fromJson({'kind': 'weekdays', 'days': <int>[]}), isNull);
      expect(Recurrence.fromJson({'kind': 'nonsense'}), isNull);
      expect(Recurrence.fromJson({'kind': 'everyN', 'interval': 0})!.interval, 1);
    });
  });
}
