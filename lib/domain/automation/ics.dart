import 'package:timezone/timezone.dart' as tz;

import '../msg.dart';
import '../time/day.dart';

/// One appointment with a time, on the user's own clock.
class IcsEvent {
  const IcsEvent({required this.key, required this.title, required this.day, required this.startMin, required this.endMin});

  /// The same for every import of the same file, so a second import updates instead of doubling.
  final String key;
  final String title, day;

  /// Minutes from midnight of [day]. The end may pass 1440.
  final int startMin, endMin;
  Map<String, Object?> toJson() => {'key': key, 'title': title, 'day': day, 'startMin': startMin, 'endMin': endMin};
}

class IcsResult {
  const IcsResult(this.events, this.notes);
  final List<IcsEvent> events;
  final List<Msg> notes;
}

/// What goes into an exported calendar. [endMs] null means an all-day entry.
typedef IcsOut = ({String uid, String title, String day, int? startMs, int? endMs});

/// Reads and writes iCalendar files (RFC 5545), as far as a personal calendar needs it.
abstract final class Ics {
  static const maxEvents = 1000;

  // ---- writing --------------------------------------------------------------------------------

  static String write(Iterable<IcsOut> events, {required int now, String name = 'Apogee'}) {
    final out = StringBuffer();
    void line(String s) => out.write(_fold(s));
    line('BEGIN:VCALENDAR');
    line('VERSION:2.0');
    line('PRODID:-//Apogee//Mission Control//EN');
    line('CALSCALE:GREGORIAN');
    line('X-WR-CALNAME:${_escape(name)}');
    for (final e in events) {
      line('BEGIN:VEVENT');
      line('UID:${e.uid}@apogee.local');
      line('DTSTAMP:${_utc(now)}');
      if (e.startMs == null) {
        line('DTSTART;VALUE=DATE:${e.day.replaceAll('-', '')}');
        line('DTEND;VALUE=DATE:${Day.add(e.day, 1).replaceAll('-', '')}');
      } else {
        line('DTSTART:${_utc(e.startMs!)}');
        line('DTEND:${_utc(e.endMs!)}');
      }
      line('SUMMARY:${_escape(e.title)}');
      line('END:VEVENT');
    }
    line('END:VCALENDAR');
    return out.toString();
  }

