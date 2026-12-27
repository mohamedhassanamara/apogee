import 'package:apogee/domain/tasks/capture_parser.dart';
import 'package:apogee/domain/tasks/recurrence.dart';
import 'package:flutter_test/flutter_test.dart';

/// Expected result: title, then only the fields that should be present.
typedef Want = ({
  String title,
  String? day,
  String? due,
  int? time,
  int? dur,
  int? prio,
  List<String>? tags,
  String? energy,
  Recurrence? rec,
});
Want w(String title, {String? day, String? due, int? time, int? dur, int? prio, List<String>? tags, String? energy, Recurrence? rec}) =>
    (title: title, day: day, due: due, time: time, dur: dur, prio: prio, tags: tags, energy: energy, rec: rec);

void main() {
  // A Wednesday.
  const today = '2026-07-15';
  const wk = RecurrenceKind.weekdays;
  final cases = <String, Want>{
    'Send report tomorrow 3pm 45m #work !high': w('Send report', day: '2026-07-16', time: 900, dur: 45, tags: ['work'], prio: 3),
    'Buy milk': w('Buy milk'),
    'Buy milk today': w('Buy milk', day: today),
    'Call Sam tonight': w('Call Sam', day: today),
    'Call Sam tmr': w('Call Sam', day: '2026-07-16'),
    'Pay rent day after tomorrow': w('Pay rent', day: '2026-07-17'),
    'Plan trip in 3 days': w('Plan trip', day: '2026-07-18'),
    'Plan trip in 2 weeks': w('Plan trip', day: '2026-07-29'),
    'Plan trip in a month': w('Plan trip', day: '2026-08-15'),
    'Dentist friday': w('Dentist', day: '2026-07-17'),
    'Dentist on Friday at 9': w('Dentist', day: '2026-07-17', time: 540),
    'Dentist next friday': w('Dentist', day: '2026-07-24'),
    'Dentist next monday': w('Dentist', day: '2026-07-20'),
    'Dentist wednesday': w('Dentist', day: '2026-07-22'),
    'Plan sprint next week': w('Plan sprint', day: '2026-07-20'),
    'Essay by friday': w('Essay', due: '2026-07-17'),
    'Essay due tomorrow': w('Essay', due: '2026-07-16'),
    'Essay before 20 july': w('Essay', due: '2026-07-20'),
    'Essay tomorrow due friday': w('Essay', day: '2026-07-16', due: '2026-07-17'),
    'Taxes 12 march': w('Taxes', day: '2027-03-12'),
    'Taxes march 12': w('Taxes', day: '2027-03-12'),
    'Taxes on the 3rd of august': w('Taxes', day: '2026-08-03'),
    'Taxes aug 3rd, 2027': w('Taxes', day: '2027-08-03'),
    'Taxes 2026-09-01': w('Taxes', day: '2026-09-01'),
    'Taxes by 2026-09-01': w('Taxes', due: '2026-09-01'),
    'Taxes 31 february': w('Taxes 31 february'),
    'Standup 9:15': w('Standup', time: 555),
    'Standup at 09:15': w('Standup', time: 555),
    'Standup 9:15pm': w('Standup', time: 1275),
    'Dinner 7pm': w('Dinner', time: 1140),
    'Dinner 7 pm 90min': w('Dinner', time: 1140, dur: 90),
    'Lunch at noon': w('Lunch', time: 720),
    'Early run 12am': w('Early run', time: 0),
    'Lunch 12pm': w('Lunch', time: 720),
    'Pick up kids at 5': w('Pick up kids', time: 1020),
    'Pick up kids @ 8': w('Pick up kids', time: 480),
    'Workshop 14h30': w('Workshop', time: 870),
    'Meet Ana 3-4pm': w('Meet Ana', time: 900, dur: 60),
    'Meet Ana 11-1pm': w('Meet Ana', time: 660, dur: 120),
    'Meet Ana 10:00-11:30': w('Meet Ana', time: 600, dur: 90),
    'Meet Ana from 9am to 10:15am': w('Meet Ana', time: 540, dur: 75),
    'Read pages 3-5': w('Read pages 3-5'),
    'Write intro 1h': w('Write intro', dur: 60),
    'Write intro 1h30': w('Write intro', dur: 90),
    'Write intro 1h 30m': w('Write intro', dur: 90),
    'Write intro 1.5h': w('Write intro', dur: 90),
    'Write intro for 2 hours': w('Write intro', dur: 120),
    'Write intro 25 min': w('Write intro', dur: 25),
    'Write intro half an hour': w('Write intro', dur: 30),
    'Write intro for an hour': w('Write intro', dur: 60),
    'Run 5k': w('Run 5k'),
    'Run 5k in 30m': w('Run 5k in', dur: 30),
    'Fix bug !!!': w('Fix bug', prio: 3),
    'Fix bug !!': w('Fix bug', prio: 2),
    'Fix bug !1': w('Fix bug', prio: 3),
    'Fix bug !low': w('Fix bug', prio: 1),
    'Fix it now!': w('Fix it now!'),
    'Notes #home #errands': w('Notes', tags: ['home', 'errands']),
    'Notes #café': w('Notes', tags: ['café']),
    'Review C# code': w('Review C# code'),
    'Clean desk ~low': w('Clean desk', energy: 'low'),
    'Clean desk low energy': w('Clean desk', energy: 'low'),
    'Water plants every day': w('Water plants', rec: const Recurrence(RecurrenceKind.daily)),
    'Water plants daily at 8:00': w('Water plants', time: 480, rec: const Recurrence(RecurrenceKind.daily)),
    'Standup every weekday 9:30': w('Standup', time: 570, rec: const Recurrence(wk, days: [1, 2, 3, 4, 5])),
    'Long run every weekend': w('Long run', rec: const Recurrence(wk, days: [6, 7])),
    'Bins every monday': w('Bins', rec: const Recurrence(wk, days: [1])),
    'Gym every mon, wed and fri 6pm': w('Gym', time: 1080, rec: const Recurrence(wk, days: [1, 3, 5])),
    'Water plants every 3 days': w('Water plants', rec: const Recurrence(RecurrenceKind.everyN, interval: 3)),
    'Water plants every other day': w('Water plants', rec: const Recurrence(RecurrenceKind.everyN, interval: 2)),
    'Review budget every 2 weeks': w('Review budget', rec: const Recurrence(RecurrenceKind.everyN, interval: 14)),
    'Pay rent every month on the 1st': w('Pay rent', rec: const Recurrence(RecurrenceKind.monthly, monthDay: 1)),
    'Pay rent monthly': w('Pay rent', rec: const Recurrence(RecurrenceKind.monthly, monthDay: 15)),
    'Haircut every 30 days after done': w('Haircut', rec: const Recurrence(RecurrenceKind.afterDone, interval: 30)),
    'Watch "Friday the 13th" tomorrow': w('Watch Friday the 13th', day: '2026-07-16'),
    'We sat down with May': w('We sat down with May'),
    'Sun cream for the trip': w('Sun cream for the trip'),
    'Party on sat': w('Party', day: '2026-07-18'),
    'Party sun 4pm': w('Party', day: '2026-07-19', time: 960),
    'Check http://x.com/12:30/a': w('Check http://x.com/12:30/a'),
    'Mail tomorrow, 15:00': w('Mail', day: '2026-07-16', time: 900),
    'tomorrow': w('', day: '2026-07-16'),
    'Édouard: rappeler demain': w('Édouard: rappeler demain'),
  };

  final parser = CaptureParser(today: today);
  cases.forEach((input, want) {
    test(input, () {
      final c = parser.parse(input);
      expect(
        (
          title: c.title,
          day: c.day,
          due: c.due,
          time: c.timeMin,
          dur: c.durationMin,
          prio: c.priority,
          energy: c.energy,
          rec: c.recurrence,
        ),
        (
          title: want.title,
          day: want.day,
          due: want.due,
          time: want.time,
          dur: want.dur,
          prio: want.prio,
          energy: want.energy,
          rec: want.rec,
        ),
      );
      expect(c.tags, want.tags ?? isEmpty);
    });
  });

  test('a removed chip goes back into the title', () {
    const s = 'Read Monday 20m';
    final first = parser.parse(s);
    expect(first.title, 'Read');
    final day = first.parts.firstWhere((p) => p.kind == PartKind.day);
    final second = parser.parse(s, ignore: {day.start});
    expect((second.title, second.day, second.durationMin), ('Read Monday', null, 20));
  });

  test('end of month: in a month from 31 January', () {
    expect(CaptureParser(today: '2026-01-31').parse('Pay in 1 month').day, '2026-02-28');
  });

  test('never throws on odd input', () {
    for (final s in [
      '',
      ' ',
      '!!!!',
      '#',
      '99:99',
      'every 0 days',
      '"unclosed tomorrow',
      '~',
      '0m',
      'every month on the 45',
      '🚀 24h 25h 999m',
      '13pm-14pm',
    ]) {
      parser.parse(s);
    }
  });
}
