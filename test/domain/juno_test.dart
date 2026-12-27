import 'package:apogee/domain/content/juno.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  JunoFacts facts(String day, {int minute = 600, int streak = 0}) =>
      JunoFacts(day: day, minute: minute, wake: 420, bed: 1380, streak: streak, openTasks: 3, openPriorities: 2);

  test('at least 120 different lines, every topic has some, all short', () {
    final all = junoLines.values.expand((l) => l).toList();
    expect(all.length, greaterThanOrEqualTo(120));
    expect(all.toSet().length, all.length);
    expect(junoLines.keys.toSet(), JunoTopic.values.toSet());
    expect(all.where((l) => l.length > 90), isEmpty);
  });

  test('no line comes back within seven days', () {
    var shown = <String, String>{};
    final seen = <String, String>{};
    for (var i = 0; i < 120; i++) {
      final day = Day.add('2026-07-01', i);
      for (final m in [500, 800, 1200, 1400]) {
        final s = Juno.say(facts(day, minute: m, streak: i), shown);
        if (s == null) continue;
        final last = seen[s.key];
        if (last != null && last != day) expect(Day.diff(last, day), greaterThanOrEqualTo(7), reason: s.key);
        seen[s.key] = day;
        shown = Juno.remember(shown, s.key, day);
      }
    }
    expect(shown.length, lessThan(60));
  });

  test('the sentence stays the same during one situation', () {
    final a = Juno.say(facts('2026-07-15'), {})!;
    expect(Juno.say(facts('2026-07-15', minute: 640), {a.key: '2026-07-15'})!.key, a.key);
  });

  test('sleep comes before everything but focus and a finished day', () {
    expect(facts('2026-07-15', minute: 1400).topics.first, JunoTopic.night);
  });
}