  static String _utc(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}${two(d.month)}${two(d.day)}T${two(d.hour)}${two(d.minute)}${two(d.second)}Z';
  }

  static String _escape(String s) => s
      .replaceAll(r'\', r'\\')
      .replaceAll(';', r'\;')
      .replaceAll(',', r'\,')
      .replaceAll(RegExp(r'\r\n?|\n'), r'\n')
      .replaceAll(RegExp(r'[\x00-\x09\x0b-\x1f]'), ' ');

  /// Lines longer than 75 bytes continue on the next one, never inside a character.
  static String _fold(String s) {
    final out = StringBuffer();
    var bytes = 0;
    for (final r in s.runes) {
      final n = r < 0x80 ? 1 : (r < 0x800 ? 2 : (r < 0x10000 ? 3 : 4));
      if (bytes + n > 74) {
        out.write('\r\n ');
        bytes = 1;
      }
      out.writeCharCode(r);
      bytes += n;
    }
    out.write('\r\n');
    return out.toString();
  }

  // ---- reading --------------------------------------------------------------------------------

  /// Appointments between [from] and [to]. Everything that cannot be used is explained in the notes.
  static IcsResult read(String text, {required tz.Location home, required String from, required String to}) {
    final lines = text.replaceAll(RegExp(r'\r\n?'), '\n').replaceAll(RegExp(r'\n[ \t]'), '').split('\n');
    if (!lines.any((l) => l.trim().toUpperCase() == 'BEGIN:VCALENDAR')) {
      return const IcsResult([], [Msg('This is not a calendar file.')]);
    }
    final raw = <_Raw>[];
    _Raw? cur;
    var inner = 0;
    for (final l in lines) {
      final up = l.trim().toUpperCase();
      if (up == 'BEGIN:VEVENT') {
        cur = _Raw();
        inner = 0;
      } else if (up == 'END:VEVENT') {
        if (cur != null) raw.add(cur);
        cur = null;
      } else if (cur != null) {
        // Alarms inside an event have fields of the same name.
        if (up.startsWith('BEGIN:')) {
          inner++;
        } else if (up.startsWith('END:')) {
          inner--;
        } else if (inner == 0) {
          final p = _property(l);
          if (p != null) (cur.fields[p.name] ??= []).add(p);
        }
      }
    }

    var allDay = 0, broken = 0, simplified = 0, foreign = 0, outside = 0;
    final out = <String, IcsEvent>{};
    // A changed occurrence replaces the one the series would produce.
    final moved = <String>{
      for (final r in raw)
        if (r.first('RECURRENCE-ID') case final p?)
          if (_time(p, home)?.at case final t?) '${r.first('UID')?.value}@${t.millisecondsSinceEpoch}',
    };
    for (final r in raw) {
      if (r.first('STATUS')?.value.toUpperCase() == 'CANCELLED') continue;
      final s = r.first('DTSTART'), start = s == null ? null : _time(s, home);
      if (start == null) {
        broken++;
        continue;
      }
      if (start.dateOnly) {
        allDay++;
        continue;
      }
      if (start.unknownZone) foreign++;
      final e = r.first('DTEND'), end = e == null ? null : _time(e, home);
      final minutes = end != null && !end.dateOnly
          ? end.at.difference(start.at).inMinutes
          : _duration(r.first('DURATION')?.value ?? '') ?? 30;
      if (minutes <= 0) {
        broken++;
        continue;
      }
      final uid = r.first('UID')?.value ?? '${r.first('SUMMARY')?.value}-${start.at.millisecondsSinceEpoch}';
      final title = _unescape(r.first('SUMMARY')?.value ?? '').trim();
      final skip = {
        for (final x in r.fields['EXDATE'] ?? const <_Prop>[])
          for (final v in x.value.split(','))
            if (_time(_Prop(x.name, x.params, v), home)?.at case final t?) t.millisecondsSinceEpoch,
      };
      final rule = r.first('RRULE')?.value;
      final single = r.first('RECURRENCE-ID') != null;
      final starts = rule == null || single ? [start.at] : _expand(rule, start.at, from, to);
      if (starts == null) simplified++;
      var used = false;
      for (final t in starts ?? [start.at]) {
        if (!single && (skip.contains(t.millisecondsSinceEpoch) || moved.contains('$uid@${t.millisecondsSinceEpoch}'))) continue;
        final l = tz.TZDateTime.from(t, home), day = Day.ymd(l.year, l.month, l.day);
        if (day.compareTo(from) < 0 || day.compareTo(to) > 0) continue;
        used = true;
        final min = l.hour * 60 + l.minute, key = 'ics:$uid:${t.millisecondsSinceEpoch}';
        out[key] = IcsEvent(
          key: key.length > 300 ? 'ics:${_hash(uid)}:${t.millisecondsSinceEpoch}' : key,
          title: title.isEmpty ? '–' : (title.length > 200 ? title.substring(0, 200) : title),
          day: day,
          startMin: min,
          endMin: min + minutes > 2880 ? 2880 : min + minutes,
        );
        if (out.length >= maxEvents) break;
      }
      if (!used) outside++;
      if (out.length >= maxEvents) break;
    }
    final events = out.values.toList()..sort((a, b) => a.day == b.day ? a.startMin - b.startMin : a.day.compareTo(b.day));
    return IcsResult(events, [
      if (allDay > 0)
        Msg('{n, plural, one{# all-day entry has no time and is left out.} other{# all-day entries have no time and are left out.}}', {
          'n': allDay,
        }),
      if (outside > 0)
        Msg('{n, plural, one{# entry lies outside the time shown here.} other{# entries lie outside the time shown here.}}', {
          'n': outside,
        }),
      if (simplified > 0)
        Msg(
          '{n, plural, one{# entry repeats in an unusual way, only its first date is used.} other{# entries repeat in an unusual way, only their first dates are used.}}',
          {'n': simplified},
        ),
      if (foreign > 0)
        Msg(
          '{n, plural, one{# entry uses an unknown time zone and is read in yours.} other{# entries use an unknown time zone and are read in yours.}}',
          {'n': foreign},
        ),
      if (broken > 0) Msg('{n, plural, one{# entry could not be read.} other{# entries could not be read.}}', {'n': broken}),
      if (out.length >= maxEvents) const Msg('Only the first {n} entries are used.', {'n': maxEvents}),
    ]);
  }

  static _Prop? _property(String l) {
    // The first colon outside quotes ends the parameters.
    var quoted = false, at = -1;
    for (var i = 0; i < l.length; i++) {
      if (l[i] == '"') quoted = !quoted;
      if (l[i] == ':' && !quoted) {
        at = i;
        break;
      }
    }
    if (at <= 0) return null;
    final head = l.substring(0, at).split(';');
    return _Prop(head.first.trim().toUpperCase(), {
      for (final p in head.skip(1))
        if (p.contains('=')) p.split('=').first.toUpperCase(): p.substring(p.indexOf('=') + 1).replaceAll('"', ''),
    }, l.substring(at + 1).trim());
  }

  static String _unescape(String s) =>
      s.replaceAllMapped(RegExp(r'\\(.)'), (m) => m[1] == 'n' || m[1] == 'N' ? ' ' : m[1]!).replaceAll(RegExp(r'\s+'), ' ');

  static ({tz.TZDateTime at, bool dateOnly, bool unknownZone})? _time(_Prop p, tz.Location home) {
    final m = RegExp(r'^(\d{4})(\d{2})(\d{2})(?:T(\d{2})(\d{2})(\d{2})?(Z)?)?$').firstMatch(p.value.trim());
    if (m == null) return null;
    int g(int i) => int.parse(m[i] ?? '0');
    if (!Day.isValid('${m[1]}-${m[2]}-${m[3]}') || g(4) > 23 || g(5) > 59) return null;
    var zone = home, unknown = false;
    if (m[7] != null) {
      zone = tz.UTC;
    } else if (p.params['TZID'] case final id?) {
      try {
        zone = tz.getLocation(id.replaceFirst(RegExp('^/'), ''));
      } catch (_) {
        unknown = true;
      }
    }
    return (at: tz.TZDateTime(zone, g(1), g(2), g(3), g(4), g(5)), dateOnly: m[4] == null, unknownZone: unknown);
  }

  static int _hash(String s) => s.codeUnits.fold(0x811c9dc5, (h, c) => ((h ^ c) * 0x01000193) & 0xffffffff);

  static int? _duration(String s) {
    final m = RegExp(r'^\+?P(?:(\d+)W)?(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$').firstMatch(s);
    if (m == null) return null;
    int g(int i) => int.parse(m[i] ?? '0');
    return g(1) * 10080 + g(2) * 1440 + g(3) * 60 + g(4);
  }

  static const _days = {'MO': 1, 'TU': 2, 'WE': 3, 'TH': 4, 'FR': 5, 'SA': 6, 'SU': 7};

  /// Start times of a series up to [to], or null when the rule uses parts that are not supported.
  static List<tz.TZDateTime>? _expand(String rule, tz.TZDateTime start, String from, String to) {
    final p = {
      for (final x in rule.toUpperCase().split(';'))
        if (x.contains('=')) x.split('=').first: x.split('=').last,
    };
    const known = {'FREQ', 'INTERVAL', 'COUNT', 'UNTIL', 'BYDAY', 'BYMONTHDAY', 'WKST', 'BYMONTH'};
    if (p.keys.any((k) => !known.contains(k))) return null;
    final freq = p['FREQ'], every = int.tryParse(p['INTERVAL'] ?? '1') ?? 1, count = int.tryParse(p['COUNT'] ?? '');
    if (every < 1 || every > 1000) return null;
    final byDay = [
      for (final x in (p['BYDAY'] ?? '').split(','))
        if (RegExp(r'^([+-]?\d)?(MO|TU|WE|TH|FR|SA|SU)$').firstMatch(x) case final m?) (n: int.tryParse(m[1] ?? ''), day: _days[m[2]]!),
    ];
    if (p['BYDAY'] != null && byDay.length != p['BYDAY']!.split(',').length) return null;
    final monthDays = [for (final x in (p['BYMONTHDAY'] ?? '').split(',')) ?int.tryParse(x)];
    final first = Day.ymd(start.year, start.month, start.day);
    int? untilMs;
    if (p['UNTIL'] case final u?) {
      final t = _time(_Prop('UNTIL', const {}, u), start.location);
      if (t == null) return null;
      untilMs = t.at.millisecondsSinceEpoch + (t.dateOnly ? 86399999 : 0);
    }
    final last = Day.add(to, 1);
    final out = <tz.TZDateTime>[];
    var seen = 0;

    /// False once the series has ended.
    bool add(String day) {
      if (day.compareTo(first) < 0) return true;
      final d = Day.parse(day), t = tz.TZDateTime(start.location, d.year, d.month, d.day, start.hour, start.minute);
      if (day.compareTo(last) > 0 || (untilMs != null && t.millisecondsSinceEpoch > untilMs) || (count != null && seen >= count))
        return false;
      seen++;
      if (day.compareTo(Day.add(from, -1)) >= 0) out.add(t);
      return true;
    }

    List<String> inMonth(int y, int m) {
      final n = Day.daysInMonth(y, m);
      final days = <int>{};
      if (byDay.isNotEmpty) {
        for (final b in byDay) {
          final all = [
            for (var d = 1; d <= n; d++)
              if (Day.weekday(Day.ymd(y, m, d)) == b.day) d,
          ];
          if (b.n == null) {
            days.addAll(all);
          } else {
            final i = b.n! > 0 ? b.n! - 1 : all.length + b.n!;
            if (i >= 0 && i < all.length) days.add(all[i]);
          }
        }
      } else {
        for (final d in monthDays.isEmpty ? [start.day] : monthDays) {
          final x = d > 0 ? d : n + d + 1;
          if (x >= 1 && x <= n) days.add(x);
        }
      }
      return [for (final d in days.toList()..sort()) Day.ymd(y, m, d)];
    }

    switch (freq) {
      case 'DAILY' when monthDays.isEmpty && p['BYMONTH'] == null:
        final only = {for (final b in byDay) b.day};
        for (var d = first; ; d = Day.add(d, every)) {
          if (only.isNotEmpty && !only.contains(Day.weekday(d))) {
            if (d.compareTo(last) > 0) break;
            continue;
          }
          if (!add(d)) break;
        }
      case 'WEEKLY' when monthDays.isEmpty && p['BYMONTH'] == null && byDay.every((b) => b.n == null):
        final on = byDay.isEmpty ? [Day.weekday(first)] : (byDay.map((b) => b.day).toList()..sort());
        weeks:
        for (var w = Day.weekStart(first); ; w = Day.add(w, 7 * every)) {
          for (final d in on) {
            if (!add(Day.add(w, d - 1))) break weeks;
          }
        }
      case 'MONTHLY' when p['BYMONTH'] == null:
        months:
        for (var i = 0; i < 2400; i += every) {
          final y = start.year + (start.month - 1 + i) ~/ 12, m = (start.month - 1 + i) % 12 + 1;
          for (final d in inMonth(y, m)) {
            if (!add(d)) break months;
          }
          if (Day.ymd(y, m, 1).compareTo(last) > 0) break;
        }
      case 'YEARLY' when byDay.isEmpty || p['BYMONTH'] != null:
        final month = int.tryParse(p['BYMONTH'] ?? '${start.month}');
        if (month == null || month < 1 || month > 12) return null;
        years:
        for (var y = start.year; y < start.year + 200; y += every) {
          for (final d in inMonth(y, month)) {
            if (!add(d)) break years;
          }
          if (Day.ymd(y, 1, 1).compareTo(last) > 0) break;
        }
      default:
        return null;
    }
    return out;
  }
}

class _Prop {
  const _Prop(this.name, this.params, this.value);
  final String name, value;
  final Map<String, String> params;
}

class _Raw {
  final fields = <String, List<_Prop>>{};
  _Prop? first(String name) => fields[name]?.firstOrNull;
}
