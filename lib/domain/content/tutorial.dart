import 'package:meta/meta.dart';

import '../msg.dart';

/// The shelves of the library, in the order of learning.
enum LessonGroup {
  day(Msg('Your day')),
  plan(Msg('Planning')),
  life(Msg('Life')),
  station(Msg('The station')),
  laptop(Msg('Mission Control'));

  const LessonGroup(this.title);
  final Msg title;
}

/// One command of the practice data, or of a step somebody skips. `$name` stands for the id of an earlier result, `$today+1` for a day.
@immutable
class PracticeCommand {
  const PracticeCommand(this.run, this.args, {this.as});
  final String run;
  final Map<String, Object?> args;
  final String? as;
}

/// One sentence, the elements it points at, and what the person does to go on.
@immutable
class TutorialStep {
  const TutorialStep(this.text, {this.at, this.ring = const [], this.until = const [], this.skip = const [], this.before = const []});
  final Msg text;

  /// Where the step happens.
  final String? at;

  /// Names of the elements it points at, see `Anchor`.
  final List<String> ring;

  /// Command names, or `path:/x`. Empty: the step is only read.
  final List<String> until;
  final List<PracticeCommand> skip, before;
}

/// Written once in `design/tutorials.json` for both screens.
@immutable
class Tutorial {
  const Tutorial(
    this.id, {
    required this.phone,
    required this.feature,
    required this.group,
    required this.icon,
    required this.sec,
    required this.title,
    required this.what,
    required this.when,
    required this.how,
    required this.mistake,
    required this.setup,
    required this.steps,
    this.seeds = const [],
    this.offer,
    this.clock = 600,
  });
  final String id, feature, icon, setup;
  final bool phone;
  final LessonGroup group;
  final int sec;
  final Msg title, what, when, how, mistake;

  /// The page that offers it the first time it is opened.
  final String? offer;

  /// Practice always happens at the same time of day, because Today looks different in the evening.
  final int clock;
  final List<PracticeCommand> seeds;
  final List<TutorialStep> steps;
}
