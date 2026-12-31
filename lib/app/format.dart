import 'package:intl/intl.dart';

import '../core/ui.dart';
import '../domain/entities/entities.dart';
import '../domain/tasks/recurrence.dart';
import '../domain/time/day.dart';

DateFormat _f(String skeleton) => DateFormat(skeleton, I18n.locale);
String dayLong(String d) => _f('EEEE d MMMM').format(Day.parse(d));
String dayShort(String d) => _f('EEE d MMM').format(Day.parse(d));
String dayMini(String d) => _f('d MMM').format(Day.parse(d));
String weekdayName(int iso) => _f('EEE').format(DateTime.utc(2024, 1, iso));
String weekdayLetter(int iso) => _f('EEEEE').format(DateTime.utc(2024, 1, iso));

/// Today, Tomorrow, Friday, 12 Mar.
String dayName(String d, String today) {
  final n = Day.diff(today, d);
  return switch (n) {
    0 => tr('Today'),
    1 => tr('Tomorrow'),
    -1 => tr('Yesterday'),
    > 1 && < 7 => _f('EEEE').format(Day.parse(d)),
    _ => dayMini(d),
  };
}

String span(int a, int b) => '${hhmm(a)} – ${hhmm(b)}';
String plain(num v) =>
    v == v.roundToDouble() ? NumberFormat.decimalPattern(I18n.locale).format(v.round()) : NumberFormat('#,##0.#', I18n.locale).format(v);

String recurrenceText(Map<String, Object?>? j) {
  final r = j == null ? null : Recurrence.fromJson(j);
  if (r == null) return tr('Does not repeat');
  return switch (r.kind) {
    RecurrenceKind.daily => tr('Every day'),
    RecurrenceKind.weekdays =>
      r.days.length == 5 && !r.days.contains(6) && !r.days.contains(7) ? tr('Weekdays') : r.days.map(weekdayName).join(', '),
    RecurrenceKind.monthly => tr('Every month'),
    RecurrenceKind.everyN => tr('{n, plural, one{Every day} other{Every # days}}', {'n': r.interval}),
    RecurrenceKind.afterDone => tr('{n, plural, one{# day after done} other{# days after done}}', {'n': r.interval}),
  };
}

String energyText(Energy e) => switch (e) {
  Energy.low => tr('Low energy'),
  Energy.medium => tr('Medium energy'),
  Energy.high => tr('High energy'),
};
String priorityText(int p) => [tr('No priority'), tr('Low priority'), tr('Medium priority'), tr('High priority')][p.clamp(0, 3)];

Color areaColor(BuildContext context, int i) {
  final c = context.c;
  return [c.area1, c.area2, c.area3, c.area4, c.area5, c.area6, c.area7, c.area8][(i - 1) % 8];
}

const iconMap = <String, IconData>{
  'briefcase': LucideIcons.briefcase,
  'heart': LucideIcons.heart,
  'book': LucideIcons.bookOpen,
  'house': LucideIcons.house,
  'dumbbell': LucideIcons.dumbbell,
  'droplet': LucideIcons.droplet,
  'sparkles': LucideIcons.sparkles,
  'users': LucideIcons.users,
  'brain': LucideIcons.brain,
  'leaf': LucideIcons.leaf,
  'music': LucideIcons.music,
  'palette': LucideIcons.palette,
  'moon': LucideIcons.moon,
  'sun': LucideIcons.sun,
  'footprints': LucideIcons.footprints,
  'pencil': LucideIcons.pencil,
  'graduation': LucideIcons.graduationCap,
  'wallet': LucideIcons.wallet,
  'utensils': LucideIcons.utensils,
  'smile': LucideIcons.smile,
  'phoneOff': LucideIcons.smartphone,
  'target': LucideIcons.target,
  'star': LucideIcons.star,
  'circle': LucideIcons.circle,
  'sprout': LucideIcons.sprout,
};

/// Icons of the tutorials.
const _lineIcons = <String, IconData>{
  'radar': LucideIcons.radar,
  'pencil': LucideIcons.pencil,
  'sunrise': LucideIcons.sunrise,
  'timer': LucideIcons.timer,
  'crown': LucideIcons.crown,
  'star': LucideIcons.star,
  'rocket': LucideIcons.rocket,
  'layers': LucideIcons.layers,
  'wind': LucideIcons.wind,
  'life-buoy': LucideIcons.lifeBuoy,
  'moon': LucideIcons.moon,
  'calendar-range': LucideIcons.calendarRange,
  'flag': LucideIcons.flag,
  'repeat-2': LucideIcons.repeat2,
  'list-ordered': LucideIcons.listOrdered,
  'bed': LucideIcons.bed,
  'smartphone': LucideIcons.smartphone,
  'book-open': LucideIcons.bookOpen,
  'dumbbell': LucideIcons.dumbbell,
  'briefcase': LucideIcons.briefcase,
  'satellite': LucideIcons.satellite,
  'notebook-pen': LucideIcons.notebookPen,
  'laptop': LucideIcons.laptop,
};
IconData lineIcon(String key) => _lineIcons[key] ?? LucideIcons.circle;

IconData iconOf(String key) => iconMap[key] ?? LucideIcons.circle;

/// 12,480 in the way of the language.
String grouped(num v) => NumberFormat.decimalPattern(I18n.locale).format(v);
