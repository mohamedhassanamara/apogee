import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/entities/entities.dart';
import 'db/database.dart';

String _snake(String s) => s.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

final Map<String, String> _columns = {
  for (final s in entitySpecs.values)
    for (final f in s.fields.keys) f: _snake(f),
  'id': 'id',
  'createdAt': 'created_at',
  'updatedAt': 'updated_at',
  'revision': 'revision',
  'deletedAt': 'deleted_at',
};
const _base = ['id', 'createdAt', 'updatedAt', 'revision', 'deletedAt'];

String columnOf(String field) => _columns[field]!;

Object? _toSql(FieldKind? kind, Object? v) => switch (v) {
  null => null,
  final bool b => b ? 1 : 0,
  final List<Object?> l => jsonEncode(l),
  final Map<Object?, Object?> m => jsonEncode(m),
  final int i when kind == FieldKind.double => i.toDouble(),
  _ => v,
};

/// Generic reads and writes for every entity, driven by the generated specs.
class EntityStore {
  EntityStore(this.db);
  final AppDatabase db;

  static EntitySpec specOf(String type) => entitySpecs[type] ?? (throw ArgumentError('Unknown entity $type'));
  static String typeOf<T extends Entity>() => _types[T]!;
  static final Map<Type, String> _types = {
    Area: 'area',
    Goal: 'goal',
    Season: 'season',
    Milestone: 'milestone',
    Project: 'project',
    Task: 'task',
    Subtask: 'subtask',
    TimeBlock: 'timeBlock',
    Habit: 'habit', //
    HabitLog: 'habitLog',
    Routine: 'routine',
    RoutineStep: 'routineStep',
    RoutineRun: 'routineRun',
    SleepPlan: 'sleepPlan',
    SleepLog: 'sleepLog',
    FocusSession: 'focusSession',
    ScreenGroup: 'screenGroup',
    ScreenSample: 'screenSample',
    ScreenPass: 'screenPass',
    Urge: 'urge',
    Book: 'book',
    BookNote: 'bookNote',
    ReadingSession: 'readingSession', Workout: 'workout', WorkSession: 'workSession', CheckIn: 'checkIn', Review: 'review', Quest: 'quest',
    StationModule: 'stationModule',
    ShopItem: 'shopItem',
    Achievement: 'achievement',
    DaySummary: 'daySummary',
    SavedView: 'savedView',
    Rule: 'rule',
    RuleRun: 'ruleRun', LedgerEntry: 'ledgerEntry', PairedBrowser: 'pairedBrowser', AppliedOperation: 'appliedOperation',
  };

  static Entity decode(EntitySpec spec, Map<String, Object?> row) {
    final j = <String, Object?>{for (final b in _base) b: row[_columns[b]]};
    spec.fields.forEach((name, f) {
      final v = row[_columns[name]];
      j[name] = v is String && (f.kind == FieldKind.strings || f.kind == FieldKind.ints || f.kind == FieldKind.json) ? jsonDecode(v) : v;
    });
    return spec.fromJson(j);
  }

  Selectable<T> query<T extends Entity>({
    String where = '1',
    List<Object?> args = const [],
    String? order,
    int? limit,
    bool deleted = false,
  }) {
    final spec = specOf(typeOf<T>());
    final sql =
        'SELECT * FROM ${spec.table} WHERE ${deleted ? '' : 'deleted_at IS NULL AND '}($where)${order == null ? '' : ' ORDER BY $order'}${limit == null ? '' : ' LIMIT $limit'}';
    return db
        .customSelect(sql, variables: [for (final a in args) Variable(a)], readsFrom: {db.tablesByName[spec.table]!})
        .map((r) => decode(spec, r.data) as T);
  }

  Future<List<T>> list<T extends Entity>({
    String where = '1',
    List<Object?> args = const [],
    String? order,
    int? limit,
    bool deleted = false,
  }) => query<T>(where: where, args: args, order: order, limit: limit, deleted: deleted).get();

  Stream<List<T>> watch<T extends Entity>({String where = '1', List<Object?> args = const [], String? order, int? limit}) =>
      query<T>(where: where, args: args, order: order, limit: limit).watch();

  Future<T?> get<T extends Entity>(String id, {bool deleted = false}) async =>
      (await list<T>(where: 'id = ?', args: [id], deleted: deleted)).firstOrNull;

  Future<Entity?> getByType(String type, String id) async {
    final spec = specOf(type);
    final r = await db.customSelect('SELECT * FROM ${spec.table} WHERE id = ?', variables: [Variable(id)]).getSingleOrNull();
    return r == null ? null : decode(spec, r.data);
  }

  Future<List<Entity>> listByType(String type, {bool deleted = false, String? where, List<Object?> args = const []}) async {
    final spec = specOf(type);
    final conditions = [if (!deleted) 'deleted_at IS NULL', if (where != null) '($where)'];
    final r = await db
        .customSelect(
          'SELECT * FROM ${spec.table}${conditions.isEmpty ? '' : ' WHERE ${conditions.join(' AND ')}'}',
          variables: [for (final a in args) Variable(a)],
        )
        .get();
    return [for (final x in r) decode(spec, x.data)];
  }

  Future<void> write(Entity e) async {
    final spec = specOf(e.entityType);
    final j = e.toJson();
    await db.customInsert(
      'INSERT OR REPLACE INTO ${spec.table} (${j.keys.map(columnOf).join(', ')}) VALUES (${List.filled(j.length, '?').join(', ')})',
      variables: [for (final k in j.keys) Variable(_toSql(spec.fields[k]?.kind, j[k]))],
      updates: {db.tablesByName[spec.table]!},
    );
  }

  /// Physical removal, only for undo of a creation, trash expiry and wiping.
  Future<void> erase(String type, String id) async {
    final spec = specOf(type);
    await db.customUpdate('DELETE FROM ${spec.table} WHERE id = ?', variables: [Variable(id)], updates: {db.tablesByName[spec.table]!});
  }

  Future<num> scalar(String sql, [List<Object?> args = const []]) async {
    final r = await db.customSelect(sql, variables: [for (final a in args) Variable(a)]).getSingleOrNull();
    return (r?.data.values.first as num?) ?? 0;
  }

  Future<List<Map<String, Object?>>> rows(String sql, [List<Object?> args = const []]) async => [
    for (final r in await db.customSelect(sql, variables: [for (final a in args) Variable(a)]).get()) r.data,
  ];
}
