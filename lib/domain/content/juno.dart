import '../msg.dart';
import '../time/day.dart';

enum JunoMood { idle, happy, focused, sleepy, worried, celebrating }

/// What is going on right now. The order is the order of importance.
enum JunoTopic {
  focusRunning(JunoMood.focused),
  night(JunoMood.sleepy),
  dayComplete(JunoMood.celebrating),
  comeback(JunoMood.happy),
  lowPower(JunoMood.idle),
  overbooked(JunoMood.worried),
  budgetSpent(JunoMood.idle),
  shortSleep(JunoMood.sleepy),
  goodSleep(JunoMood.happy),
  workout(JunoMood.happy),
  streakLong(JunoMood.happy),
  almostDone(JunoMood.happy),
  habitsLeft(JunoMood.idle),
  manyTasks(JunoMood.idle),
  empty(JunoMood.idle),
  monday(JunoMood.idle),
  weekend(JunoMood.happy),
  morning(JunoMood.happy),
  afternoon(JunoMood.idle),
  evening(JunoMood.idle);

  const JunoTopic(this.mood);
  final JunoMood mood;
}

/// One short sentence each. Never sarcastic, never needy, never about guilt.
const junoLines = <JunoTopic, List<String>>{
  JunoTopic.focusRunning: [
    'I dimmed the lights. Take your time.',
    'One thing at a time. This is the one.',
    'All quiet on this deck.',
    'I hold the door. You hold the thought.',
    'Steady hum, steady work.',
    'Everything else can wait in the airlock.',
  ],
  JunoTopic.dayComplete: [
    'That is a full day. The rest is free time.',
    'Orbit secured. Nicely done.',
    'You did what you set out to do.',
    'I logged today as a good one.',
    'Done is a lovely word.',
    'The station runs smoothly tonight, thanks to you.',
    'That already counts. Anything more is a bonus.',
  ],
  JunoTopic.comeback: [
    'Good to have you on board again.',
    'Three calm days, and half the streak comes back.',
    'We restart with small steps. They work.',
    'The engines still know you.',
    'A pause is part of every long flight.',
    'No rush. One task is enough today.',
  ],
  JunoTopic.lowPower: [
    'Easy day today. Small versions count.',
    'Rest is maintenance too.',
    'I run on reserve as well sometimes.',
    'One page, one stretch, one glass of water. Fine.',
    'Gentle day, safe streak.',
    'We keep the lights on and nothing more.',
  ],
  JunoTopic.night: [
    'The station is quiet. Bed is a good idea.',
    'Tomorrow starts tonight.',
    'I am switching to night lights.',
    'Whatever it is, morning will treat it kinder.',
    'Sleep well. I keep watch.',
    'Stars look best with closed eyes.',
    'Time to dock for the night.',
  ],
  JunoTopic.overbooked: [
    'This day holds more than it can carry. Move one thing?',
    'The plan is a bit full. Which part can wait?',
    'Fewer items, better day. Shall we move one?',
    'My cargo scale says: slightly too much.',
    'Even stations have a load limit.',
    'One task to tomorrow and it fits again.',
  ],
  JunoTopic.budgetSpent: [
    'Today\'s limit is reached. A walk is still available.',
    'The feeds will still be there tomorrow.',
    'That was today\'s time. A chapter instead?',
    'Signal tower is resting. So can your thumb.',
    'Now would be a nice moment for music.',
    'Limit reached. Your evening is wide open.',
  ],
  JunoTopic.shortSleep: [
    'A short night. Let us keep today simple.',
    'Little sleep means small plans. That is fine.',
    'Maybe close the day a bit earlier tonight.',
    'Easy tasks first today.',
    'Water, daylight, then the list.',
    'I would pick just one task today.',
  ],
  JunoTopic.goodSleep: [
    'You slept well. The hard task may be easy now.',
    'Full batteries. Good morning.',
    'That was a proper night.',
    'Rested crew, smooth flight.',
    'The Sleep Pod reports excellent work.',
    'Well slept is half planned.',
  ],
  JunoTopic.workout: [
    'You moved today. The Gym Bay is glowing.',
    'Training logged. Stretch a little.',
    'Strong work. Drink something.',
    'Your future self says thanks.',
    'The treadmill still spins from that.',
    'Movement done. The rest of the day is lighter.',
  ],
  JunoTopic.streakLong: [
    '{n} days in a row. That is a rhythm.',
    'Day {n}. It looks natural by now.',
    '{n} days, one at a time.',
    'I painted a small {n} on the hull.',
    'Your orbit has held for {n} days.',
    '{n} days. And still no rush.',
  ],
  JunoTopic.almostDone: [
    'One of your 3 is left. You know which one.',
    'Nearly there. Just the last one.',
    'One more, then the day is yours.',
    'The last piece is waiting.',
    'So close I can hear the docking clamps.',
    'One left. Twenty minutes could be enough.',
  ],
  JunoTopic.habitsLeft: [
    '{n, plural, one{One habit is} other{# habits are}} still open. The small version counts.',
    'A small habit fits in now.',
    'Greenhouse check: something wants water.',
    'Two minutes are enough for a small version.',
    'Pick the easiest habit first.',
    'Little things keep the plants alive.',
    'A tiny one now, and it is off your mind.',
  ],
  JunoTopic.manyTasks: [
    'A long list only needs a first item.',
    'Choose three. The rest can float.',
    'Shall we park a few under Later?',
    'The list is long, the day is not. Pick well.',
    'Start with the one you keep thinking about.',
    'Not everything on board is urgent.',
  ],
  JunoTopic.empty: [
    'A clear deck. What would make today good?',
    'Nothing planned. That can be wonderful.',
    'Empty list, open sky.',
    'If something comes to mind, tap the plus.',
    'One small plan, or none. Both are fine.',
    'I am polishing the windows meanwhile.',
  ],
  JunoTopic.monday: [
    'New week, clean flight plan.',
    'Monday. Three things are plenty.',
    'What would make this week a good one?',
    'Let us start the week slowly and well.',
    'A week has seven chances.',
    'Fresh page in the logbook.',
  ],
  JunoTopic.weekend: [
    'Weekend. Something nice belongs on the list too.',
    'Free days recharge the panels.',
    'Plans are optional today.',
    'A slow breakfast is a valid plan.',
    'Time for people, sun or a book.',
    'The Work Deck is closed. As it should be.',
  ],
  JunoTopic.morning: [
    'Good morning. Which thing matters most?',
    'Panels out, sun is up.',
    'A calm start is a good start.',
    'Coffee for you, solar for me.',
    'The first task sets the course.',
    'Systems are green. Ready when you are.',
    'New day, same friendly robot.',
    'Light is on in the Work Deck.',
  ],
  JunoTopic.afternoon: [
    'Halfway through. How is the course?',
    'A short walk resets a lot.',
    'Afternoon dip? Pick something easy.',
    'Good moment for a glass of water.',
    'Still time for one good hour.',
    'I tightened a few screws. And you?',
    'Small steps still count after lunch.',
    'If it is stuck, make it smaller.',
  ],
  JunoTopic.evening: [
    'Evening light looks good on the hull.',
    'Time to bring the day in.',
    'What was the best part today?',
    'Pick tomorrow\'s first step, then let go.',
    'Dinner first. Everything else later.',
    'The day may end before the list does.',
    'Slow down with me.',
    'Almost time to close the day.',
  ],
};

