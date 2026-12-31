import '../entities/entities.dart';
import '../msg.dart';

class StepTemplate {
  const StepTemplate(this.title, this.min, {this.short = 0, this.optional = false});
  final Msg title;
  final int min;

  /// Minutes in the short version. 0 leaves the step out.
  final int short;
  final bool optional;
  Map<String, Object?> toJson() => {'title': title.text, 'durationSec': min * 60, 'shortSec': short * 60, 'optional': optional};
}

class RoutineTemplate {
  const RoutineTemplate(this.key, this.title, this.detail, this.kind, this.trigger, this.triggerMin, this.steps, {this.days = const []});
  final String key;
  final Msg title, detail;
  final RoutineKind kind;
  final RoutineTrigger trigger;
  final int triggerMin;
  final List<int> days;
  final List<StepTemplate> steps;

  /// [say] translates the texts before they become the user's own data.
  Map<String, Object?> toData(String Function(Msg) say) => {
    'title': say(title),
    'kind': kind.name,
    'trigger': trigger.name,
    'triggerMin': triggerMin,
    'days': days,
    'steps': [
      for (final s in steps) {...s.toJson(), 'title': say(s.title)},
    ],
  };
}

/// Life areas everyone starts with. They can be renamed or deleted.
const starterAreas = <(Msg, String, int, ModuleKey?)>[
  (Msg('Work'), 'briefcase', 1, ModuleKey.workDeck),
  (Msg('Health'), 'heart', 3, ModuleKey.gymBay),
  (Msg('Learning'), 'book', 2, ModuleKey.library),
  (Msg('Home'), 'house', 5, null),
];

/// What people want to change. Decides which habits and goals the welcome suggests.
class Intent {
  const Intent(this.key, this.title, this.icon, this.habits, this.goals);
  final String key, icon;
  final Msg title;

  /// Kit and position inside it.
  final List<(String, int)> habits;
  final List<Msg> goals;
}

const intents = <Intent>[
  Intent('sleep', Msg('Sleep better'), 'moon', [('mind', 2), ('reading', 0)], [Msg('Feel rested most mornings')]),
  Intent('phone', Msg('Less time on my phone'), 'phoneOff', [('mind', 2), ('reading', 1)], [Msg('Have my evenings back')]),
  Intent('work', Msg('Focused work'), 'briefcase', [('work', 0), ('work', 1)], [Msg('Finish one project that matters')]),
  Intent('sport', Msg('Move more'), 'dumbbell', [('sport', 0), ('sport', 1)], [Msg('Run 5 km without stopping'), Msg('Feel strong again')]),
  Intent('study', Msg('Study steadily'), 'graduation', [('study', 0), ('study', 1)], [Msg('Pass my next exam calmly')]),
  Intent('reading', Msg('Read more'), 'book', [('reading', 0)], [Msg('Read 12 books this year')]),
  Intent('home', Msg('A tidy home'), 'house', [('tidy', 0), ('tidy', 1)], [Msg('Get every room in order')]),
  Intent('calm', Msg('More calm'), 'leaf', [('mind', 0), ('mind', 1)], [Msg('Have one slow hour every day')]),
];

HabitTemplate habitTemplate((String, int) at) => habitKits.firstWhere((k) => k.key == at.$1).habits[at.$2];

const _workdays = [1, 2, 3, 4, 5];

