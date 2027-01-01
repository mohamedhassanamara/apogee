import 'dart:math';

import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../commands/commands.dart';

/// Invented data for development. Only reachable in debug builds and from tool/dev_server.dart.
///
/// Plays [days] days through the real commands with a moving clock, so streaks, XP and insights are all genuine.
Future<void> seedDemo(AppCommands app, {int days = 60, int extraTasks = 0}) async {
  final real = app.clock, today = real.today, rnd = Random(7);
  var now = 0;
  app.clock = LogicalClock(real.location, dayStartMin: real.dayStartMin, now: () => now);
  final first = Day.add(today, -days);
  now = real.at(first, 480);
  Future<Object?> run(String n, [Map<String, Object?> a = const {}]) async => (await app.run(n, a)).value;
  Future<String> make(String type, Map<String, Object?> d) async =>
      ((await run(const {'task', 'habit', 'goal', 'book'}.contains(type) ? '$type.create' : 'entity.create', {'type': type, 'data': d}))!
              as Map)['id']!
          as String;

  await app.settings.set('firstDay', first);
  await app.settings.set('lastRolledDay', first);
  await app.settings.set('onboarded', true);

  final work = await make('area', {'name': 'Work', 'icon': 'briefcase', 'color': 1, 'module': 'workDeck'});
  final health = await make('area', {'name': 'Health', 'icon': 'heart', 'color': 3, 'module': 'gymBay'});
  final learn = await make('area', {'name': 'Learning', 'icon': 'book', 'color': 2, 'module': 'library'});
  final home = await make('area', {'name': 'Home', 'icon': 'house', 'color': 5});

  final launch = await make('goal', {
    'title': 'Launch the new website',
    'why': 'Clients should understand what we do in ten seconds.',
    'areaId': work,
    'mode': 'milestones',
    'startDay': first,
    'deadline': Day.add(today, 40),
  });
  final run10 = await make('goal', {
    'title': 'Run 10 km without stopping',
    'why': 'To feel light on the stairs again.',
    'areaId': health,
    'mode': 'manual',
    'targetValue': 10.0,
    'currentValue': 2.0,
    'startValue': 2.0,
    'unit': 'km',
    'startDay': first,
    'deadline': Day.add(today, 55),
  });
  final read = await make('goal', {
    'title': 'Read 12 books',
    'areaId': learn,
    'mode': 'manual',
    'targetValue': 12.0,
    'unit': 'books',
    'startDay': first,
    'deadline': Day.add(today, 250),
  });
  final ms = [
    for (final (i, t) in ['Content written', 'Design approved', 'Pages built', 'Tested with five people', 'Live'].indexed)
      await make('milestone', {'goalId': launch, 'title': t, 'dueDay': Day.add(first, 20 * (i + 1)), 'sortOrder': i.toDouble()}),
  ];

  final site = await make('project', {'title': 'Website', 'areaId': work, 'goalId': launch, 'color': 1});
  final client = await make('project', {'title': 'Client reports', 'areaId': work, 'color': 4});
  final flat = await make('project', {'title': 'Apartment', 'areaId': home, 'color': 5});
  final course = await make('project', {'title': 'Statistics course', 'areaId': learn, 'color': 2});

  final move = await make('habit', {
    'title': 'Move for 30 minutes',
    'icon': 'dumbbell',
    'color': 3,
    'areaId': health,
    'goalId': run10,
    'schedule': 'perWeek',
    'perWeek': 3,
    'source': 'workout',
    'cue': 'After work',
    'minLabel': '10 minute walk',
    'identity': 'I am a runner',
  });
  final pages = await make('habit', {
    'title': 'Read 20 pages',
    'icon': 'book',
    'color': 2,
    'areaId': learn,
    'goalId': read,
    'type': 'count',
    'target': 20.0,
    'minTarget': 1.0,
    'unit': 'pages',
    'source': 'reading',
    'cue': 'In bed',
    'identity': 'I am a reader',
  });
  final water = await make('habit', {
    'title': 'Drink water',
    'icon': 'droplet',
    'color': 6,
    'type': 'count',
    'target': 8.0,
    'minTarget': 4.0,
    'unit': 'glasses',
  });
  final tidy = await make('habit', {
    'title': 'Ten minutes of tidying',
    'icon': 'sparkles',
    'color': 5,
    'areaId': home,
    'type': 'duration',
    'target': 10.0,
    'minTarget': 2.0,
    'unit': 'min',
    'cue': 'After dinner',
  });

  Map<String, Object?> step(String t, int min, {int? short, String? habit, bool optional = false}) => {
    'title': t,
    'durationSec': min * 60,
    'shortSec': ?(short == null ? null : short * 60),
    'habitId': ?habit,
    'optional': optional,
    'hasTimer': true,
  };
  final morning =
      ((await run('routine.save', {
                'data': {'title': 'Slow start', 'kind': 'morning', 'trigger': 'afterWake', 'triggerMin': 5, 'days': <int>[]},
                'steps': [
                  step('Glass of water', 2, short: 1),
                  step('Stretch', 8, short: 3),
                  step('Shower', 12, short: 7),
                  step('Breakfast', 20, short: 10),
                  step('Pick three priorities', 5, short: 2),
                ],
              }))!
              as Map)['id']!
          as String;
  await run('routine.save', {
    'data': {'title': 'Landing', 'kind': 'evening', 'trigger': 'beforeBed', 'triggerMin': 0, 'days': <int>[]},
    'steps': [step('Tidy one surface', 10, short: 2, habit: tidy), step('Clothes for tomorrow', 5, short: 2), step('Read', 20, short: 5)],
  });
  await run('sleep.plan', {
    'data': {
      'wakeMin': 405,
      'freeWakeMin': 465,
      'freeDays': [6, 7],
      'targetMin': 480,
      'windDownMin': 45,
    },
  });

  final book = await make('book', {'title': 'The Sea Around Us', 'author': 'Rachel Carson', 'totalPages': 250, 'status': 'reading'});
  await make('book', {'title': 'Meditations', 'author': 'Marcus Aurelius', 'totalPages': 180});
  await make('book', {'title': 'Walden', 'author': 'Henry David Thoreau', 'totalPages': 320});
  await app.run('screen.group', {'name': 'Short videos', 'goalMin': 20, 'color': 7});
  await app.run('screen.group', {'name': 'Social feeds', 'goalMin': 25, 'color': 4});
  final groups = await app.store.list<ScreenGroup>();

  const titles = [
    ('Write the about page', 60, 2), ('Answer open emails', 25, 1), ('Prepare the monthly report', 90, 3), ('Call the supplier', 15, 1), //
    ('Review the design draft', 45, 2),
    ('Fix the contact form', 50, 2),
    ('Collect customer quotes', 30, 1),
    ('Update the project plan', 35, 2),
    ('Order printer paper', 10, 0), ('Outline the workshop', 60, 2), ('Exercise sheet 4', 55, 2), ('Watch lecture 6', 45, 1),
    ('Repair the kitchen shelf', 40, 0),
    ('Pay the electricity bill', 10, 3),
    ('Compare insurance offers', 45, 1),
    ('Sort winter clothes', 30, 0),
  ];
  final projects = [site, client, client, client, site, site, site, site, client, client, course, course, flat, flat, flat, flat];

  var page = 0;
  for (var i = 0; i < days; i++) {
    final day = Day.add(first, i), wd = Day.weekday(day), weekend = wd >= 6;
    final good = rnd.nextDouble() < 0.55 + 0.35 * i / days;
    await app.run('day.roll');
    if (day == Day.add(Day.weekStart(today), -28)) {
      await run('season.start', {
        'title': 'Launch season',
        'goalIds': [launch, run10],
      });
    }
    final wake = (weekend ? 470 : 405) + rnd.nextInt(good ? 20 : 70), asleep = 400 + rnd.nextInt(good ? 90 : 60);
    now = real.at(day, wake + 15);
    await run('sleep.log', {'bedAt': real.at(day, wake) - (asleep + 15) * 60000, 'wakeAt': real.at(day, wake), 'asleepMin': asleep});
    await run('checkin.morning', {'energy': (asleep / 480 * 3.4 + rnd.nextDouble() * 1.4).round().clamp(1, 5)});
    if (good || rnd.nextBool()) {
      await run('routine.start', {'id': morning});
      for (var s = 0; s < 5; s++) {
        now += 240000;
        await run('routine.next', {'step': s});
      }
    }
    final ids = <String>[];
    for (var k = 0; k < (weekend ? 1 : 3); k++) {
      final n = rnd.nextInt(titles.length), t = titles[n];
      now += 60000;
      ids.add(
        await make('task', {
          'title': t.$1,
          'estimateMin': t.$2,
          'priority': t.$3,
          'projectId': projects[n],
          'scheduledDay': day,
          'tags': [if (t.$2 <= 15) 'quick'],
        }),
      );
    }
    await run('task.focus', {'ids': ids});
    now = real.at(day, 600);
    for (final (k, id) in ids.indexed) {
      if (k > 0 && !good) {
        await run('task.drop', {'id': id});
        continue;
      }
      await run('focus.start', {'taskId': id, 'plannedMin': 50, 'deep': k == 0});
      now += (25 + rnd.nextInt(26)) * 60000;
      await run('focus.finish', {'outcome': 'done', 'distractions': rnd.nextInt(4)});
      await run('task.complete', {'id': id});
      now += 1800000;
    }
    now = max(now, real.at(day, 1110));
    if (!weekend) {
      await run('work.log', {
        'kind': 'deep',
        'projectId': site,
        'startedAt': real.at(day, 540),
        'endedAt': real.at(day, 540 + 120 + rnd.nextInt(90)),
      });
    }
    if (rnd.nextDouble() < (good ? 0.55 : 0.2)) {
      await run('workout.log', {
        'minutes': 25 + rnd.nextInt(30),
        'kind': const ['run', 'strength', 'walk'][rnd.nextInt(3)],
        'effort': 2 + rnd.nextInt(3),
      });
    }
    await run('habit.log', {'id': water, 'value': (good ? 6 : 3) + rnd.nextInt(4)});
    if (rnd.nextDouble() < 0.7) await run('habit.log', {'id': tidy, 'value': good ? 10 : 4});
    now = max(now, real.at(day, 1290));
    if (good && page < 245) {
      page = min(246, page + 4 + rnd.nextInt(6));
      await run('reading.log', {'bookId': book, 'minutes': 12 + rnd.nextInt(20), 'position': page});
    }
    for (final (g, grp) in groups.indexed) {
      final base = g == 0 ? 80 : 45;
      await run('screen.manual', {
        'groupId': grp.id,
        'day': day,
        'minutes': i < 7 ? base + rnd.nextInt(20) : max(10, (base * (1 - 0.55 * i / days)).round() + rnd.nextInt(good ? 12 : 45)),
      });
      if (i == 8) await run('screen.group', {'id': grp.id, 'limitMin': base - 5});
    }
    if (i == 14 || i == 33) await run('milestone.set', {'id': ms[i == 14 ? 0 : 1], 'done': true});
    if (wd == 7) {
      await run('entity.update', {
        'type': 'goal',
        'id': run10,
        'patch': {'currentValue': 2 + 5.4 * i / days},
      });
      await run('review.save', {
        'weekStart': Day.weekStart(day),
        'wins': 'Kept the mornings calm.',
        'misses': 'Too many small tasks on one day.',
        'change': 'Leave Friday afternoon open.',
        'nextFocus': 'Website pages',
      });
    }
    now = max(now, real.at(day, 1320));
    if (rnd.nextDouble() < 0.7) await run('checkin.evening', {'note': 'A steady day.'});
  }

  // Today and the coming week.
  now = real.at(today, max(300, real.logicalMinuteOf(real.now()) - 90));
  await app.run('day.roll');
  await run('entity.update', {
    'type': 'goal',
    'id': read,
    'patch': {'currentValue': 2.0},
  });
  final plan = [
    ('Write the services page', site, 60, 3, 0, 570),
    ('Send invoice to the print shop', client, 15, 2, 0, null),
    ('Exercise sheet 5', course, 55, 2, 0, null), //
    ('Buy a birthday present', flat, 30, 1, 0, null),
    ('Test the site on an old phone', site, 45, 2, 1, 600),
    ('Prepare the monthly report', client, 90, 3, 1, null),
    ('Workshop dry run', client, 60, 2, 2, 840),
    ('Watch lecture 7', course, 45, 1, 3, null),
    ('Choose photos for the team page', site, 40, 1, 3, 660),
    ('Dentist appointment', flat, 45, 2, 4, 900),
    ('Write the launch email', site, 50, 2, null, null),
    ('Set up the backup', site, 35, 2, null, null),
    ('Call grandmother', flat, 20, 1, null, null),
    ('Compare train tickets', flat, 25, 1, null, null),
    ('Draft the pricing table', site, 60, 3, null, null),
    ('Clean the bike', flat, 30, 0, null, null), ('Read about sampling errors', course, 40, 1, null, null),
  ];
  final open = <String>[];
  for (final (title, project, est, prio, offset, at) in plan) {
    now += 1000;
    open.add(
      await make('task', {
        'title': title, 'projectId': project, 'estimateMin': est, 'priority': prio, //
        'scheduledDay': ?(offset == null ? null : Day.add(today, offset)), 'scheduledMin': ?at,
        if (title.contains('report')) 'dueDay': Day.add(today, 2),
        if (title.contains('Dentist')) 'locked': true,
        'energy': est >= 55 ? 'high' : (est <= 20 ? 'low' : 'medium'),
      }),
    );
  }
  for (final t in ['Idea: shared calendar for the family', 'Ask about the parking space', 'Look up the museum hours']) {
    await make('task', {'title': t});
  }
  for (var i = 0; i < extraTasks; i++) {
    final t = titles[i % titles.length];
    await make('task', {
      'title': '${t.$1} ${i + 1}',
      'estimateMin': t.$2,
      'priority': i % 4,
      'projectId': projects[i % projects.length],
      'scheduledDay': ?(i.isEven ? null : Day.add(today, i % 28)),
    });
  }
  await run('task.focus', {'ids': open.take(3).toList()});
  await make('timeBlock', {'day': today, 'startMin': 720, 'endMin': 765, 'title': 'Lunch', 'kind': 'personal'});
  await make('timeBlock', {
    'day': Day.add(today, 1),
    'startMin': 780,
    'endMin': 840,
    'title': 'Team meeting',
    'kind': 'event',
    'locked': true,
  });
  await run('habit.log', {'id': water, 'value': 3});
  final woke = min(real.at(today, 410), now - 600000);
  await run('sleep.log', {'bedAt': woke - 475 * 60000, 'wakeAt': woke, 'asleepMin': 462});
  await run('habit.log', {'id': pages, 'value': 6});
  await app.run('habit.log', {'id': move, 'value': 1}).then((_) {}, onError: (_) {});
  app.clock = real;
  await app.run('day.roll');
  final open2 = [for (final m in await app.store.list<Milestone>(where: 'done_at IS NULL', order: 'sort_order')) m];
  for (var i = 1; i < open2.length; i++) {
    if (open2[i].goalId != open2[i - 1].goalId) continue;
    await app.run('entity.update', {
      'type': 'milestone',
      'id': open2[i].id,
      'patch': {
        'dependsOn': [open2[i - 1].id],
      },
    });
  }
  await app.run('rule.save', {
    'name': 'Deep work after the morning',
    'trigger': 'routineDone',
    'triggerArgs': {'routineId': morning},
    'action': 'startFocus',
    'actionArgs': {'plannedMin': 50},
  });
  await app.run('rule.save', {
    'name': 'Plan the first step',
    'trigger': 'landing',
    'action': 'createTask',
    'actionArgs': {'title': 'Lay out clothes for sport', 'inDays': 1},
  });
}
