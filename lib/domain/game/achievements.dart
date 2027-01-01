import '../msg.dart';
import 'quests.dart';

class AchievementDef {
  const AchievementDef(this.key, this.title, this.detail, this.metric, this.threshold, {this.hidden = false});
  final String key;
  final Msg title, detail;
  final Metric metric;
  final num threshold;
  final bool hidden;
}

const achievements = <AchievementDef>[
  AchievementDef('task1', Msg('First light'), Msg('Finish your first task'), Metric.tasks, 1),
  AchievementDef('task50', Msg('Steady hands'), Msg('Finish 50 tasks'), Metric.tasks, 50),
  AchievementDef('task250', Msg('Cargo master'), Msg('Finish 250 tasks'), Metric.tasks, 250),
  AchievementDef('task1000', Msg('Thousand loads'), Msg('Finish 1000 tasks'), Metric.tasks, 1000),
  AchievementDef('prio10', Msg('What matters first'), Msg('Finish 10 priorities'), Metric.priorities, 10),
  AchievementDef('prio100', Msg('True north'), Msg('Finish 100 priorities'), Metric.priorities, 100),
  AchievementDef('prio365', Msg('A year of intent'), Msg('Finish 365 priorities'), Metric.priorities, 365),
  AchievementDef('frog1', Msg('Frog first'), Msg('Finish your frog of the day'), Metric.frogs, 1),
  AchievementDef('frog30', Msg('Nothing left to dread'), Msg('Finish 30 frogs'), Metric.frogs, 30),
  AchievementDef('season1', Msg('Twelve weeks out'), Msg('Land a whole season'), Metric.seasons, 1),
  AchievementDef('back5', Msg('Never twice'), Msg('Come back the day after a missed one, 5 times'), Metric.comebackDays, 5),
  AchievementDef('old1', Msg('Dust off'), Msg('Resolve a task older than two weeks'), Metric.oldTasks, 1),
  AchievementDef('old25', Msg('Clear hold'), Msg('Resolve 25 old tasks'), Metric.oldTasks, 25),
  AchievementDef('habit10', Msg('Seedling'), Msg('Complete habits 10 times'), Metric.habits, 10),
  AchievementDef('habit100', Msg('Greenhouse regular'), Msg('Complete habits 100 times'), Metric.habits, 100),
  AchievementDef('habit500', Msg('Deep roots'), Msg('Complete habits 500 times'), Metric.habits, 500),
  AchievementDef('min10', Msg('Small still counts'), Msg('Use the minimum version 10 times'), Metric.minimums, 10),
  AchievementDef('routine5', Msg('Checklist'), Msg('Run 5 routines'), Metric.routines, 5),
  AchievementDef('routine50', Msg('Clockwork'), Msg('Run 50 routines'), Metric.routines, 50),
  AchievementDef('routine200', Msg('Second nature'), Msg('Run 200 routines'), Metric.routines, 200),
  AchievementDef('focus1', Msg('Quiet dome'), Msg('Focus for 1 hour in total'), Metric.focusMin, 60),
  AchievementDef('focus25', Msg('Deep field'), Msg('Focus for 25 hours in total'), Metric.focusMin, 1500),
  AchievementDef('focus100', Msg('Long exposure'), Msg('Focus for 100 hours in total'), Metric.focusMin, 6000),
  AchievementDef('focusDone20', Msg('Said and done'), Msg('Finish what you set out to do in 20 sessions'), Metric.focusDone, 20),
  AchievementDef('read1', Msg('Reading light'), Msg('Read for 1 hour in total'), Metric.readingMin, 60),
  AchievementDef('pages1000', Msg('Thousand pages'), Msg('Read 1000 pages'), Metric.pages, 1000),
  AchievementDef('book1', Msg('Last page'), Msg('Finish a book'), Metric.booksFinished, 1),
  AchievementDef('book12', Msg('Full shelf'), Msg('Finish 12 books'), Metric.booksFinished, 12),
  AchievementDef('move10', Msg('Gym bay open'), Msg('Log 10 workouts'), Metric.workouts, 10),
  AchievementDef('move100', Msg('Strong hull'), Msg('Log 100 workouts'), Metric.workouts, 100),
  AchievementDef('sleep7', Msg('Good nights'), Msg('Sleep on plan 7 times'), Metric.sleepOnPlan, 7),
  AchievementDef('sleep60', Msg('Rested crew'), Msg('Sleep on plan 60 times'), Metric.sleepOnPlan, 60),
  AchievementDef('reclaim5', Msg('Five hours back'), Msg('Reclaim 5 hours'), Metric.reclaimedMin, 300),
  AchievementDef('reclaim50', Msg('Two days back'), Msg('Reclaim 50 hours'), Metric.reclaimedMin, 3000),
  AchievementDef('budget14', Msg('Clear signal'), Msg('Stay within budget on 14 days'), Metric.onBudgetDays, 14),
  AchievementDef('streak7', Msg('One week up'), Msg('Reach a 7-day streak'), Metric.longestStreak, 7),
  AchievementDef('streak30', Msg('Stable orbit'), Msg('Reach a 30-day streak'), Metric.longestStreak, 30),
  AchievementDef('streak100', Msg('Hundred sunrises'), Msg('Reach a 100-day streak'), Metric.longestStreak, 100),
  AchievementDef('review4', Msg('Course correction'), Msg('Complete 4 weekly reviews'), Metric.reviews, 4),
  AchievementDef('review26', Msg('Half a year of logs'), Msg('Complete 26 weekly reviews'), Metric.reviews, 26),
  AchievementDef('boss1', Msg('Held the line'), Msg('Defeat a weekly boss'), Metric.bossesDefeated, 1),
  AchievementDef('boss10', Msg('Drift breaker'), Msg('Defeat 10 weekly bosses'), Metric.bossesDefeated, 10),
  AchievementDef('quest50', Msg('Mission log'), Msg('Complete 50 quests'), Metric.questsDone, 50),
  AchievementDef('goal1', Msg('Arrival'), Msg('Reach a goal'), Metric.goalsDone, 1),
  AchievementDef('goal5', Msg('Explorer'), Msg('Reach 5 goals'), Metric.goalsDone, 5),
  AchievementDef('mile10', Msg('Ten stops'), Msg('Reach 10 milestones'), Metric.milestones, 10),
  AchievementDef('alt300', Msg('Thin air'), Msg('Climb to altitude 300'), Metric.altitude, 300),
  AchievementDef('alt1120', Msg('Above the weather'), Msg('Climb to altitude 1120'), Metric.altitude, 1120),
  AchievementDef('level10', Msg('Double digits'), Msg('Reach level 10'), Metric.level, 10),
  AchievementDef('module5', Msg('Finished wing'), Msg('Bring a module to level 5'), Metric.fullModules, 1),
  AchievementDef('early10', Msg('Before the sun'), Msg('Finish 10 morning routines before 7:00'), Metric.earlyRoutines, 10, hidden: true),
  AchievementDef(
    'comeback1',
    Msg('Never really gone'),
    Msg('Repair a broken streak with three good days'),
    Metric.comebacks,
    1,
    hidden: true,
  ),
  AchievementDef('low3', Msg('Wise captain'), Msg('Use 3 low-power days'), Metric.lowPowerDays, 3, hidden: true),
  AchievementDef('quote20', Msg('Collector'), Msg('Save 20 notes or quotes'), Metric.bookNotes, 20, hidden: true),
  AchievementDef(
    'perfect1',
    Msg('Everything green'),
    Msg('Keep every commitment of a day with at least five'),
    Metric.perfectDays,
    1,
    hidden: true,
  ),
  AchievementDef('reward3', Msg('Well earned'), Msg('Buy 3 real-life rewards'), Metric.rewardsBought, 3, hidden: true),
];
