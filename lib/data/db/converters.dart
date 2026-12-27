import 'dart:convert';

import 'package:drift/drift.dart';

mixin EntityColumns on Table {
  TextColumn get id => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get revision => integer()();
  IntColumn get deletedAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();
  @override
  List<String> fromSql(String v) => (jsonDecode(v) as List).cast<String>();
  @override
  String toSql(List<String> v) => jsonEncode(v);
}

class IntListConverter extends TypeConverter<List<int>, String> {
  const IntListConverter();
  @override
  List<int> fromSql(String v) => (jsonDecode(v) as List).cast<int>();
  @override
  String toSql(List<int> v) => jsonEncode(v);
}

class JsonMapConverter extends TypeConverter<Map<String, Object?>, String> {
  const JsonMapConverter();
  @override
  Map<String, Object?> fromSql(String v) => (jsonDecode(v) as Map).cast<String, Object?>();
  @override
  String toSql(Map<String, Object?> v) => jsonEncode(v);
}
