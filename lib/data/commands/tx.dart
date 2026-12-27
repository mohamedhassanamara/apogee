import '../../domain/entities/entities.dart';
import '../../domain/msg.dart';
import '../../domain/time/day.dart';
import '../errors.dart';
import '../settings.dart';
import '../store.dart';

class Change {
  Change(this.type, this.id, this.before, this.after);
  final String type, id;
  final Map<String, Object?>? before;
  Map<String, Object?>? after;
  Map<String, Object?> toJson() => {'type': type, 'id': id, 'before': before, 'after': after};
  static Change fromJson(Map<String, Object?> j) => Change(
    j['type']! as String,
    j['id']! as String,
    (j['before'] as Map?)?.cast<String, Object?>(),
    (j['after'] as Map?)?.cast<String, Object?>(),
  );
}

/// Something worth showing: XP, a level, a finished quest.
class GameEvent {
  const GameEvent(this.kind, [this.data = const {}]);
  final String kind;
  final Map<String, Object?> data;
  Map<String, Object?> toJson() => {'kind': kind, ...data};
}

/// One running command. All writes pass here, which records before and after images for undo and live sync.
class Tx {
  Tx(this.store, this.settings, this.clock, this.now, this.newId, this.origin);
  final EntityStore store;
  final SettingsStore settings;
  final LogicalClock clock;
  final int now;
  final String Function() newId;
  final String origin;

  final Map<String, Change> changes = {};
  final List<GameEvent> events = [];
  final Set<String> touchedDays = {};
  String label = '';
  Map<String, Object>? labelArgs;

  /// False for timers, imports from sensors and maintenance: undoing them would make no sense.
  bool undoable = true;

  String get today => clock.dayOf(now);
  Settings get prefs => settings.current;

  void say(String text, [Map<String, Object>? args]) {
    label = text;
    labelArgs = args;
  }

  void emit(String kind, [Map<String, Object?> data = const {}]) => events.add(GameEvent(kind, data));

  Msg get message => Msg(label, labelArgs);

  Future<T> need<T extends Entity>(Object? id) async {
    if (id is! String) throw const InvalidInput('Missing id', 'id');
    return await store.get<T>(id) ?? (throw NotFound('${EntityStore.typeOf<T>()} $id'));
  }

  Future<T> put<T extends Entity>(T e) async {
    final key = '${e.entityType}:${e.id}';
    final known = changes[key];
    final current = known != null ? known.after : (await store.getByType(e.entityType, e.id))?.toJson();
    final j = e.toJson();
    if (current != null && _same(current, j)) return e;
    final revision = (current?['revision'] as int? ?? 0) + 1;
    final saved = entitySpecs[e.entityType]!.fromJson({
      ...j,
      'revision': revision,
      'updatedAt': now,
      'createdAt': current?['createdAt'] ?? (e.createdAt == 0 ? now : e.createdAt),
    });
    await store.write(saved);
    final after = saved.toJson();
    if (known != null) {
      known.after = after;
    } else {
      changes[key] = Change(e.entityType, e.id, current, after);
    }
    return saved as T;
  }

  Future<void> trash(Entity e) async {
    final spec = entitySpecs[e.entityType]!;
    await put(spec.fromJson({...e.toJson(), 'deletedAt': now}));
  }

  static bool _same(Map<String, Object?> a, Map<String, Object?> b) {
    for (final k in b.keys) {
      if (k == 'revision' || k == 'updatedAt' || k == 'createdAt') continue;
      final x = a[k], y = b[k];
      if (x == y) continue;
      if (x.toString() != y.toString()) return false;
    }
    return true;
  }

  // ---- ledger ---------------------------------------------------------------------------------

  /// Brings the net amount paid for [base] to [amount]. Repeating the call pays nothing more,
  /// a smaller amount takes the difference back, and history is only ever appended to.
  Future<int> setReward(String base, LedgerKind kind, int amount, {String? day, String reason = '', String? refId}) async {
    final rows = await store.list<LedgerEntry>(where: 'base_key = ?', args: [base], order: 'rowid');
    final delta = amount - rows.fold<int>(0, (s, e) => s + e.amount);
    if (delta == 0) return 0;
    await put(
      LedgerEntry(
        id: newId(),
        sourceKey: rows.isEmpty ? base : '$base#${rows.length}',
        baseKey: base,
        kind: kind,
        amount: delta,
        logicalDay: day ?? rows.firstOrNull?.logicalDay ?? today,
        at: now,
        reason: reason,
        refId: refId,
        reverses: delta < 0 || rows.isNotEmpty ? rows.lastOrNull?.id : null,
      ),
    );
    return delta;
  }

