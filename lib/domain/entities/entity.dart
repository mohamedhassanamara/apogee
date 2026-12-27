/// Base of every stored record. Timestamps are UTC epoch milliseconds.
abstract class Entity {
  const Entity({required this.id, this.createdAt = 0, this.updatedAt = 0, this.revision = 0, this.deletedAt});
  final String id;
  final int createdAt, updatedAt, revision;
  final int? deletedAt;

  String get entityType;
  Map<String, Object?> toJson();
  Map<String, Object?> baseJson() => {
    'id': id,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    'revision': revision,
    'deletedAt': deletedAt,
  };

  @override
  bool operator ==(Object other) =>
      other is Entity && other.entityType == entityType && other.id == id && other.revision == revision && other.updatedAt == updatedAt;
  @override
  int get hashCode => Object.hash(entityType, id, revision, updatedAt);
  @override
  String toString() => '$entityType${toJson()}';
}

/// Marks "not passed" in copyWith, so nullable fields can be cleared.
const Object keep = Object();

enum FieldKind { string, int, ts, double, bool, day, ref, strings, ints, json, enumeration }

class FieldSpec {
  const FieldSpec(this.kind, {this.nullable = false, this.required = false, this.maxLength, this.private = false, this.ref, this.values});
  final FieldKind kind;
  final bool nullable, required, private;
  final int? maxLength;
  final String? ref;
  final List<String>? values;
}

class EntitySpec {
  const EntitySpec({
    required this.name,
    required this.table,
    required this.internal,
    required this.readonly,
    required this.fromJson,
    required this.fields,
  });
  final String name, table;
  final bool internal, readonly;
  final Entity Function(Map<String, Object?>) fromJson;
  final Map<String, FieldSpec> fields;
}

String? rStr(Object? v) => v is String ? v : null;
int? rInt(Object? v) => v is int ? v : (v is double && v == v.roundToDouble() ? v.toInt() : null);
double? rDouble(Object? v) => v is num ? v.toDouble() : null;
bool? rBool(Object? v) => v is bool ? v : (v is int ? v != 0 : null);
List<String> rStrings(Object? v) => v is List ? v.whereType<String>().toList() : const [];
List<int> rInts(Object? v) => v is List ? v.whereType<num>().map((e) => e.toInt()).toList() : const [];
Map<String, Object?>? rJson(Object? v) => v is Map ? v.cast<String, Object?>() : null;
T? rEnum<T extends Enum>(List<T> values, Object? v) {
  for (final e in values) {
    if (e.name == v) return e;
  }
  return null;
}

T need<T>(T? v, String field) => v ?? (throw FormatException('Missing or invalid $field'));
