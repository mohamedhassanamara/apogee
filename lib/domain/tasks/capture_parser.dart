import '../time/day.dart';
import 'recurrence.dart';

enum PartKind { day, due, time, duration, priority, tag, energy, recurrence }

/// One recognised piece of a captured line, shown as an editable chip.
class CapturePart {
  const CapturePart(this.kind, this.start, this.end, this.value);
  final PartKind kind;
  final int start, end;
  final Object value;
  Map<String, Object?> toJson() => {
    'kind': kind.name,
    'start': start,
    'end': end,
    'value': value is Recurrence ? (value as Recurrence).toJson() : value,
  };
}

class Capture {
  Capture(this.source, this.parts, this.title);
  final String source;
  final List<CapturePart> parts;
  final String title;

  T? _of<T>(PartKind k) => parts.where((p) => p.kind == k).map((p) => p.value as T).firstOrNull;
  String? get day => _of(PartKind.day);
  String? get due => _of(PartKind.due);
  int? get timeMin => _of(PartKind.time);
  int? get durationMin => _of(PartKind.duration);
  int? get priority => _of(PartKind.priority);
  String? get energy => _of(PartKind.energy);
  Recurrence? get recurrence => _of(PartKind.recurrence);
  List<String> get tags => [
    for (final p in parts)
      if (p.kind == PartKind.tag) p.value as String,
  ];
}

/// Reads `Send report tomorrow 3pm 45m #work !high` on the device, without any network or model.
///
/// "Quoted text" is never interpreted. Each single-value kind is taken once; the first match wins.
/// [ignore] holds start offsets of parts the user removed, which then stay in the title.
class CaptureParser {
  CaptureParser({required this.today});
  final String today;

  static const _wd = {
    'monday': 1, 'mon': 1, 'tuesday': 2, 'tue': 2, 'tues': 2, 'wednesday': 3, 'wed': 3, 'thursday': 4, 'thu': 4, 'thur': 4, 'thurs': 4, //
    'friday': 5, 'fri': 5, 'saturday': 6, 'sat': 6, 'sunday': 7, 'sun': 7,
  };
  static const _mo = {
    'january': 1, 'jan': 1, 'february': 2, 'feb': 2, 'march': 3, 'mar': 3, 'april': 4, 'apr': 4, 'may': 5, 'june': 6, 'jun': 6, //
    'july': 7, 'jul': 7, 'august': 8, 'aug': 8, 'september': 9, 'sept': 9, 'sep': 9, 'october': 10, 'oct': 10, 'november': 11, 'nov': 11,
    'december': 12, 'dec': 12,
  };
  static final _w = '(?:${_wd.keys.join('|')})';
  static final _m = '(?:${_mo.keys.join('|')})';
  static const _b = r'(?<![\w#!~/:.-])', _e = r'(?![\w:/-]|\.\d)';

  static RegExp _r(String p) => RegExp('$_b(?:$p)$_e', caseSensitive: false);

  static final _afterDone = _r(r'every (\d{1,3}) (days?|weeks?) after (?:done|completion|completing|finishing)');
  static final _everyN = _r(r'every (?:(\d{1,3})|other) (days?|weeks?)');
  static final _daily = _r(r'every ?day|daily');
  static final _weekdays = _r(r'every weekday|(?:on )?weekdays');
  static final _weekends = _r(r'every weekend|(?:on )?weekends');
  static final _everyWd = _r('(?:every|each) ($_w(?:(?:,| and|,? &)? ?$_w)*)');
  static final _monthlyOn = _r(r'(?:every month|monthly)(?: on)?(?: the)? (\d{1,2})(?:st|nd|rd|th)?');
  static final _monthly = _r(r'every month|monthly');
  static final _weekly = _r(r'every week|weekly');

