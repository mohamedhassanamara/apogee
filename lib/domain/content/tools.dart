import '../msg.dart';

/// Extras a person adds when they want them. Nothing here is on by default.
enum ToolKey { habits, routines, sleep, social, reading, sport, work }

/// The four steps of the method. Every feature serves one of them.
enum MethodStep {
  capture(Msg('Capture'), Msg('Get it out of your head.')),
  choose(Msg('Choose'), Msg('Pick up to 3 things that matter today.')),
  act(Msg('Do'), Msg('One thing at a time, without distractions.')),
  close(Msg('Close'), Msg('Finish the day and set up tomorrow.'));

  const MethodStep(this.title, this.line);
  final Msg title, line;
}

class ToolInfo {
  const ToolInfo(this.key, this.step, this.icon, this.path, this.title, this.line, this.who, this.onToday, this.tutorial);
  final ToolKey key;
  final MethodStep step;
  final String icon, path, tutorial;

  /// What it does, who it helps, and the small thing it adds to Today.
  final Msg title, line, who, onToday;
}

const tools = <ToolInfo>[
  ToolInfo(
    ToolKey.habits,
    MethodStep.act,
    'repeat-2',
    '/habits',
    Msg('Habits'),
    Msg('Small things to repeat, like 20 pages a day. On a hard day, 2 pages count too.'),
    Msg('Good if you want something to happen without deciding again every day.'),
    Msg('One line with the habits left today.'),
    'habits',
  ),
  ToolInfo(
    ToolKey.routines,
    MethodStep.act,
    'list-ordered',
    '/routines',
    Msg('Routines'),
    Msg('Steps you always do in the same order, like your morning. You see one at a time.'),
    Msg('Good if mornings or evenings get lost.'),
    Msg('One line when a routine is about to start.'),
    'routines',
  ),
  ToolInfo(
    ToolKey.sleep,
    MethodStep.close,
    'moon',
    '/sleep',
    Msg('Sleep'),
    Msg('A steady wake-up time, an alarm, and a hint when to slow down.'),
    Msg('Good if you go to bed later than you want.'),
    Msg('One line in the evening, one question in the morning.'),
    'sleep',
  ),
  ToolInfo(
    ToolKey.social,
    MethodStep.act,
    'smartphone',
    '/screentime',
    Msg('Social media limits'),
    Msg('Set a daily limit for the apps that eat your time, and see how much is left.'),
    Msg('Good if you pick up your phone and forget why.'),
    Msg('One line when a limit is almost used up.'),
    'social',
  ),
  ToolInfo(
    ToolKey.reading,
    MethodStep.act,
    'book-open',
    '/books',
    Msg('Reading'),
    Msg('Your books, where you are, and when you will finish.'),
    Msg('Good if you start books and do not finish them.'),
    Msg('One line in the evening with your book.'),
    'reading',
  ),
  ToolInfo(
    ToolKey.sport,
    MethodStep.act,
    'dumbbell',
    '/sport',
    Msg('Sport'),
    Msg('Workouts and a weekly target.'),
    Msg('Good if you want to move a certain number of times a week.'),
    Msg('One line when the week gets tight.'),
    'sport',
  ),
  ToolInfo(
    ToolKey.work,
    MethodStep.close,
    'briefcase',
    '/work',
    Msg('Work tracking'),
    Msg('A clock you start and stop. It shows your hours by project.'),
    Msg('Good if you need to know your hours, or work too long.'),
    Msg('One line while the clock is running.'),
    'work',
  ),
];

ToolInfo toolInfo(ToolKey k) => tools.firstWhere((t) => t.key == k);
