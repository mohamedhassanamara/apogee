import 'dart:convert';

import '../../domain/entities/entities.dart';
import '../errors.dart';
import '../store.dart';
import 'commands.dart';

/// Fields a person may edit directly. Anything with consequences (done, points, prices paid) has its own command.
const editable = <String, Set<String>>{
  'area': {'name', 'icon', 'color', 'module', 'sortOrder'},
  'goal': {
    'areaId',
    'title',
    'why',
    'identity',
    'unit',
    'mode',
    'startValue',
    'targetValue',
    'currentValue',
    'startDay',
    'deadline',
    'sortOrder',
  },
  'milestone': {'goalId', 'title', 'dueDay', 'dependsOn', 'sortOrder'},
  'project': {'areaId', 'goalId', 'title', 'notes', 'color', 'status', 'sortOrder'},
  'task': {
    'title',
    'notes',
    'cue',
    'areaId',
    'projectId',
    'goalId',
    'priority',
    'estimateMin',
    'energy',
    'dueDay',
    'scheduledDay',
    'scheduledMin',
    'locked', //
    'recurrence', 'tags', 'blockedBy', 'sortOrder',
  },
  'subtask': {'taskId', 'title', 'done', 'sortOrder'},
  'timeBlock': {'day', 'startMin', 'endMin', 'title', 'kind', 'taskId', 'locked', 'color'},
  'habit': {
    'areaId',
    'goalId',
    'title',
    'icon',
    'color',
    'type',
    'schedule',
    'days',
    'perWeek',
    'cue',
    'identity',
    'unit',
    'target',
    'minTarget',
    'minLabel',
    'source', //
    'reminderMin', 'sortOrder',
  },
  'routine': {'title', 'kind', 'trigger', 'triggerMin', 'days', 'enabled', 'remind', 'sortOrder'},
  'routineStep': {'routineId', 'title', 'durationSec', 'shortSec', 'hasTimer', 'optional', 'habitId', 'sortOrder'},
  'book': {'title', 'author', 'mode', 'totalPages', 'color', 'sortOrder'},
  'bookNote': {'bookId', 'kind', 'body', 'position'},
  'workout': {'kind', 'minutes', 'effort', 'notes'},
  'workSession': {'projectId', 'kind', 'notes', 'startedAt', 'endedAt'},
  'savedView': {'name', 'config', 'sortOrder'},
  'rule': {'name', 'enabled'},
};
const _creatable = {'area', 'project', 'milestone', 'subtask', 'timeBlock', 'routineStep', 'bookNote', 'savedView'};
const _deletable = {
  'area',
  'goal',
  'milestone',
  'project',
  'task',
  'subtask',
  'timeBlock',
  'habit',
  'routine',
  'routineStep',
  'book',
  'bookNote',
  'workout',
  'workSession', //
  'savedView', 'rule', 'focusSession', 'sleepLog', 'readingSession',
};

/// What disappears together with its parent.
const _children = <String, List<(String, String)>>{
  'task': [('subtask', 'taskId'), ('timeBlock', 'taskId')],
  'goal': [('milestone', 'goalId')],
  'routine': [('routineStep', 'routineId')],
  'book': [('bookNote', 'bookId')],
};

EntitySpec specFor(String type) {
  final s = entitySpecs[type];
  if (s == null || s.internal) throw InvalidInput('Unknown type $type', 'type');
  return s;
}

/// Applies a patch. With [base] (the values the editor started from) unrelated edits merge silently
/// and only a real clash on the same field is refused.
Future<Entity> patchEntity(
  Tx tx,
  String type,
  String id,
  Map<String, Object?> patch, {
  Map<String, Object?>? base,
  int? revision,
  bool trusted = false,
}) async {
  final spec = specFor(type);
  final e = await tx.store.getByType(type, id);
  if (e == null || e.deletedAt != null) throw NotFound('$type $id');
  final clean = trusted ? patch : validatePatch(spec, patch, allowed: editable[type] ?? const {});
  final now = e.toJson();
  if (revision != null && revision != e.revision) {
    final clash = <String, ({Object? current, Object? wanted})>{};
    clean.forEach((k, v) {
      final untouched = base != null && base.containsKey(k) && jsonEncode(base[k]) == jsonEncode(now[k]);
      if (!untouched && jsonEncode(now[k]) != jsonEncode(v)) clash[k] = (current: now[k], wanted: v);
    });
    if (clash.isNotEmpty) throw Conflict(type, id, e.revision, clash);
  }
  await checkRefs(tx, spec, clean);
  return tx.put(spec.fromJson({...now, ...clean}));
}