  static final _iso = _r(r'(?:(by|due|on|before) )?(\d{4})-(\d{2})-(\d{2})');
  static final _dayMonth = _r('(?:(by|due|on|before) )?(?:the )?(\\d{1,2})(?:st|nd|rd|th)?(?: of)? ($_m)(?:,? (\\d{4}))?');
  static final _monthDay = _r('(?:(by|due|on|before) )?($_m) (\\d{1,2})(?:st|nd|rd|th)?(?:,? (\\d{4}))?');
  static final _rel = _r(r'(?:(by|due|on|before) )?(today|tonight|tomorrow|tmrw?|day after tomorrow)');
  static final _inN = _r(r'in (\d{1,3}|a|one|two|three) (days?|weeks?|months?)');
  static final _nextWd = _r('(?:(by|due|on|before) )?(next|this) ($_w)');
  static final _nextWeek = _r(r'(?:(by|due) )?next week');
  static final _plainWd = _r('(?:(by|due|on|before) )?($_w)');

  static final _range = _r(r'(?:from )?(\d{1,2})(?::([0-5]\d))? ?(am|pm)? ?(?:-|–|to) ?(\d{1,2})(?::([0-5]\d))? ?(am|pm)?');
  static final _clock = _r(r'(?:at |@ ?)?([01]?\d|2[0-3])[:h]([0-5]\d) ?(am|pm)?');
  static final _ampm = _r(r'(?:at |@ ?)?(1[0-2]|0?[1-9]) ?(am|pm)');
  static final _atHour = _r(r'(?:at|@) ?([01]?\d|2[0-3])');
  static final _named = _r(r'(?:at )?(noon|midday)');

  static final _hm = _r(r'(?:for )?(\d{1,2}) ?(?:h|hr|hrs|hours?) ?([0-5]?\d) ?(?:m|min|mins|minutes?)?');
  static final _hours = _r(r'(?:for )?(\d{1,2}(?:\.\d{1,2})?) ?(?:h|hr|hrs|hours?)');
  static final _halfHour = _r(r'(?:for )?half an hour');
  static final _anHour = _r(r'for an hour');
  static final _mins = _r(r'(?:for )?(\d{1,3}) ?(?:m|min|mins|minutes?)');

  static final _prio = RegExp(r'(?<![\w!])(?:!(high|medium|med|low|1|2|3|h|m|l)|(!{1,3}))(?![\w!])', caseSensitive: false);
  static final _tag = RegExp(r'(?<![\w#&])#([\p{L}\p{N}_][\p{L}\p{N}_/-]*)', unicode: true);
  static final _energy = _r(r'(low|medium|high) energy');
  static final _energyShort = RegExp(r'(?<![\w~])~(low|medium|med|high)(?!\w)', caseSensitive: false);
  static final _quoted = RegExp('"[^"]*"|“[^”]*”');

