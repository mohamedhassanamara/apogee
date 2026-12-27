import '../../domain/automation/ai_plan.dart';
import '../../domain/entities/entities.dart';
import '../errors.dart';
import '../settings.dart';
import 'commands.dart';
import 'entity_commands.dart';
import 'task_commands.dart';

const backupFormat = 'apogee-backup';

void registerImport(Map<String, CommandSpec> r) {
  // The whole plan is one command, so one undo removes all of it.
  r['ai.import'] = CommandSpec((tx, a) async {
    final plan = AiPlan.parse(a.str('text', max: 500000), today: tx.today);
    if (!plan.ok) throw const InvalidInput('This plan still has problems', 'text');
    final skip = a.raw['skip'] is List ? (a.raw['skip']! as List).whereType<String>().toSet() : const <String>{};
    bool use(String kind, int i) => !skip.contains('$kind:$i');
    String norm(Object? s) => '$s'.trim().toLowerCase();
    var n = 0;

    final goalIds = <String, String>{for (final g in await tx.store.list<Goal>()) norm(g.title): g.id};
    for (final (i, g) in plan.goals.indexed) {
      if (!use('goals', i)) continue;
      final goal = await createEntity<Goal>(tx, {...g, 'startDay': tx.today}..remove('milestones'));
      goalIds[norm(goal.title)] = goal.id;
      n++;
      for (final (k, m) in (g['milestones']! as List).indexed) {
        await createEntity<Milestone>(tx, {...(m as Map).cast<String, Object?>(), 'goalId': goal.id, 'sortOrder': k.toDouble()});
      }
    }
    final projectIds = <String, String>{for (final p in await tx.store.list<Project>()) norm(p.title): p.id};
    for (final (i, p) in plan.projects.indexed) {
      if (!use('projects', i) || projectIds.containsKey(norm(p['title']))) continue;
      final project = await createEntity<Project>(tx, {...p, 'goalId': ?goalIds[norm(p['goal'])]}..remove('goal'));
      projectIds[norm(project.title)] = project.id;
      n++;
    }
    for (final (i, t) in plan.tasks.indexed) {
      if (!use('tasks', i)) continue;
      final d = {...t}
        ..remove('project')
        ..remove('subtasks');
      await createTask(tx, {...d, 'projectId': ?projectIds[norm(t['project'])]}, subtasks: (t['subtasks']! as List).cast<String>());
      n++;
    }
    for (final (i, h) in plan.habits.indexed) {
      if (!use('habits', i)) continue;
      await createEntity<Habit>(tx, {...h, 'startDay': tx.today, 'sortOrder': 1000.0 + i}, extra: {'startDay'});
      n++;
    }
    for (final (i, x) in plan.routines.indexed) {
      if (!use('routines', i)) continue;
      final routine = await createEntity<Routine>(tx, {'title': x['title'], 'kind': x['kind']});
      for (final (k, s) in (x['steps']! as List).indexed) {
        await createEntity<RoutineStep>(tx, {...(s as Map).cast<String, Object?>(), 'routineId': routine.id, 'sortOrder': k.toDouble()});
      }
      n++;
    }
    if (n == 0) throw const InvalidInput('Nothing is selected', 'skip');
    tx.say('{n, plural, one{Imported # item} other{Imported # items}}', {'n': n});
    return n;
  });

  // Replaces everything. Only from the phone, after a confirmation there.
  r['data.import'] = CommandSpec((tx, a) async {
    final data = a.map('backup');
    if (data['format'] != backupFormat || data['version'] != 1 || data['entities'] is! Map) {
      throw const InvalidInput('This is not an Apogee backup', 'backup');
    }
    final entities = (data['entities']! as Map).cast<String, Object?>();
    final parsed = <Entity>[];
    for (final e in entities.entries) {
      final spec = entitySpecs[e.key];
      if (spec == null || spec.internal || e.value is! List) throw InvalidInput('Unknown content "${e.key}" in this backup', 'backup');
      try {
        for (final row in e.value! as List) {
          parsed.add(spec.fromJson((row as Map).cast<String, Object?>()));
        }
      } catch (_) {
        throw InvalidInput('"${e.key}" in this backup is damaged', 'backup');
      }
    }
    await eraseAll(tx);
    for (final e in parsed) {
      await tx.store.write(e);
    }
    final settings = data['settings'];
    if (settings is Map) {
      for (final e in settings.entries) {
        if (_deviceOnly.contains(e.key)) continue;
        if (Settings.valid(e.key as String, e.value)) await tx.settings.set(e.key as String, e.value);
      }
    }
    tx
      ..undoable = false
      ..emit('restored');
    return parsed.length;
  }, laptop: false);

  r['data.wipe'] = CommandSpec((tx, a) async {
    await eraseAll(tx, browsers: true);
    await tx.store.db.customStatement('DELETE FROM settings');
    await tx.settings.load();
    tx
      ..undoable = false
      ..emit('wiped');
    return null;
  }, laptop: false);
}

