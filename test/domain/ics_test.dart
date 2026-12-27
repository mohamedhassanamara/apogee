import 'package:apogee/domain/automation/ics.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  tzdata.initializeTimeZones();
  final paris = tz.getLocation('Europe/Paris');
  IcsResult read(String events, {String from = '2026-03-01', String to = '2026-06-30'}) =>
      Ics.read('BEGIN:VCALENDAR\r\n$events\r\nEND:VCALENDAR', home: paris, from: from, to: to);
  String event(String lines) => 'BEGIN:VEVENT\r\nUID:a\r\nSUMMARY:Meeting\r\n$lines\r\nEND:VEVENT';
  List<String> when(IcsResult r) => [for (final e in r.events) '${e.day} ${hhmm(e.startMin)}-${hhmm(e.endMin)}'];

  test('times in UTC, in a named zone and without a zone', () {
    expect(when(read(event('DTSTART:20260310T080000Z\r\nDTEND:20260310T090000Z'))), ['2026-03-10 09:00-10:00']);
    expect(when(read(event('DTSTART;TZID=America/New_York:20260310T090000\r\nDURATION:PT45M'))), ['2026-03-10 14:00-14:45']);
    expect(when(read(event('DTSTART:20260310T080000\r\nDTEND:20260310T083000'))), ['2026-03-10 08:00-08:30']);
    final odd = read(event('DTSTART;TZID="Customized Time Zone":20260310T080000\r\nDTEND;TZID="Customized Time Zone":20260310T090000'));
    expect(when(odd), ['2026-03-10 08:00-09:00']);
    expect(odd.notes.single.text, contains('unknown time zone'));
  });

  test('folded lines, escaped text and alarms with their own fields', () {
    final r = read(
      'BEGIN:VEVENT\r\nUID:b\r\nSUMMARY:Lunch\\, then a lo\r\n ng walk\\nhome\r\nDTSTART:20260310T110000Z\r\nDTEND:20260310T120000Z\r\n'
      'BEGIN:VALARM\r\nSUMMARY:Alarm\r\nTRIGGER:-PT10M\r\nEND:VALARM\r\nEND:VEVENT',
    );
    expect(r.events.single.title, 'Lunch, then a long walk home');
  });

  test('a weekly series keeps its wall clock time when the clocks change', () {
    final r = read(
      event(
        'DTSTART;TZID=Europe/Paris:20260323T090000\r\nDTEND;TZID=Europe/Paris:20260323T093000\r\nRRULE:FREQ=WEEKLY;BYDAY=MO,WE;COUNT=4',
      ),
    );
    expect(when(r), ['2026-03-23 09:00-09:30', '2026-03-25 09:00-09:30', '2026-03-30 09:00-09:30', '2026-04-01 09:00-09:30']);
  });

  test('exceptions and moved occurrences', () {
    final r = read(
      '${event('DTSTART:20260310T090000\r\nDTEND:20260310T100000\r\nRRULE:FREQ=DAILY;UNTIL=20260313T235959Z\r\nEXDATE:20260311T090000')}\r\n'
      '${event('RECURRENCE-ID:20260312T090000\r\nDTSTART:20260312T150000\r\nDTEND:20260312T160000')}',
    );
    expect(when(r), ['2026-03-10 09:00-10:00', '2026-03-12 15:00-16:00', '2026-03-13 09:00-10:00']);
  });

  test('monthly and yearly series', () {
    expect(when(read(event('DTSTART:20260310T090000\r\nDTEND:20260310T100000\r\nRRULE:FREQ=MONTHLY;BYDAY=2TU;COUNT=3'))), [
      '2026-03-10 09:00-10:00', '2026-04-14 09:00-10:00', '2026-05-12 09:00-10:00', //
    ]);
    expect(when(read(event('DTSTART:20260131T090000\r\nDTEND:20260131T100000\r\nRRULE:FREQ=MONTHLY'))), [
      '2026-03-31 09:00-10:00',
      '2026-05-31 09:00-10:00',
    ]);
    expect(when(read(event('DTSTART:20200405T090000\r\nDTEND:20200405T100000\r\nRRULE:FREQ=YEARLY'))), ['2026-04-05 09:00-10:00']);
  });

  test('what cannot be used is explained, never guessed', () {
    final r = read(
      [
        event('DTSTART;VALUE=DATE:20260310'),
        event('DTSTART:nonsense').replaceAll('UID:a', 'UID:c'),
        event('DTSTART:20200310T090000\r\nDTEND:20200310T100000').replaceAll('UID:a', 'UID:d'),
        event('STATUS:CANCELLED\r\nDTSTART:20260310T090000\r\nDTEND:20260310T100000').replaceAll('UID:a', 'UID:e'),
        event('DTSTART:20260310T090000\r\nDTEND:20260310T100000\r\nRRULE:FREQ=WEEKLY;BYSETPOS=1').replaceAll('UID:a', 'UID:f'),
      ].join('\r\n'),
    );
    expect(when(r), ['2026-03-10 09:00-10:00']);
    expect(r.notes, hasLength(4));
    expect(Ics.read('hello', home: paris, from: '2026-01-01', to: '2026-12-31').notes.single.text, 'This is not a calendar file.');
  });

  test('an endless series and a night shift stay inside their limits', () {
    final r = read(event('DTSTART:19990101T220000\r\nDURATION:P3D\r\nRRULE:FREQ=DAILY'), from: '2026-01-01', to: '2029-12-31');
    expect(r.events, hasLength(Ics.maxEvents));
    expect(r.events.first.day, '2026-01-01');
    expect(r.events.first.endMin, 2880);
  });

  test('a written file reads back the same, with long and odd titles', () {
    final at = LogicalClock(paris).at('2026-03-10', 540);
    final title = 'Žluťoučký; kůň, ${'long ' * 30}\\ end 🚀';
    final file = Ics.write([
      (uid: 'x', title: title, day: '2026-03-10', startMs: at, endMs: at + 3600000),
      (uid: 'y', title: 'Whole day', day: '2026-03-11', startMs: null, endMs: null),
    ], now: at);
    expect(
      file.split('\r\n').every((l) => l.runes.fold(0, (n, r) => n + (r < 0x80 ? 1 : (r < 0x800 ? 2 : (r < 0x10000 ? 3 : 4)))) <= 75),
      isTrue,
    );
    final back = Ics.read(file, home: paris, from: '2026-03-01', to: '2026-03-31');
    expect(back.events.single.title, title.replaceAll(RegExp(r'\s+'), ' '));
    expect(when(back), ['2026-03-10 09:00-10:00']);
  });
}