/// Starting points. Everything can be edited after adding.
const routineTemplates = <RoutineTemplate>[
  RoutineTemplate(
    'calmMorning',
    Msg('Calm morning'),
    Msg('Light, water, movement, and one clear intention'),
    RoutineKind.morning,
    RoutineTrigger.afterWake,
    0,
    [
      StepTemplate(Msg('Open the curtains and drink water'), 3, short: 2),
      StepTemplate(Msg('Stretch or walk a little'), 10, short: 3),
      StepTemplate(Msg('Shower and get dressed'), 15, short: 10),
      StepTemplate(Msg('Breakfast without a screen'), 15, short: 7),
      StepTemplate(Msg('Look at the day and choose priorities'), 4, short: 2),
    ],
  ),
  RoutineTemplate(
    'quickMorning',
    Msg('Out the door'),
    Msg('Ready to leave in about half an hour'),
    RoutineKind.morning,
    RoutineTrigger.afterWake,
    0,
    [
      StepTemplate(Msg('Drink water'), 1, short: 1),
      StepTemplate(Msg('Wash and get dressed'), 12, short: 9),
      StepTemplate(Msg('Eat something'), 10, short: 5),
      StepTemplate(Msg('Pack bag, keys and lunch'), 5, short: 3),
    ],
    days: _workdays,
  ),
  RoutineTemplate(
    'workStart',
    Msg('Start of work'),
    Msg('Begin with the task that matters, not with messages'),
    RoutineKind.workStart,
    RoutineTrigger.clock,
    540,
    [
      StepTemplate(Msg('Clear the desk'), 2, short: 1),
      StepTemplate(Msg('Read the plan for today'), 3, short: 2),
      StepTemplate(Msg('Open only what the first task needs'), 2, short: 1),
    ],
    days: _workdays,
  ),
  RoutineTemplate(
    'shutdown',
    Msg('Work shutdown'),
    Msg('Close open loops so the evening is really free'),
    RoutineKind.workShutdown,
    RoutineTrigger.clock,
    1010,
    [
      StepTemplate(Msg('Write down what is still open'), 4, short: 2),
      StepTemplate(Msg('Check the calendar for tomorrow'), 3, short: 1),
      StepTemplate(Msg('Choose the first task for tomorrow'), 2, short: 1),
      StepTemplate(Msg('Tidy up and close everything'), 3),
    ],
    days: _workdays,
  ),
  RoutineTemplate(
    'evening',
    Msg('Slow evening'),
    Msg('A quiet path from the sofa to sleep'),
    RoutineKind.evening,
    RoutineTrigger.beforeBed,
    0,
    [
      StepTemplate(Msg('Dim the lights and put the phone on charge'), 3, short: 2),
      StepTemplate(Msg('Prepare clothes and bag for tomorrow'), 5, short: 2),
      StepTemplate(Msg('Wash face, brush teeth'), 7, short: 5),
      StepTemplate(Msg('Read or listen to something calm'), 20, short: 5, optional: true),
    ],
  ),
  RoutineTemplate(
    'reset',
    Msg('Weekly home reset'),
    Msg('One hour that makes the whole week lighter'),
    RoutineKind.custom,
    RoutineTrigger.clock,
    600,
    [
      StepTemplate(Msg('Start the laundry'), 5, short: 5),
      StepTemplate(Msg('Kitchen and surfaces'), 15, short: 8),
      StepTemplate(Msg('Floors'), 15),
      StepTemplate(Msg('Plan meals and write the shopping list'), 12, short: 6),
      StepTemplate(Msg('Look at the week ahead'), 8, short: 4),
    ],
    days: [7],
  ),
];

class HabitTemplate {
  const HabitTemplate(
    this.title,
    this.icon,
    this.color, {
    this.cue = const Msg(''),
    this.type = HabitType.yesNo,
    this.schedule = HabitSchedule.daily,
    this.days = const [],
    this.perWeek = 3,
    this.target = 1,
    this.min = 1,
    this.unit = const Msg(''),
    this.minLabel = const Msg(''),
    this.source = HabitSource.manual,
  });
  final Msg title, cue, unit, minLabel;
  final String icon;
  final int color, perWeek;
  final HabitType type;
  final HabitSchedule schedule;
  final List<int> days;
  final double target, min;
  final HabitSource source;

  /// [say] translates the texts before they become the user's own data.
  Map<String, Object?> toData(String Function(Msg) say) => {
    'title': say(title), 'icon': icon, 'color': color, 'type': type.name, 'schedule': schedule.name, 'days': days, 'perWeek': perWeek, //
    'cue': cue.text.isEmpty ? '' : say(cue), 'unit': unit.text.isEmpty ? '' : say(unit), 'target': target, 'minTarget': min,
    'minLabel': minLabel.text.isEmpty ? '' : say(minLabel), 'source': source.name,
  };
}