/// Really everything: rows, settings and the free pages of the database file they were written on.
/// What lives outside the database (alarms, reminders, shields, App Group) follows the 'wiped' event.
Future<void> wipeAll(AppCommands app) async {
  await app.run('data.wipe');
  await app.run('day.roll');
  await app.store.db.customStatement('VACUUM');
  await app.store.db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
}

/// Belongs to one device and never travels in a backup.
const _deviceOnly = {
  'faceId',
  'healthOn',
  'healthToLaptop',
  'notesToLaptop',
  'screenOn',
  'serverNoticeSeen',
  'notifyOn',
  'notesPlanned',
  'notesSent',
  'healthSince',
  'wakeCheckedDay',
};

Future<void> eraseAll(Tx tx, {bool browsers = false}) async {
  for (final s in entitySpecs.values) {
    if (s.name == 'pairedBrowser' && !browsers) continue;
    await tx.store.db.customUpdate('DELETE FROM ${s.table}', updates: {tx.store.db.tablesByName[s.table]!});
  }
}

/// Everything, as plain JSON. [includePrivate] is off for copies that leave through the laptop.
Future<Map<String, Object?>> exportBackup(AppCommands app, {bool includePrivate = true}) async => {
  'format': backupFormat,
  'version': 1,
  'exportedAt': app.clock.now(),
  if (!includePrivate) 'withoutNotes': true,
  'settings': app.settings.current.toJson(),
  'entities': <String, Object?>{
    for (final s in entitySpecs.values)
      if (!s.internal)
        s.name: [
          for (final e in await app.store.listByType(s.name, deleted: true)) includePrivate ? e.toJson() : publicJson(e.toJson(), s),
        ],
  },
};

/// Hides journal text. Applied to everything the laptop receives unless the switch on the phone is on.
Map<String, Object?> publicJson(Map<String, Object?> j, EntitySpec spec) => {
  for (final e in j.entries) e.key: (spec.fields[e.key]?.private ?? false) ? '' : e.value,
};

String csvOf(List<List<Object?>> rows) => rows
    .map(
      (r) => r
          .map((v) {
            var s = v?.toString() ?? '';
            // A leading = + - @ would run as a formula in spreadsheet apps.
            if (v is String && RegExp(r'^[=+\-@\t\r]').hasMatch(s)) s = "'$s";
            return s.contains(RegExp('[",\n\r]')) ? '"${s.replaceAll('"', '""')}"' : s;
          })
          .join(','),
    )
    .join('\r\n');

Future<String> tasksCsv(AppCommands app) async {
  final projects = {for (final p in await app.store.list<Project>()) p.id: p.title};
  return csvOf([
    ['title', 'status', 'priority', 'project', 'tags', 'estimate_min', 'actual_min', 'scheduled_day', 'due_day', 'completed_day', 'notes'],
    for (final t in await app.store.list<Task>(order: 'sort_order'))
      [
        t.title,
        t.status.name,
        t.priority,
        projects[t.projectId],
        t.tags.join(' '),
        t.estimateMin,
        t.actualMin,
        t.scheduledDay,
        t.dueDay,
        t.completedDay,
        t.notes,
      ],
  ]);
}

Future<String> habitsCsv(AppCommands app) async {
  final habits = {for (final h in await app.store.list<Habit>()) h.id: h};
  return csvOf([
    ['habit', 'day', 'value', 'unit', 'level'],
    for (final l in await app.store.list<HabitLog>(order: 'logical_day'))
      if (habits[l.habitId] != null) [habits[l.habitId]!.title, l.logicalDay, l.value, habits[l.habitId]!.unit, l.level.name],
  ]);
}