  Capture parse(String source, {Set<int> ignore = const {}}) {
    final taken = <(int, int)>[for (final q in _quoted.allMatches(source)) (q.start, q.end)];
    final parts = <CapturePart>[];
    bool free(int s, int e) => taken.every((t) => e <= t.$1 || s >= t.$2);
    bool has(PartKind k) => parts.any((p) => p.kind == k);

    void find(RegExp re, Object? Function(RegExpMatch) read, PartKind kind, {bool many = false, PartKind Function(RegExpMatch)? kindOf}) {
      for (final m in re.allMatches(source)) {
        if (!free(m.start, m.end) || ignore.contains(m.start)) continue;
        final k = kindOf?.call(m) ?? kind;
        if (!many && has(k)) continue;
        final v = read(m);
        if (v == null) continue;
        parts.add(CapturePart(k, m.start, m.end, v));
        taken.add((m.start, m.end));
        if (!many && kindOf == null) return;
      }
    }

    find(_tag, (m) => m[1], PartKind.tag, many: true);
    find(_prio, (m) {
      final word = m[1]?.toLowerCase();
      if (word == null) return m[2]!.length;
      return switch (word) {
        'high' || '1' || 'h' => 3,
        'medium' || 'med' || '2' || 'm' => 2,
        _ => 1,
      };
    }, PartKind.priority);
    String en(String s) => s.toLowerCase() == 'med' ? 'medium' : s.toLowerCase();
    find(_energyShort, (m) => en(m[1]!), PartKind.energy);
    find(_energy, (m) => en(m[1]!), PartKind.energy);

    const rec = PartKind.recurrence;
    int unit(String n, String u) => int.parse(n) * (u.toLowerCase().startsWith('w') ? 7 : 1);
    Recurrence? every(int n, RecurrenceKind k) => n < 1 || n > 365 ? null : Recurrence(k, interval: n);
    if (!has(rec)) find(_afterDone, (m) => every(unit(m[1]!, m[2]!), RecurrenceKind.afterDone), rec);
    if (!has(rec)) find(_everyN, (m) => every(unit(m[1] ?? '2', m[2]!), RecurrenceKind.everyN), rec);
    if (!has(rec)) find(_weekdays, (_) => const Recurrence(RecurrenceKind.weekdays, days: [1, 2, 3, 4, 5]), rec);
    if (!has(rec)) find(_weekends, (_) => const Recurrence(RecurrenceKind.weekdays, days: [6, 7]), rec);
    if (!has(rec)) {
      find(_everyWd, (m) {
        final days = RegExp(_w, caseSensitive: false).allMatches(m[1]!).map((d) => _wd[d[0]!.toLowerCase()]!).toSet().toList()..sort();
        return Recurrence(RecurrenceKind.weekdays, days: days);
      }, rec);
    }
    if (!has(rec)) find(_daily, (_) => const Recurrence(RecurrenceKind.daily), rec);
    if (!has(rec)) {
      find(_monthlyOn, (m) {
        final d = int.parse(m[1]!);
        return d < 1 || d > 31 ? null : Recurrence(RecurrenceKind.monthly, monthDay: d);
      }, rec);
    }
    if (!has(rec)) find(_monthly, (_) => Recurrence(RecurrenceKind.monthly, monthDay: Day.parse(today).day), rec);
    if (!has(rec)) find(_weekly, (_) => const Recurrence(RecurrenceKind.everyN, interval: 7), rec);

    PartKind when(RegExpMatch m) => const {'by', 'due', 'before'}.contains(m[1]?.toLowerCase()) ? PartKind.due : PartKind.day;
    String? date(int? y, int m, int d) {
      final now = Day.parse(today);
      final year = y ?? now.year;
      if (m < 1 || m > 12 || d < 1 || d > Day.daysInMonth(year, m)) return null;
      final v = Day.ymd(year, m, d);
      return y == null && v.compareTo(today) < 0 && d <= Day.daysInMonth(year + 1, m) ? Day.ymd(year + 1, m, d) : v;
    }

    String weekday(int wd, {bool next = false}) {
      var delta = (wd - Day.weekday(today)) % 7;
      if (delta == 0) delta = 7;
      final d = Day.add(today, delta);
      // "next friday" means the one in the following calendar week.
      return next && Day.weekStart(d) == Day.weekStart(today) ? Day.add(d, 7) : d;
    }

    find(_iso, (m) => date(int.parse(m[2]!), int.parse(m[3]!), int.parse(m[4]!)), PartKind.day, kindOf: when);
    find(_dayMonth, (m) => date(int.tryParse(m[4] ?? ''), _mo[m[3]!.toLowerCase()]!, int.parse(m[2]!)), PartKind.day, kindOf: when);
    find(_monthDay, (m) => date(int.tryParse(m[4] ?? ''), _mo[m[2]!.toLowerCase()]!, int.parse(m[3]!)), PartKind.day, kindOf: when);
    find(
      _rel,
      (m) => switch (m[2]!.toLowerCase()) {
        'today' || 'tonight' => today,
        'day after tomorrow' => Day.add(today, 2),
        _ => Day.add(today, 1),
      },
      PartKind.day,
      kindOf: when,
    );
    if (!has(PartKind.day)) {
      find(_inN, (m) {
        final n = switch (m[1]!.toLowerCase()) {
          'a' || 'one' => 1,
          'two' => 2,
          'three' => 3,
          final s => int.parse(s),
        };
        final u = m[2]!.toLowerCase();
        if (u.startsWith('month')) {
          final d = Day.parse(today);
          final first = DateTime.utc(d.year, d.month + n);
          final last = Day.daysInMonth(first.year, first.month);
          return Day.ymd(first.year, first.month, d.day > last ? last : d.day);
        }
        return Day.add(today, u.startsWith('w') ? n * 7 : n);
      }, PartKind.day);
    }
    find(_nextWd, (m) => weekday(_wd[m[3]!.toLowerCase()]!, next: m[2]!.toLowerCase() == 'next'), PartKind.day, kindOf: when);
    find(_nextWeek, (_) => Day.add(Day.weekStart(today), 7), PartKind.day, kindOf: when);
    find(
      _plainWd,
      (m) {
        final word = m[2]!.toLowerCase();
        // "sat" and "sun" are ordinary words too: they need a lead-in or a neutral neighbour.
        if ((word == 'sat' || word == 'sun') && m[1] == null) {
          final after = source.substring(m.end).trimLeft();
          if (m.start == 0 || (after.isNotEmpty && RegExp(r'^[a-z]', caseSensitive: false).hasMatch(after))) return null;
        }
        return weekday(_wd[word]!);
      },
      PartKind.day,
      kindOf: when,
    );

    int? clock(int h, int min, String? half) {
      if (half != null) {
        if (h < 1 || h > 12) return null;
        return (h % 12 + (half.toLowerCase() == 'pm' ? 12 : 0)) * 60 + min;
      }
      return h > 23 ? null : h * 60 + min;
    }

    for (final m in _range.allMatches(source)) {
      if (has(PartKind.time) || !free(m.start, m.end) || ignore.contains(m.start)) continue;
      // Bare "3-5" is not a time. Minutes or am/pm must be present somewhere.
      if (m[2] == null && m[3] == null && m[5] == null && m[6] == null) continue;
      final endHalf = m[6], startHalf = m[3] ?? endHalf;
      final a = clock(int.parse(m[1]!), int.parse(m[2] ?? '0'), startHalf), b = clock(int.parse(m[4]!), int.parse(m[5] ?? '0'), endHalf);
      if (a == null || b == null) continue;
      final start = m[3] == null && a > b && a >= 720 ? a - 720 : a;
      if (b <= start) continue;
      parts
        ..add(CapturePart(PartKind.time, m.start, m.end, start))
        ..add(CapturePart(PartKind.duration, m.start, m.end, b - start));
      taken.add((m.start, m.end));
    }
    if (!has(PartKind.time)) find(_ampm, (m) => clock(int.parse(m[1]!), 0, m[2]), PartKind.time);
    if (!has(PartKind.time)) {
      find(_clock, (m) {
        // "1h30" is a duration, "14h30" or "at 9h30" is a time.
        final written = m[0]!.toLowerCase();
        if (written.contains('h') && !written.startsWith('at') && int.parse(m[1]!) < 7) return null;
        return clock(int.parse(m[1]!), int.parse(m[2]!), m[3]);
      }, PartKind.time);
    }
    if (!has(PartKind.time)) find(_named, (_) => 720, PartKind.time);
    if (!has(PartKind.time)) {
      find(_atHour, (m) {
        final h = int.parse(m[1]!);
        return (h >= 1 && h <= 6 ? h + 12 : h) * 60;
      }, PartKind.time);
    }

    const dur = PartKind.duration;
    int? sane(int m) => m > 0 && m <= 960 ? m : null;
    if (!has(dur)) find(_hm, (m) => sane(int.parse(m[1]!) * 60 + int.parse(m[2]!)), dur);
    if (!has(dur)) find(_hours, (m) => sane((double.parse(m[1]!) * 60).round()), dur);
    if (!has(dur)) find(_mins, (m) => sane(int.parse(m[1]!)), dur);
    if (!has(dur)) find(_halfHour, (_) => 30, dur);
    if (!has(dur)) find(_anHour, (_) => 60, dur);

    parts.sort((a, b) => a.start.compareTo(b.start));
    return Capture(source, parts, _title(source, parts));
  }

  static String _title(String s, List<CapturePart> parts) {
    final b = StringBuffer();
    var at = 0;
    for (final p in parts) {
      if (p.start < at) continue;
      b.write('${s.substring(at, p.start)} ');
      at = p.end;
    }
    b.write(s.substring(at));
    return b
        .toString()
        .replaceAll(RegExp('["“”]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAllMapped(RegExp(r' ([,.;])'), (m) => m[1]!)
        .replaceAll(RegExp(r'^[\s,;-]+|[\s,;-]+$'), '')
        .trim();
  }
}