class HabitKit {
  const HabitKit(this.key, this.title, this.icon, this.habits);
  final String key, icon;
  final Msg title;
  final List<HabitTemplate> habits;
}

const habitKits = <HabitKit>[
  HabitKit('sport', Msg('Sport'), 'dumbbell', [
    HabitTemplate(
      Msg('Work out'),
      'dumbbell',
      3,
      cue: Msg('after work'),
      schedule: HabitSchedule.perWeek,
      perWeek: 3,
      minLabel: Msg('10 minutes count'),
      source: HabitSource.workout,
    ),
    HabitTemplate(Msg('Walk'), 'footprints', 3, cue: Msg('after lunch'), type: HabitType.duration, target: 20, min: 5, unit: Msg('min')),
    HabitTemplate(Msg('Stretch'), 'leaf', 4, cue: Msg('after getting up'), type: HabitType.duration, target: 8, min: 2, unit: Msg('min')),
  ]),
  HabitKit('reading', Msg('Reading'), 'book', [
    HabitTemplate(
      Msg('Read'),
      'book',
      2,
      cue: Msg('in bed'),
      type: HabitType.count,
      target: 20,
      min: 1,
      unit: Msg('pages'),
      source: HabitSource.reading,
    ),
    HabitTemplate(Msg('Read before screens'), 'sun', 7, cue: Msg('with the first coffee'), minLabel: Msg('one paragraph')),
  ]),
  HabitKit('work', Msg('Work'), 'briefcase', [
    HabitTemplate(
      Msg('Deep work'),
      'brain',
      1,
      cue: Msg('before opening messages'),
      type: HabitType.duration,
      target: 50,
      min: 15,
      unit: Msg('min'),
      schedule: HabitSchedule.days,
      days: _workdays,
      source: HabitSource.focus,
    ),
    HabitTemplate(
      Msg('Shut work down'),
      'moon',
      2,
      cue: Msg('at the end of work'),
      schedule: HabitSchedule.days,
      days: _workdays,
      minLabel: Msg('write one line for tomorrow'),
    ),
  ]),
  HabitKit('study', Msg('Study'), 'graduation', [
    HabitTemplate(
      Msg('Study'),
      'graduation',
      2,
      cue: Msg('after breakfast'),
      type: HabitType.duration,
      target: 45,
      min: 10,
      unit: Msg('min'),
      schedule: HabitSchedule.perWeek,
      perWeek: 5,
    ),
    HabitTemplate(
      Msg('Review notes'),
      'pencil',
      6,
      cue: Msg('before closing the books'),
      type: HabitType.duration,
      target: 10,
      min: 3,
      unit: Msg('min'),
    ),
  ]),
  HabitKit('water', Msg('Water'), 'droplet', [
    HabitTemplate(
      Msg('Drink water'),
      'droplet',
      2,
      cue: Msg('with every meal'),
      type: HabitType.count,
      target: 6,
      min: 3,
      unit: Msg('glasses'),
    ),
  ]),
  HabitKit('tidy', Msg('Tidy'), 'house', [
    HabitTemplate(
      Msg('Ten-minute tidy'),
      'house',
      5,
      cue: Msg('after dinner'),
      type: HabitType.duration,
      target: 10,
      min: 2,
      unit: Msg('min'),
    ),
    HabitTemplate(Msg('Make the bed'), 'sparkles', 7, cue: Msg('after getting up'), minLabel: Msg('pull up the cover')),
  ]),
  HabitKit('mind', Msg('Mindfulness'), 'leaf', [
    HabitTemplate(
      Msg('Breathe or meditate'),
      'leaf',
      4,
      cue: Msg('after brushing teeth'),
      type: HabitType.duration,
      target: 10,
      min: 1,
      unit: Msg('min'),
    ),
    HabitTemplate(Msg('Three good things'), 'pencil', 8, cue: Msg('before sleep'), minLabel: Msg('one good thing')),
    HabitTemplate(Msg('No phone in bed'), 'phoneOff', 6, cue: Msg('when the light goes off'), type: HabitType.avoid),
  ]),
];