Future<void> checkRefs(Tx tx, EntitySpec spec, Map<String, Object?> data) async {
  for (final e in data.entries) {
    final ref = spec.fields[e.key]?.ref;
    if (ref == null || e.value == null) continue;
    final target = await tx.store.getByType(ref, e.value! as String);
    if (target == null || target.deletedAt != null) throw InvalidInput('${e.key} points to something that does not exist', e.key);
  }
}

/// Builds a new entity from user data, with defaults from the schema.
Future<T> createEntity<T extends Entity>(Tx tx, Map<String, Object?> data, {String? id, Set<String>? extra}) async {
  final type = EntityStore.typeOf<T>();
  final spec = specFor(type);
  final clean = validatePatch(spec, data, allowed: {...?editable[type], ...?extra});
  spec.fields.forEach((k, f) {
    if (f.required && clean[k] == null) throw InvalidInput('$k is required', k);
  });
  await checkRefs(tx, spec, clean);
  if (id != null && (id.length > 80 || id.isEmpty)) throw const InvalidInput('Invalid id', 'id');
  if (id != null && await tx.store.getByType(type, id) != null) throw const InvalidInput('This id already exists', 'id');
  return tx.put(spec.fromJson({...clean, 'id': id ?? tx.newId()}) as T);
}

Future<void> trashWithChildren(Tx tx, Entity e) async {
  await tx.trash(e);
  for (final (type, field) in _children[e.entityType] ?? const <(String, String)>[]) {
    for (final c in await tx.store.listByType(type, where: '${columnOf(field)} = ?', args: [e.id])) {
      await tx.trash(c);
    }
  }
}

void registerEntities(Map<String, CommandSpec> r) {
  r['entity.create'] = CommandSpec((tx, a) async {
    final type = a.str('type');
    if (!_creatable.contains(type)) throw InvalidInput('$type has its own way to be created', 'type');
    final data = a.map('data'), id = a.optStr('id');
    tx.say('Created');
    final e = switch (type) {
      'area' => await createEntity<Area>(tx, data, id: id),
      'project' => await createEntity<Project>(tx, data, id: id),
      'milestone' => await createEntity<Milestone>(tx, data, id: id),
      'subtask' => await createEntity<Subtask>(tx, data, id: id),
      'timeBlock' => await _block(tx, data, id),
      'routineStep' => await createEntity<RoutineStep>(tx, data, id: id),
      'bookNote' => await createEntity<BookNote>(tx, data, id: id),
      'savedView' => await createEntity<SavedView>(tx, data, id: id),
      _ => throw InvalidInput('$type has its own way to be created', 'type'),
    };
    return e.toJson();
  });

  r['entity.update'] = CommandSpec((tx, a) async {
    final base = a.raw['base'] is Map ? a.map('base') : null;
    final e = await patchEntity(tx, a.str('type'), a.str('id'), a.map('patch'), base: base, revision: a.optInt('revision'));
    if (e is TimeBlock && e.endMin <= e.startMin) throw const InvalidInput('A block must end after it starts', 'endMin');
    if (e is Task) await _checkTask(tx, e);
    if (e is Milestone && e.dependsOn.isNotEmpty && await _milestoneWaits(tx, e)) {
      throw const InvalidInput('These milestones would wait for each other', 'dependsOn');
    }
    if (e is Goal && e.mode == GoalMode.manual && e.status == GoalStatus.active) {
      final reached = e.targetValue >= e.startValue ? e.currentValue >= e.targetValue : e.currentValue <= e.targetValue;
      if (reached && e.targetValue != e.startValue && (a.map('patch')).containsKey('currentValue')) {
        tx.emit('goalReached', {'id': e.id, 'title': e.title});
      }
    }
    tx.say('Changes saved');
    return e.toJson();
  });

  r['entity.updateMany'] = CommandSpec((tx, a) async {
    final ids = a.strings('ids', max: 5000), patch = a.map('patch'), type = a.str('type');
    for (final id in ids) {
      final e = await patchEntity(tx, type, id, patch);
      if (e is Task) await _checkTask(tx, e);
    }
    tx.say('{n, plural, one{# item changed} other{# items changed}}', {'n': ids.length});
    return ids.length;
  });

  r['entity.delete'] = CommandSpec((tx, a) async {
    final type = a.str('type');
    if (!_deletable.contains(type)) throw InvalidInput('$type cannot be deleted', 'type');
    final ids = a.raw['ids'] != null ? a.strings('ids') : [a.str('id')];
    for (final id in ids) {
      final e = await tx.store.getByType(type, id);
      if (e != null && e.deletedAt == null) await trashWithChildren(tx, e);
    }
    tx.say('{n, plural, one{Moved to trash} other{# items moved to trash}}', {'n': ids.length});
    return ids.length;
  });

  r['entity.restore'] = CommandSpec((tx, a) async {
    final type = a.str('type');
    final e = await tx.store.getByType(specFor(type).name, a.str('id')) ?? (throw NotFound(type));
    final at = e.deletedAt;
    if (at == null) return e.toJson();
    final back = await tx.put(specFor(type).fromJson({...e.toJson(), 'deletedAt': null}));
    for (final (childType, field) in _children[type] ?? const <(String, String)>[]) {
      for (final c in await tx.store.listByType(
        childType,
        deleted: true,
        where: '${columnOf(field)} = ? AND deleted_at = ?',
        args: [e.id, at],
      )) {
        await tx.put(specFor(childType).fromJson({...c.toJson(), 'deletedAt': null}));
      }
    }
    tx.say('Restored');
    return back.toJson();
  });

  r['settings.set'] = CommandSpec((tx, a) async {
    final key = a.str('key');
    if (tx.origin != 'phone' && !_laptopKeys.contains(key)) throw const NotAllowed('This setting can only be changed on the phone.');
    try {
      await tx.settings.set(key, a.raw['value']);
    } on ArgumentError {
      throw InvalidInput('Invalid value for $key', key);
    }
    tx
      ..undoable = false
      ..emit('settings', {'key': key});
    return null;
  });
}

