import 'package:apogee/domain/content/introduction.dart';
import 'package:apogee/domain/content/templates.dart';
import 'package:apogee/domain/insights/facts.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String d(int i) => Day.add('2026-01-01', i);
  Map<String, double> days(int n, double Function(int) f) => {for (var i = 0; i < n; i++) d(i): f(i)};

  test('a clear difference becomes a fact with its sample, a small one does not', () {
    final f = factsFrom({
      'sleep': days(20, (i) => i < 10 ? 7.5 : 6),
      'priorities': days(20, (i) => i < 10 ? 2 : 1),
      'focus': days(20, (i) => i < 10 ? 52 : 50),
    }, sleepHours: 7);
    expect(f.single.measure, 'priorities');
    expect((f.single.c.ratio, f.single.c.withDays, f.single.c.withoutDays), (2, 10, 10));
  });
  test('needs 14 days and 5 on each side', () {
    for (final (n, good) in [(13, 6), (20, 4)]) {
      expect(
        factsFrom({'sleep': days(n, (i) => i < good ? 8 : 5), 'priorities': days(n, (i) => i < good ? 3 : 1)}, sleepHours: 7),
        isEmpty,
      );
    }
  });
  test('morning energy is never explained by what came after it', () {
    final f = factsFrom({'movement': days(20, (i) => i.isEven ? 30 : 0), 'energy': days(20, (i) => i.isEven ? 5 : 2)}, sleepHours: 7);
    expect(f, isEmpty);
  });
  test('the strongest fact comes first, whatever its direction', () {
    final f = factsFrom({
      'reading': days(20, (i) => i.isEven ? 20 : 0),
      'priorities': days(20, (i) => i.isEven ? 3 : 2),
      'focus': days(20, (i) => i.isEven ? 10 : 100),
    }, sleepHours: 7);
    expect([for (final x in f) x.measure], ['focus', 'priorities']);
  });
  test('every introduction arrives within ten days, and every intent leads to real habits', () {
    expect(introductions.every((i) => i.day <= 10), isTrue);
    expect(introductions.map((i) => i.key).toSet(), hasLength(introductions.length));
    for (final i in intents) {
      for (final h in i.habits) {
        expect(habitTemplate(h).title.text, isNotEmpty);
      }
    }
    final sport = introductions.firstWhere((i) => i.key == 'sport');
    expect(sport.open(dayNumber: 1, everything: false, chosen: const []), isFalse);
    expect(sport.open(dayNumber: 1, everything: false, chosen: const ['sport']), isTrue);
    expect(sport.open(dayNumber: 4, everything: false, chosen: const []), isTrue);
  });
}