class JunoFacts {
  const JunoFacts({
    required this.day,
    required this.minute,
    required this.wake,
    required this.bed,
    this.focusing = false,
    this.dayComplete = false,
    this.comeback = false,
    this.lowPower = false,
    this.overbooked = false,
    this.budgetSpent = false,
    this.asleepMin,
    this.targetMin = 480,
    this.workout = false,
    this.streak = 0,
    this.openPriorities = 0,
    this.donePriorities = 0,
    this.openHabits = 0,
    this.openTasks = 0,
  });
  final String day;
  final int minute, wake, bed, targetMin, streak, openPriorities, donePriorities, openHabits, openTasks;
  final int? asleepMin;
  final bool focusing, dayComplete, comeback, lowPower, overbooked, budgetSpent, workout;

  /// Everything that is true, most important first.
  Iterable<JunoTopic> get topics => JunoTopic.values.where(
    (t) => switch (t) {
      JunoTopic.focusRunning => focusing,
      JunoTopic.dayComplete => dayComplete,
      JunoTopic.comeback => comeback,
      JunoTopic.lowPower => lowPower,
      JunoTopic.night => minute >= bed - 20 || minute < wake - 60,
      JunoTopic.overbooked => overbooked && minute < 1080,
      JunoTopic.budgetSpent => budgetSpent,
      JunoTopic.shortSleep => asleepMin != null && asleepMin! < targetMin - 75 && minute < 840,
      JunoTopic.goodSleep => asleepMin != null && asleepMin! >= targetMin - 10 && minute < 720,
      JunoTopic.workout => workout,
      JunoTopic.streakLong => streak >= 5,
      JunoTopic.almostDone => openPriorities == 1 && donePriorities > 0,
      JunoTopic.habitsLeft => openHabits > 0 && minute >= 900,
      JunoTopic.manyTasks => openTasks >= 12,
      JunoTopic.empty => openTasks == 0 && openPriorities == 0,
      JunoTopic.monday => Day.weekday(day) == 1 && minute < 900,
      JunoTopic.weekend => Day.weekday(day) >= 6,
      JunoTopic.morning => minute < 720,
      JunoTopic.afternoon => minute >= 720 && minute < 1050,
      JunoTopic.evening => minute >= 1050,
    },
  );
}

class JunoSays {
  const JunoSays(this.topic, this.key, this.line);
  final JunoTopic topic;
  final String key;
  final Msg line;
}

abstract final class Juno {
  static const quietDays = 7;

  /// [shown] maps a line to the day it was last seen. A line stays for its day and then rests for a week.
  static JunoSays? say(JunoFacts f, Map<String, String> shown) {
    JunoSays make(JunoTopic t, int i) =>
        JunoSays(t, '${t.name}:$i', Msg(junoLines[t]![i], {'n': t == JunoTopic.streakLong ? f.streak : f.openHabits}));
    for (final t in f.topics) {
      final n = junoLines[t]!.length;
      for (var i = 0; i < n; i++) {
        if (shown['${t.name}:$i'] == f.day) return make(t, i);
      }
      final seed = Day.diff('2024-01-01', f.day).abs();
      for (var k = 0; k < n; k++) {
        final i = (seed + k) % n, last = shown['${t.name}:$i'];
        if (last == null || Day.diff(last, f.day) >= quietDays) return make(t, i);
      }
    }
    return null;
  }

  static Map<String, String> remember(Map<String, String> shown, String key, String day) => {
    for (final e in shown.entries)
      if (Day.diff(e.value, day) < quietDays) e.key: e.value,
    key: day,
  };
}
