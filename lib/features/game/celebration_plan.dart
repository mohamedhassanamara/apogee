import '../../core/i18n/tr.dart';
import '../../data/commands/commands.dart';

/// The big sequences, most important first.
enum Show { rank, goal, boss, level, day, module, dock }

class Celebration {
  const Celebration({this.show, this.title = '', this.args = const {}, this.lines = const []});

  /// Null when only small things happened: then a banner is enough.
  final Show? show;
  final String title;
  final Map<String, Object?> args;
  final List<String> lines;

  /// Belongs to the station, not to the person.
  static const _game = {'rankUp', 'divisionUp', 'bossDefeated', 'levelUp', 'moduleUp', 'questDone', 'achievement'};

  /// Everything that happened in one moment becomes one celebration. Quiet leaves out the station.
  static Celebration? of(List<GameEvent> all, {bool full = true}) {
    final events = full
        ? all
        : [
            for (final e in all)
              if (!_game.contains(e.kind)) e,
          ];
    final big = <(Show, String, Map<String, Object?>)>[], small = <String>[];
    final days = events.where((e) => e.kind == 'streak').lastOrNull?.data['days'] as int?;
    for (final e in events) {
      final a = e.data;
      String t(String k) => '${a[k]}';
      switch (e.kind) {
        case 'rankUp':
          big.add((Show.rank, tr('You are now {rank}', {'rank': tr(t('title'))}), a));
        case 'goalDone':
          big.add((Show.goal, tr('Goal reached: {title}', {'title': t('title')}), a));
        case 'bossDefeated':
          big.add((Show.boss, tr('{name} is gone', {'name': tr(t('title'), (a['args'] as Map?)?.cast<String, Object>() ?? const {})}), a));
        case 'levelUp':
          big.add((Show.level, tr('Level {n}', {'n': a['level']!}), a));
        case 'dayComplete':
          big.add((Show.day, tr('Today counts'), {...a, 'days': days ?? 1}));
        case 'moduleUp':
          big.add((Show.module, tr('{name}, level {n}', {'name': tr(t('title')), 'n': a['level']!}), a));
        case 'divisionUp':
          small.add(tr('{rank}, division {n}', {'rank': tr(t('title')), 'n': a['division']!}));
        case 'questDone':
          small.add(tr('Quest done: {title}', {'title': tr(t('title'), (a['args'] as Map?)?.cast<String, Object>() ?? const {})}));
        case 'achievement':
          small.add(tr('Achievement: {title}', {'title': tr(t('title'))}));
        case 'milestone':
          small.add(tr('Milestone: {title}', {'title': t('title')}));
        case 'goalReached':
          small.add(tr('Target met: {title}', {'title': t('title')}));
        case 'bookDone':
          small.add(tr('Finished: {title}', {'title': t('title')}));
        case 'shieldEarned':
          small.add(tr('You earned a shield. It covers one missed day.'));
        case 'shieldUsed':
          small.add(tr('A shield covered your day off. {n, plural, one{# day} other{# days}} and counting.', {'n': a['days']!}));
        case 'comeback':
          small.add(tr('Comeback complete. Your streak is at {n, plural, one{# day} other{# days}}.', {'n': a['days']!}));
      }
    }
    if (big.isEmpty && small.isEmpty) return null;
    big.sort((a, b) => a.$1.index.compareTo(b.$1.index));
    final lines = [for (final b in big.skip(1)) b.$2, ...small];
    final shown = lines.length <= 4
        ? lines
        : [
            ...lines.take(3),
            tr('{n, plural, one{and # more} other{and # more}}', {'n': lines.length - 3}),
          ];
    return big.isEmpty ? Celebration(lines: shown) : Celebration(show: big.first.$1, title: big.first.$2, args: big.first.$3, lines: shown);
  }
}
