import 'dart:convert';

import '../entities/entities.dart';
import '../msg.dart';
import '../time/day.dart';

/// Reads a plan written by any AI assistant. Nothing is created here: the result is a preview with clear problems.
class AiPlan {
  AiPlan(this.projects, this.goals, this.tasks, this.habits, this.routines, this.problems);
  final List<Map<String, Object?>> projects, goals, tasks, habits, routines;
  final List<({bool blocking, Msg message})> problems;
  int get count => projects.length + goals.length + tasks.length + habits.length + routines.length;
  bool get ok => count > 0 && !problems.any((p) => p.blocking);

  Map<String, Object?> toJson() => {
    'ok': ok,
    'projects': projects,
    'goals': goals,
    'tasks': tasks,
    'habits': habits,
    'routines': routines,
    'problems': [
      for (final p in problems) {'blocking': p.blocking, 'message': p.message.toJson()},
    ],
  };

  static const maxItems = 300;

  static AiPlan parse(String input, {required String today}) {
    final problems = <({bool blocking, Msg message})>[];
    void block(String t, [Map<String, Object>? a]) => problems.add((blocking: true, message: Msg(t, a)));
    void warn(String t, [Map<String, Object>? a]) => problems.add((blocking: false, message: Msg(t, a)));
    AiPlan empty() => AiPlan([], [], [], [], [], problems);

    // Assistants like to wrap JSON in prose or code fences.
    final a = input.indexOf('{'), b = input.lastIndexOf('}');
    if (a < 0 || b <= a) {
      block('No JSON found. Paste the whole answer, including the curly brackets.');
      return empty();
    }
    final Object? raw;
    try {
      raw = jsonDecode(input.substring(a, b + 1));
    } on FormatException catch (e) {
      block('The JSON is not complete or has a mistake near position {n}.', {'n': (e.offset ?? 0) + a});
      return empty();
    }
    if (raw is! Map) {
      block('The JSON must be an object with lists such as "tasks".');
      return empty();
    }
    const known = {'goals', 'projects', 'tasks', 'habits', 'routines', 'version'};
    for (final k in raw.keys) {
      if (!known.contains(k)) warn('"{key}" is not known and will be left out.', {'key': '$k'});
    }
    List<Map<String, Object?>> read(String key) {
      final v = raw is Map ? raw[key] : null;
      if (v == null) return [];
      if (v is! List) {
        block('"{key}" must be a list.', {'key': key});
        return [];
      }
      return [
        for (final e in v)
          if (e is Map) e.cast<String, Object?>() else if (e is String) {'title': e},
      ];
    }

    String? text(Map<String, Object?> m, String k, [int max = 500]) {
      final v = m[k];
      if (v is! String || v.trim().isEmpty) return null;
      final s = v.trim();
      return s.length > max ? s.substring(0, max) : s;
    }

    int? minutes(Object? v, int max) => v is num && v > 0 ? v.round().clamp(1, max) : null;
    String? day(Map<String, Object?> m, String k, String item) {
      final v = m[k];
      if (v == null || v == '') return null;
      if (v is String && Day.isValid(v)) {
        if (v.compareTo(today) < 0) warn('"{item}": {date} is in the past.', {'item': item, 'date': v});
        return v;
      }
      warn('"{item}": the date "{date}" was not understood and is left out.', {'item': item, 'date': '$v'});
      return null;
    }

    int? clock(Object? v) {
      final m = v is String ? RegExp(r'^([01]?\d|2[0-3]):([0-5]\d)$').firstMatch(v.trim()) : null;
      return m == null ? null : int.parse(m[1]!) * 60 + int.parse(m[2]!);
    }

    final goals = <Map<String, Object?>>[],
        projects = <Map<String, Object?>>[],
        tasks = <Map<String, Object?>>[],
        habits = <Map<String, Object?>>[],
        routines = <Map<String, Object?>>[];
    var nameless = 0;
    for (final g in read('goals')) {
      final title = text(g, 'title', 200);
      if (title == null) {
        nameless++;
        continue;
      }
      final target = g['target'];
      final ms = g['milestones'];
      final milestones = <Map<String, Object?>>[
        if (ms is List)
          for (final m in ms)
            if (m is String && m.trim().isNotEmpty)
              {'title': m.trim()}
            else if (m is Map && text(m.cast(), 'title') != null)
              {'title': text(m.cast(), 'title', 200), 'dueDay': ?day(m.cast(), 'due', title)},
      ];
      final deadline = day(g, 'deadline', title);
      goals.add({
        'title': title,
        'why': text(g, 'why', 2000) ?? '',
        if (deadline != null && deadline.compareTo(today) > 0) 'deadline': deadline,
        if (target is num && target > 0) ...{'targetValue': target.toDouble(), 'unit': text(g, 'unit', 40) ?? ''},
        'mode': target is num && target > 0 ? 'manual' : (milestones.isNotEmpty ? 'milestones' : 'tasks'),
        'milestones': milestones,
      });
    }
    for (final p in read('projects')) {
      final title = text(p, 'title', 200);
      title == null ? nameless++ : projects.add({'title': title, 'notes': text(p, 'notes', 5000) ?? '', 'goal': ?text(p, 'goal')});
    }
    final projectNames = {for (final p in projects) p['title']};
    for (final t in read('tasks')) {
      final title = text(t, 'title');
      if (title == null) {
        nameless++;
        continue;
      }
      final project = text(t, 'project', 200);
      if (project != null && projectNames.add(project)) projects.add({'title': project, 'notes': ''});
      final on = day(t, 'day', title), at = clock(t['time']);
      final sub = t['subtasks'];
      tasks.add({
        'title': title,
        'notes': text(t, 'notes', 5000) ?? '',
        'project': ?project,
        'estimateMin': ?minutes(t['minutes'], 960),
        if (t['priority'] is num) 'priority': (t['priority']! as num).round().clamp(0, 3),
        if (Energy.values.any((e) => e.name == t['energy'])) 'energy': t['energy'],
        'dueDay': ?day(t, 'due', title),
        'scheduledDay': ?on,
        if (on != null && at != null) 'scheduledMin': at,
        'subtasks': [
          if (sub is List)
            for (final s in sub.take(50))
              if (s is String && s.trim().isNotEmpty) s.trim(),
        ],
      });
    }
    for (final h in read('habits')) {
      final title = text(h, 'title', 200);
      if (title == null) {
        nameless++;
        continue;
      }
      final per = h['perWeek'], target = h['target'];
      habits.add({
        'title': title,
        'cue': text(h, 'cue', 200) ?? '',
        if (per is num && per >= 1 && per < 7) ...{'schedule': 'perWeek', 'perWeek': per.round()},
        if (target is num && target > 1) ...{
          'type': 'count',
          'target': target.toDouble(),
          'unit': text(h, 'unit', 40) ?? '',
          'minTarget': 1.0,
        },
      });
    }
    if (habits.length > 3) warn('{n} habits at once is a lot. Three at most work best at the start.', {'n': habits.length});
    for (final r in read('routines')) {
      final title = text(r, 'title', 200);
      if (title == null) {
        nameless++;
        continue;
      }
      final st = r['steps'];
      final steps = [
        if (st is List)
          for (final s in st.take(40))
            if (s is String && s.trim().isNotEmpty)
              {'title': s.trim(), 'durationSec': 300}
            else if (s is Map && text(s.cast(), 'title') != null)
              {'title': text(s.cast(), 'title', 200), 'durationSec': (minutes(s['minutes'], 240) ?? 5) * 60},
      ];
      if (steps.isEmpty) {
        warn('Routine "{item}" has no steps and is left out.', {'item': title});
        continue;
      }
      routines.add({'title': title, 'kind': RoutineKind.values.any((k) => k.name == r['kind']) ? r['kind'] : 'custom', 'steps': steps});
    }
    if (nameless > 0) warn('{n, plural, one{# item has} other{# items have}} no title and will be left out.', {'n': nameless});
    final plan = AiPlan(projects, goals, tasks, habits, routines, problems);
    if (plan.count > maxItems) block('This plan has {n} items. The limit is {max}.', {'n': plan.count, 'max': maxItems});
    if (plan.count == 0 && !problems.any((p) => p.blocking)) block('Nothing to import was found.');
    return plan;
  }

  static String prompt(String today) =>
      '''
Help me plan. First ask me up to five short questions about what I want to get done. Then answer with ONE JSON object and nothing else.

Today is $today. Dates are YYYY-MM-DD, times are HH:MM (24 hours). Leave out any field you do not know. Keep it realistic: at most 3 goals, at most 3 habits, and tasks of 15 to 90 minutes.

{
  "goals": [{"title": "", "why": "", "deadline": "YYYY-MM-DD", "target": 100, "unit": "pages", "milestones": [{"title": "", "due": "YYYY-MM-DD"}]}],
  "projects": [{"title": "", "notes": "", "goal": "title of a goal above"}],
  "tasks": [{"title": "", "project": "title of a project", "minutes": 45, "priority": 0, "energy": "low|medium|high", "due": "YYYY-MM-DD", "day": "YYYY-MM-DD", "time": "HH:MM", "notes": "", "subtasks": [""]}],
  "habits": [{"title": "", "cue": "after coffee", "perWeek": 3, "target": 20, "unit": "pages"}],
  "routines": [{"title": "", "kind": "morning|evening|workStart|workShutdown|custom", "steps": [{"title": "", "minutes": 5}]}]
}

"priority" goes from 0 (none) to 3 (high).''';
}