const _laptopKeys = {'peak', 'workStart', 'workEnd', 'workDays', 'bufferMin'};

Future<TimeBlock> _block(Tx tx, Map<String, Object?> data, String? id) async {
  final b = await createEntity<TimeBlock>(tx, data, id: id);
  if (b.endMin <= b.startMin || b.startMin < 0 || b.endMin > 2880) throw const InvalidInput('A block must end after it starts', 'endMin');
  return b;
}

Future<void> _checkTask(Tx tx, Task t) async {
  if (t.priority < 0 || t.priority > 3) throw const InvalidInput('priority must be 0 to 3', 'priority');
  if (t.estimateMin != null && (t.estimateMin! < 1 || t.estimateMin! > 1440)) {
    throw const InvalidInput('estimate must be 1 to 1440 minutes', 'estimateMin');
  }
  if (t.scheduledMin != null && (t.scheduledMin! < 0 || t.scheduledMin! >= 1440)) {
    throw const InvalidInput('scheduledMin must be within a day', 'scheduledMin');
  }
  if (t.blockedBy.isNotEmpty && await _waitsFor(tx, t.blockedBy, t.id)) {
    throw const InvalidInput('These tasks would wait for each other', 'blockedBy');
  }
}

Future<bool> _milestoneWaits(Tx tx, Milestone m) async {
  final seen = <String>{}, todo = [...m.dependsOn];
  while (todo.isNotEmpty) {
    final id = todo.removeLast();
    if (id == m.id) return true;
    if (seen.add(id)) todo.addAll((await tx.store.get<Milestone>(id))?.dependsOn ?? const []);
  }
  return false;
}

Future<void> checkTask(Tx tx, Task t) => _checkTask(tx, t);

Future<bool> _waitsFor(Tx tx, List<String> from, String target) async {
  final seen = <String>{}, todo = [...from];
  while (todo.isNotEmpty) {
    final id = todo.removeLast();
    if (id == target) return true;
    if (!seen.add(id)) continue;
    todo.addAll((await tx.store.get<Task>(id))?.blockedBy ?? const []);
  }
  return false;
}
