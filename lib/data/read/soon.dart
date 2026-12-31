import '../../domain/content/tools.dart';
import '../../domain/entities/entities.dart';
import '../../domain/msg.dart';
import '../../domain/time/day.dart';
import 'views.dart';

/// One small line on Today. A tool never gets more than this.
class SoonItem {
  const SoonItem(this.icon, this.title, this.detail, this.path, {this.at, this.tool});
  final String icon, path;
  final Msg title;
  final Msg? detail;

  /// Minute of the day it is about, null for something that is open all day.
  final int? at;
  final ToolKey? tool;
}

Msg _plain(String s) => Msg('{title}', {'title': s});

/// Everything that is due soon, the most urgent first. Tools that are off say nothing.
List<SoonItem> soonItems({
  required DayPlan plan,
  required int minute,
  required Set<ToolKey> on,
  required Set<String> doneRoutines,
  String? currentTaskId,
  List<Habit> habitsLeft = const [],
  int habitsAll = 0,
  bool nightLogged = true,
  List<({String id, String name, int left})> limits = const [],
  Book? book,
  bool readToday = false,
  int workoutsLeft = 0,
  WorkSession? working,
  String? workingSince,
  bool reminderIgnored = false,
}) {
  const ahead = 90;
  final out = <SoonItem>[];
  for (final s in plan.slots) {
    if (s.end <= minute || s.start > minute + ahead) continue;
    final running = s.start <= minute;
    final when = running ? Msg('until {time}', {'time': hhmm(s.end)}) : Msg('at {time}', {'time': hhmm(s.start)});
    switch (s.kind) {
      case 'routine' when on.contains(ToolKey.routines) && !doneRoutines.contains(s.id):
        out.add(SoonItem('list-ordered', _plain(s.title), when, '/routine/${s.id}', at: s.start, tool: ToolKey.routines));
      case 'block':
        out.add(SoonItem('calendar', _plain(s.title), when, '/plan?view=days', at: s.start));
      case 'task' when s.id != currentTaskId && s.task!.status != TaskStatus.done && s.task!.focusDay != plan.day:
        out.add(SoonItem('circle', _plain(s.title), when, '/task/${s.id}', at: s.start));
    }
  }
  if (on.contains(ToolKey.sleep)) {
    final windDown = 1440 + plan.night.windDownOffset;
    if (minute >= windDown - 60 && minute < windDown + 180) {
      out.add(
        SoonItem(
          'moon',
          const Msg('Slow down for bed'),
          Msg('bedtime {time}', {'time': hhmm(plan.night.bedMin)}),
          '/sleep',
          at: windDown,
          tool: ToolKey.sleep,
        ),
      );
    }
  }
  out.sort((a, b) => a.at!.compareTo(b.at!));

  if (on.contains(ToolKey.work) && working != null) {
    out.insert(
      0,
      SoonItem(
        'briefcase',
        const Msg('Work clock is running'),
        Msg('since {time}', {'time': workingSince ?? ''}),
        '/work',
        tool: ToolKey.work,
      ),
    );
  }
  for (final l in limits) {
    if (on.contains(ToolKey.social) && l.left <= 15) {
      out.add(
        SoonItem(
          'smartphone',
          _plain(l.name),
          l.left <= 0
              ? const Msg('today\'s limit is used up')
              : Msg('{n, plural, one{# minute left} other{# minutes left}}', {'n': l.left}),
          '/screentime',
          tool: ToolKey.social,
        ),
      );
    }
  }
  if (on.contains(ToolKey.sleep) && !nightLogged && minute < 720) {
    out.add(const SoonItem('moon', Msg('How was the night?'), null, '/sleep?log=1', tool: ToolKey.sleep));
  }
  if (on.contains(ToolKey.habits) && habitsLeft.isNotEmpty) {
    out.add(
      SoonItem(
        'repeat-2',
        habitsLeft.length == 1
            ? _plain(habitsLeft.single.title)
            : Msg('{n, plural, one{# habit left} other{# habits left}}', {'n': habitsLeft.length}),
        Msg('{done} of {all} habits done today', {'done': habitsAll - habitsLeft.length, 'all': habitsAll}),
        '/habits',
        tool: ToolKey.habits,
      ),
    );
  }
  if (reminderIgnored) out.add(const SoonItem('bell', Msg('One reminder may not fit any more'), null, '/notifications'));
  final left = 8 - Day.weekday(plan.day);
  if (on.contains(ToolKey.sport) && workoutsLeft > 0 && workoutsLeft >= left - 1) {
    out.add(
      SoonItem(
        'dumbbell',
        Msg('{n, plural, one{# workout to go} other{# workouts to go}}', {'n': workoutsLeft}),
        const Msg('this week'),
        '/sport',
        tool: ToolKey.sport,
      ),
    );
  }
  if (on.contains(ToolKey.reading) && book != null && !readToday && minute >= 1140) {
    out.add(SoonItem('book-open', _plain(book.title), const Msg('a few pages tonight?'), '/book/${book.id}', tool: ToolKey.reading));
  }
  return out;
}
