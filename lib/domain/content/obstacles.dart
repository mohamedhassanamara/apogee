import '../msg.dart';
import 'tools.dart';

/// What usually gets in the way, and the one real thing Apogee does about it. Every [help] is kept by [settings] or [tool].
class Obstacle {
  const Obstacle(this.key, this.icon, this.title, this.help, {this.tool, this.settings = const {}, this.remind = false, this.helpWithout});
  final String key, icon;
  final Msg title, help;

  /// Said instead of [help] where the phone or this version cannot do it.
  final Msg? helpWithout;
  final ToolKey? tool;
  final Map<String, Object?> settings;

  /// Needs the morning reminder, so it needs permission for notifications.
  final bool remind;
}

const obstacles = <Obstacle>[
  Obstacle(
    'start',
    'circle',
    Msg('I put it off'),
    Msg('A task without a length starts with only 10 minutes, and "Just 5 minutes" is always one tap away.'),
    settings: {'focusMin': 10},
  ),
  Obstacle(
    'unclear',
    'circle',
    Msg('I don\'t know where to begin'),
    Msg('When a task is unclear, Apogee asks for the first small step.'),
    settings: {'askFirstStep': true},
  ),
  Obstacle(
    'much',
    'circle',
    Msg('I have too much to do'),
    Msg('Today never shows more than 3 choices. "I\'m overwhelmed" hides everything but one.'),
  ),
  Obstacle(
    'phone',
    'smartphone',
    Msg('My phone distracts me'),
    Msg('You choose the apps, and Apogee blocks them during a session and after your daily limit.'),
    helpWithout: Msg('You set a daily limit for the apps that distract you, and see how much is left.'),
    tool: ToolKey.social,
    settings: {'blockFocus': true},
  ),
  Obstacle(
    'forget',
    'circle',
    Msg('I forget my plans'),
    Msg('A reminder every morning to choose your 3.'),
    settings: {'morningBrief': true},
    remind: true,
  ),
  Obstacle('tired', 'moon', Msg('I go to bed too late'), Msg('The Sleep tool tells you when to slow down.'), tool: ToolKey.sleep),
];

Obstacle? obstacleOf(Object? key) => obstacles.where((o) => o.key == key).firstOrNull;

/// Examples for "What do you want to get done?".
const goalIdeas = [
  Msg('Pass my exams'),
  Msg('Finish a big work project'),
  Msg('Get my home in order'),
  Msg('Find a new job'),
  Msg('Get fit again'),
];
