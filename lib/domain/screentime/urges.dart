import '../entities/entities.dart';

/// What was really behind wanting to scroll.
enum Feeling { bored, tired, stressed, lonely, need }

enum DayPart { morning, afternoon, evening, night }

DayPart partOf(int minute) => minute >= 300 && minute < 720
    ? DayPart.morning
    : minute >= 720 && minute < 1080
    ? DayPart.afternoon
    : minute >= 1080 && minute < 1380
    ? DayPart.evening
    : DayPart.night;

/// One week of urge checks. Says what happened and draws no conclusion about the person.
class UrgePattern {
  const UrgePattern(this.counts, this.total, this.closed, this.part);
  final Map<Feeling, int> counts;

  /// [closed] counts the times the app stayed closed.
  final int total, closed;

  /// The time of day with at least half of them, once there are enough to say so.
  final DayPart? part;
  static const enough = 3;

  Feeling? get top {
    if (total < enough) return null;
    final s = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return s.length > 1 && s[0].value == s[1].value ? null : s.first.key;
  }

  static UrgePattern of(List<Urge> list, int Function(int at) minuteOf) {
    final counts = <Feeling, int>{}, parts = <DayPart, int>{};
    var closed = 0;
    for (final u in list) {
      final f = Feeling.values.where((f) => f.name == u.feeling).firstOrNull;
      if (f == null) continue;
      counts[f] = (counts[f] ?? 0) + 1;
      if (!u.opened) closed++;
      final p = partOf(minuteOf(u.at) % 1440);
      parts[p] = (parts[p] ?? 0) + 1;
    }
    final total = counts.values.fold(0, (s, n) => s + n);
    final part = total < enough ? null : parts.entries.where((e) => e.value * 2 > total).firstOrNull?.key;
    return UrgePattern(counts, total, closed, part);
  }
}