  /// Remembers once that something happened, without paying anything.
  Future<void> mark(String base, {String? day, String? refId}) async {
    if ((await store.list<LedgerEntry>(where: 'source_key = ?', args: [base])).isNotEmpty) return;
    await put(
      LedgerEntry(
        id: newId(),
        sourceKey: base,
        baseKey: base,
        kind: LedgerKind.xp,
        amount: 0,
        logicalDay: day ?? today,
        at: now,
        reason: 'mark',
        refId: refId,
      ),
    );
  }

  Future<int> balance(LedgerKind kind) async =>
      (await store.scalar('SELECT COALESCE(SUM(amount), 0) FROM ledger WHERE kind = ?', [kind.name])).toInt();
}

/// Typed, validated access to command arguments.
extension type Args(Map<String, Object?> raw) {
  String str(String k, {int max = 500, bool allowEmpty = false}) {
    final v = raw[k];
    if (v is! String || (!allowEmpty && v.trim().isEmpty)) throw InvalidInput('$k is required', k);
    if (v.length > max) throw InvalidInput('$k is too long', k);
    return v;
  }

  String? optStr(String k, {int max = 5000}) => raw[k] == null ? null : str(k, max: max, allowEmpty: true);
  int integer(String k, {int? min, int? max}) {
    final v = rInt(raw[k]) ?? (throw InvalidInput('$k must be a whole number', k));
    if ((min != null && v < min) || (max != null && v > max)) throw InvalidInput('$k is out of range', k);
    return v;
  }

  int? optInt(String k, {int? min, int? max}) => raw[k] == null ? null : integer(k, min: min, max: max);
  double number(String k, {double min = -1e12, double max = 1e12}) {
    final v = rDouble(raw[k]) ?? (throw InvalidInput('$k must be a number', k));
    if (v.isNaN || v < min || v > max) throw InvalidInput('$k is out of range', k);
    return v;
  }

  double? optNumber(String k) => raw[k] == null ? null : number(k);
  bool flag(String k, {bool or = false}) =>
      raw[k] == null ? or : (raw[k] is bool ? raw[k]! as bool : throw InvalidInput('$k must be true or false', k));
  String day(String k) {
    final v = raw[k];
    if (v is! String || !Day.isValid(v)) throw InvalidInput('$k must be a day like 2026-01-31', k);
    return v;
  }

  String? optDay(String k) => raw[k] == null ? null : day(k);
  T choice<T extends Enum>(String k, List<T> values) =>
      rEnum(values, raw[k]) ?? (throw InvalidInput('$k is not one of ${values.map((e) => e.name).join(', ')}', k));
  T? optChoice<T extends Enum>(String k, List<T> values) => raw[k] == null ? null : choice(k, values);
  Map<String, Object?> map(String k) =>
      raw[k] is Map ? (raw[k]! as Map).cast<String, Object?>() : (throw InvalidInput('$k must be an object', k));
  List<Map<String, Object?>> maps(String k, {int max = 2000}) {
    final v = raw[k];
    if (v is! List || v.length > max || v.any((e) => e is! Map)) throw InvalidInput('$k must be a list of objects', k);
    return [for (final e in v) (e as Map).cast<String, Object?>()];
  }

  List<String> strings(String k, {int max = 5000}) {
    final v = raw[k];
    if (v is! List || v.length > max || v.any((e) => e is! String)) throw InvalidInput('$k must be a list of texts', k);
    return v.cast<String>();
  }
}

/// Checks a partial record against the generated schema. Throws on unknown fields or wrong types.
Map<String, Object?> validatePatch(EntitySpec spec, Map<String, Object?> patch, {Set<String>? allowed}) {
  final out = <String, Object?>{};
  patch.forEach((k, v) {
    final f = spec.fields[k];
    if (f == null || (allowed != null && !allowed.contains(k))) throw InvalidInput('$k cannot be set on ${spec.name}', k);
    if (v == null) {
      if (!f.nullable) throw InvalidInput('$k cannot be empty', k);
      out[k] = null;
      return;
    }
    final ok = switch (f.kind) {
      FieldKind.string => v is String && v.length <= (f.maxLength ?? 20000) && !(f.required && v.trim().isEmpty),
      FieldKind.ref => v is String && v.isNotEmpty && v.length <= 80,
      FieldKind.day => v is String && Day.isValid(v),
      FieldKind.int || FieldKind.ts => rInt(v) != null,
      FieldKind.double => v is num && v.isFinite,
      FieldKind.bool => v is bool,
      FieldKind.strings => v is List && v.length <= 200 && v.every((e) => e is String && e.length <= 200),
      FieldKind.ints => v is List && v.length <= 200 && v.every((e) => e is int),
      FieldKind.json => v is Map,
      FieldKind.enumeration => f.values!.contains(v),
    };
    if (!ok) throw InvalidInput('$k has an invalid value', k);
    out[k] = v is String && f.kind == FieldKind.string && spec.fields[k]!.required ? v.trim() : v;
  });
  return out;
}
