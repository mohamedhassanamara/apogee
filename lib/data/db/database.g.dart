// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SettingRowsTable extends SettingRows with TableInfo<$SettingRowsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(Insertable<SettingRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SettingRowsTable createAlias(String alias) {
    return $SettingRowsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingRowsCompanion toCompanion(bool nullToAbsent) {
    return SettingRowsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(key: serializer.fromJson<String>(json['key']), value: serializer.fromJson<String>(json['value']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'key': serializer.toJson<String>(key), 'value': serializer.toJson<String>(value)};
  }

  SettingRow copyWith({String? key, String? value}) => SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingRowsCompanion data) {
    return SettingRow(key: data.key.present ? data.key.value : this.key, value: data.value.present ? data.value.value : this.value);
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) => identical(this, other) || (other is SettingRow && other.key == this.key && other.value == this.value);
}

class SettingRowsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingRowsCompanion({this.key = const Value.absent(), this.value = const Value.absent(), this.rowid = const Value.absent()});
  SettingRowsCompanion.insert({required String key, required String value, this.rowid = const Value.absent()})
    : key = Value(key),
      value = Value(value);
  static Insertable<SettingRow> custom({Expression<String>? key, Expression<String>? value, Expression<int>? rowid}) {
    return RawValuesInsertable({if (key != null) 'key': key, if (value != null) 'value': value, if (rowid != null) 'rowid': rowid});
  }

  SettingRowsCompanion copyWith({Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SettingRowsCompanion(key: key ?? this.key, value: value ?? this.value, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingRowsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AreaRowsTable extends AreaRows with TableInfo<$AreaRowsTable, Area> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AreaRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ModuleKey?, String> module = GeneratedColumn<String>(
    'module',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<ModuleKey?>($AreaRowsTable.$convertermodulen);
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, revision, deletedAt, name, icon, color, module, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'areas';
  @override
  VerificationContext validateIntegrity(Insertable<Area> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(_iconMeta, icon.isAcceptableOrUnknown(data['icon']!, _iconMeta));
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('color')) {
      context.handle(_colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Area map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Area(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      icon: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}icon'])!,
      color: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}color'])!,
      module: $AreaRowsTable.$convertermodulen.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}module']),
      ),
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $AreaRowsTable createAlias(String alias) {
    return $AreaRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ModuleKey, String, String> $convertermodule = const EnumNameConverter<ModuleKey>(ModuleKey.values);
  static JsonTypeConverter2<ModuleKey?, String?, String?> $convertermodulen = JsonTypeConverter2.asNullable($convertermodule);
}

class AreaRowsCompanion extends UpdateCompanion<Area> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> name;
  final Value<String> icon;
  final Value<int> color;
  final Value<ModuleKey?> module;
  final Value<double> sortOrder;
  final Value<int> rowid;
  const AreaRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.module = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AreaRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String name,
    required String icon,
    required int color,
    this.module = const Value.absent(),
    required double sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       name = Value(name),
       icon = Value(icon),
       color = Value(color),
       sortOrder = Value(sortOrder);
  static Insertable<Area> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<String>? module,
    Expression<double>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (module != null) 'module': module,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AreaRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? name,
    Value<String>? icon,
    Value<int>? color,
    Value<ModuleKey?>? module,
    Value<double>? sortOrder,
    Value<int>? rowid,
  }) {
    return AreaRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      module: module ?? this.module,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (module.present) {
      map['module'] = Variable<String>($AreaRowsTable.$convertermodulen.toSql(module.value));
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AreaRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('module: $module, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalRowsTable extends GoalRows with TableInfo<$GoalRowsTable, Goal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _whyMeta = const VerificationMeta('why');
  @override
  late final GeneratedColumn<String> why = GeneratedColumn<String>(
    'why',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<GoalMode, String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<GoalMode>($GoalRowsTable.$convertermode);
  static const VerificationMeta _startValueMeta = const VerificationMeta('startValue');
  @override
  late final GeneratedColumn<double> startValue = GeneratedColumn<double>(
    'start_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetValueMeta = const VerificationMeta('targetValue');
  @override
  late final GeneratedColumn<double> targetValue = GeneratedColumn<double>(
    'target_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentValueMeta = const VerificationMeta('currentValue');
  @override
  late final GeneratedColumn<double> currentValue = GeneratedColumn<double>(
    'current_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDayMeta = const VerificationMeta('startDay');
  @override
  late final GeneratedColumn<String> startDay = GeneratedColumn<String>(
    'start_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deadlineMeta = const VerificationMeta('deadline');
  @override
  late final GeneratedColumn<String> deadline = GeneratedColumn<String>(
    'deadline',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<GoalStatus, String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<GoalStatus>($GoalRowsTable.$converterstatus);
  static const VerificationMeta _completedAtMeta = const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    areaId,
    title,
    why,
    unit,
    mode,
    startValue,
    targetValue,
    currentValue,
    startDay,
    deadline,
    status,
    completedAt,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(Insertable<Goal> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('area_id')) {
      context.handle(_areaIdMeta, areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta));
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('why')) {
      context.handle(_whyMeta, why.isAcceptableOrUnknown(data['why']!, _whyMeta));
    } else if (isInserting) {
      context.missing(_whyMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(_unitMeta, unit.isAcceptableOrUnknown(data['unit']!, _unitMeta));
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('start_value')) {
      context.handle(_startValueMeta, startValue.isAcceptableOrUnknown(data['start_value']!, _startValueMeta));
    } else if (isInserting) {
      context.missing(_startValueMeta);
    }
    if (data.containsKey('target_value')) {
      context.handle(_targetValueMeta, targetValue.isAcceptableOrUnknown(data['target_value']!, _targetValueMeta));
    } else if (isInserting) {
      context.missing(_targetValueMeta);
    }
    if (data.containsKey('current_value')) {
      context.handle(_currentValueMeta, currentValue.isAcceptableOrUnknown(data['current_value']!, _currentValueMeta));
    } else if (isInserting) {
      context.missing(_currentValueMeta);
    }
    if (data.containsKey('start_day')) {
      context.handle(_startDayMeta, startDay.isAcceptableOrUnknown(data['start_day']!, _startDayMeta));
    } else if (isInserting) {
      context.missing(_startDayMeta);
    }
    if (data.containsKey('deadline')) {
      context.handle(_deadlineMeta, deadline.isAcceptableOrUnknown(data['deadline']!, _deadlineMeta));
    }
    if (data.containsKey('completed_at')) {
      context.handle(_completedAtMeta, completedAt.isAcceptableOrUnknown(data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Goal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Goal(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      areaId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}area_id']),
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      why: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}why'])!,
      unit: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}unit'])!,
      mode: $GoalRowsTable.$convertermode.fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}mode'])!),
      startValue: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}start_value'])!,
      targetValue: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}target_value'])!,
      currentValue: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}current_value'])!,
      startDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}start_day'])!,
      deadline: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}deadline']),
      status: $GoalRowsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      ),
      completedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}completed_at']),
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $GoalRowsTable createAlias(String alias) {
    return $GoalRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<GoalMode, String, String> $convertermode = const EnumNameConverter<GoalMode>(GoalMode.values);
  static JsonTypeConverter2<GoalStatus, String, String> $converterstatus = const EnumNameConverter<GoalStatus>(GoalStatus.values);
}

class GoalRowsCompanion extends UpdateCompanion<Goal> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String?> areaId;
  final Value<String> title;
  final Value<String> why;
  final Value<String> unit;
  final Value<GoalMode> mode;
  final Value<double> startValue;
  final Value<double> targetValue;
  final Value<double> currentValue;
  final Value<String> startDay;
  final Value<String?> deadline;
  final Value<GoalStatus> status;
  final Value<int?> completedAt;
  final Value<double> sortOrder;
  final Value<int> rowid;
  const GoalRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.areaId = const Value.absent(),
    this.title = const Value.absent(),
    this.why = const Value.absent(),
    this.unit = const Value.absent(),
    this.mode = const Value.absent(),
    this.startValue = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.currentValue = const Value.absent(),
    this.startDay = const Value.absent(),
    this.deadline = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    this.areaId = const Value.absent(),
    required String title,
    required String why,
    required String unit,
    required GoalMode mode,
    required double startValue,
    required double targetValue,
    required double currentValue,
    required String startDay,
    this.deadline = const Value.absent(),
    required GoalStatus status,
    this.completedAt = const Value.absent(),
    required double sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       title = Value(title),
       why = Value(why),
       unit = Value(unit),
       mode = Value(mode),
       startValue = Value(startValue),
       targetValue = Value(targetValue),
       currentValue = Value(currentValue),
       startDay = Value(startDay),
       status = Value(status),
       sortOrder = Value(sortOrder);
  static Insertable<Goal> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? areaId,
    Expression<String>? title,
    Expression<String>? why,
    Expression<String>? unit,
    Expression<String>? mode,
    Expression<double>? startValue,
    Expression<double>? targetValue,
    Expression<double>? currentValue,
    Expression<String>? startDay,
    Expression<String>? deadline,
    Expression<String>? status,
    Expression<int>? completedAt,
    Expression<double>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (areaId != null) 'area_id': areaId,
      if (title != null) 'title': title,
      if (why != null) 'why': why,
      if (unit != null) 'unit': unit,
      if (mode != null) 'mode': mode,
      if (startValue != null) 'start_value': startValue,
      if (targetValue != null) 'target_value': targetValue,
      if (currentValue != null) 'current_value': currentValue,
      if (startDay != null) 'start_day': startDay,
      if (deadline != null) 'deadline': deadline,
      if (status != null) 'status': status,
      if (completedAt != null) 'completed_at': completedAt,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String?>? areaId,
    Value<String>? title,
    Value<String>? why,
    Value<String>? unit,
    Value<GoalMode>? mode,
    Value<double>? startValue,
    Value<double>? targetValue,
    Value<double>? currentValue,
    Value<String>? startDay,
    Value<String?>? deadline,
    Value<GoalStatus>? status,
    Value<int?>? completedAt,
    Value<double>? sortOrder,
    Value<int>? rowid,
  }) {
    return GoalRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      areaId: areaId ?? this.areaId,
      title: title ?? this.title,
      why: why ?? this.why,
      unit: unit ?? this.unit,
      mode: mode ?? this.mode,
      startValue: startValue ?? this.startValue,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      startDay: startDay ?? this.startDay,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (why.present) {
      map['why'] = Variable<String>(why.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>($GoalRowsTable.$convertermode.toSql(mode.value));
    }
    if (startValue.present) {
      map['start_value'] = Variable<double>(startValue.value);
    }
    if (targetValue.present) {
      map['target_value'] = Variable<double>(targetValue.value);
    }
    if (currentValue.present) {
      map['current_value'] = Variable<double>(currentValue.value);
    }
    if (startDay.present) {
      map['start_day'] = Variable<String>(startDay.value);
    }
    if (deadline.present) {
      map['deadline'] = Variable<String>(deadline.value);
    }
    if (status.present) {
      map['status'] = Variable<String>($GoalRowsTable.$converterstatus.toSql(status.value));
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('areaId: $areaId, ')
          ..write('title: $title, ')
          ..write('why: $why, ')
          ..write('unit: $unit, ')
          ..write('mode: $mode, ')
          ..write('startValue: $startValue, ')
          ..write('targetValue: $targetValue, ')
          ..write('currentValue: $currentValue, ')
          ..write('startDay: $startDay, ')
          ..write('deadline: $deadline, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MilestoneRowsTable extends MilestoneRows with TableInfo<$MilestoneRowsTable, Milestone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MilestoneRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<String> dueDay = GeneratedColumn<String>(
    'due_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doneAtMeta = const VerificationMeta('doneAt');
  @override
  late final GeneratedColumn<int> doneAt = GeneratedColumn<int>(
    'done_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> dependsOn = GeneratedColumn<String>(
    'depends_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($MilestoneRowsTable.$converterdependsOn);
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    goalId,
    title,
    dueDay,
    doneAt,
    dependsOn,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'milestones';
  @override
  VerificationContext validateIntegrity(Insertable<Milestone> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(_goalIdMeta, goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta));
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(_dueDayMeta, dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta));
    }
    if (data.containsKey('done_at')) {
      context.handle(_doneAtMeta, doneAt.isAcceptableOrUnknown(data['done_at']!, _doneAtMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Milestone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Milestone(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      goalId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}goal_id'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      dueDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}due_day']),
      doneAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}done_at']),
      dependsOn: $MilestoneRowsTable.$converterdependsOn.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}depends_on'])!,
      ),
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $MilestoneRowsTable createAlias(String alias) {
    return $MilestoneRowsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterdependsOn = const StringListConverter();
}

class MilestoneRowsCompanion extends UpdateCompanion<Milestone> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> goalId;
  final Value<String> title;
  final Value<String?> dueDay;
  final Value<int?> doneAt;
  final Value<List<String>> dependsOn;
  final Value<double> sortOrder;
  final Value<int> rowid;
  const MilestoneRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.goalId = const Value.absent(),
    this.title = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.doneAt = const Value.absent(),
    this.dependsOn = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MilestoneRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String goalId,
    required String title,
    this.dueDay = const Value.absent(),
    this.doneAt = const Value.absent(),
    required List<String> dependsOn,
    required double sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       goalId = Value(goalId),
       title = Value(title),
       dependsOn = Value(dependsOn),
       sortOrder = Value(sortOrder);
  static Insertable<Milestone> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? goalId,
    Expression<String>? title,
    Expression<String>? dueDay,
    Expression<int>? doneAt,
    Expression<String>? dependsOn,
    Expression<double>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (goalId != null) 'goal_id': goalId,
      if (title != null) 'title': title,
      if (dueDay != null) 'due_day': dueDay,
      if (doneAt != null) 'done_at': doneAt,
      if (dependsOn != null) 'depends_on': dependsOn,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MilestoneRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? goalId,
    Value<String>? title,
    Value<String?>? dueDay,
    Value<int?>? doneAt,
    Value<List<String>>? dependsOn,
    Value<double>? sortOrder,
    Value<int>? rowid,
  }) {
    return MilestoneRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      goalId: goalId ?? this.goalId,
      title: title ?? this.title,
      dueDay: dueDay ?? this.dueDay,
      doneAt: doneAt ?? this.doneAt,
      dependsOn: dependsOn ?? this.dependsOn,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<String>(dueDay.value);
    }
    if (doneAt.present) {
      map['done_at'] = Variable<int>(doneAt.value);
    }
    if (dependsOn.present) {
      map['depends_on'] = Variable<String>($MilestoneRowsTable.$converterdependsOn.toSql(dependsOn.value));
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MilestoneRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('goalId: $goalId, ')
          ..write('title: $title, ')
          ..write('dueDay: $dueDay, ')
          ..write('doneAt: $doneAt, ')
          ..write('dependsOn: $dependsOn, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjectRowsTable extends ProjectRows with TableInfo<$ProjectRowsTable, Project> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
    'goal_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProjectStatus, String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ProjectStatus>($ProjectRowsTable.$converterstatus);
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    areaId,
    goalId,
    title,
    notes,
    color,
    status,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projects';
  @override
  VerificationContext validateIntegrity(Insertable<Project> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('area_id')) {
      context.handle(_areaIdMeta, areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(_goalIdMeta, goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta));
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(_notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    } else if (isInserting) {
      context.missing(_notesMeta);
    }
    if (data.containsKey('color')) {
      context.handle(_colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Project map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Project(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      areaId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}area_id']),
      goalId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}goal_id']),
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      notes: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      color: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}color'])!,
      status: $ProjectRowsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      ),
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $ProjectRowsTable createAlias(String alias) {
    return $ProjectRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ProjectStatus, String, String> $converterstatus = const EnumNameConverter<ProjectStatus>(ProjectStatus.values);
}

class ProjectRowsCompanion extends UpdateCompanion<Project> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String?> areaId;
  final Value<String?> goalId;
  final Value<String> title;
  final Value<String> notes;
  final Value<int> color;
  final Value<ProjectStatus> status;
  final Value<double> sortOrder;
  final Value<int> rowid;
  const ProjectRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.areaId = const Value.absent(),
    this.goalId = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.color = const Value.absent(),
    this.status = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    this.areaId = const Value.absent(),
    this.goalId = const Value.absent(),
    required String title,
    required String notes,
    required int color,
    required ProjectStatus status,
    required double sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       title = Value(title),
       notes = Value(notes),
       color = Value(color),
       status = Value(status),
       sortOrder = Value(sortOrder);
  static Insertable<Project> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? areaId,
    Expression<String>? goalId,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<int>? color,
    Expression<String>? status,
    Expression<double>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (areaId != null) 'area_id': areaId,
      if (goalId != null) 'goal_id': goalId,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (color != null) 'color': color,
      if (status != null) 'status': status,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String?>? areaId,
    Value<String?>? goalId,
    Value<String>? title,
    Value<String>? notes,
    Value<int>? color,
    Value<ProjectStatus>? status,
    Value<double>? sortOrder,
    Value<int>? rowid,
  }) {
    return ProjectRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      areaId: areaId ?? this.areaId,
      goalId: goalId ?? this.goalId,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      color: color ?? this.color,
      status: status ?? this.status,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (status.present) {
      map['status'] = Variable<String>($ProjectRowsTable.$converterstatus.toSql(status.value));
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('areaId: $areaId, ')
          ..write('goalId: $goalId, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('color: $color, ')
          ..write('status: $status, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaskRowsTable extends TaskRows with TableInfo<$TaskRowsTable, Task> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
    'goal_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TaskStatus, String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<TaskStatus>($TaskRowsTable.$converterstatus);
  static const VerificationMeta _priorityMeta = const VerificationMeta('priority');
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estimateMinMeta = const VerificationMeta('estimateMin');
  @override
  late final GeneratedColumn<int> estimateMin = GeneratedColumn<int>(
    'estimate_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualMinMeta = const VerificationMeta('actualMin');
  @override
  late final GeneratedColumn<int> actualMin = GeneratedColumn<int>(
    'actual_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Energy?, String> energy = GeneratedColumn<String>(
    'energy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Energy?>($TaskRowsTable.$converterenergyn);
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<String> dueDay = GeneratedColumn<String>(
    'due_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scheduledDayMeta = const VerificationMeta('scheduledDay');
  @override
  late final GeneratedColumn<String> scheduledDay = GeneratedColumn<String>(
    'scheduled_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scheduledMinMeta = const VerificationMeta('scheduledMin');
  @override
  late final GeneratedColumn<int> scheduledMin = GeneratedColumn<int>(
    'scheduled_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lockedMeta = const VerificationMeta('locked');
  @override
  late final GeneratedColumn<bool> locked = GeneratedColumn<bool>(
    'locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("locked" IN (0, 1))'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>?, String> recurrence = GeneratedColumn<String>(
    'recurrence',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Map<String, Object?>?>($TaskRowsTable.$converterrecurrencen);
  static const VerificationMeta _seriesIdMeta = const VerificationMeta('seriesId');
  @override
  late final GeneratedColumn<String> seriesId = GeneratedColumn<String>(
    'series_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($TaskRowsTable.$convertertags);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> blockedBy = GeneratedColumn<String>(
    'blocked_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($TaskRowsTable.$converterblockedBy);
  static const VerificationMeta _focusDayMeta = const VerificationMeta('focusDay');
  @override
  late final GeneratedColumn<String> focusDay = GeneratedColumn<String>(
    'focus_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _postponeCountMeta = const VerificationMeta('postponeCount');
  @override
  late final GeneratedColumn<int> postponeCount = GeneratedColumn<int>(
    'postpone_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stuckHandledAtMeta = const VerificationMeta('stuckHandledAt');
  @override
  late final GeneratedColumn<int> stuckHandledAt = GeneratedColumn<int>(
    'stuck_handled_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedDayMeta = const VerificationMeta('completedDay');
  @override
  late final GeneratedColumn<String> completedDay = GeneratedColumn<String>(
    'completed_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    title,
    notes,
    areaId,
    projectId,
    goalId,
    status,
    priority,
    estimateMin,
    actualMin,
    energy,
    dueDay,
    scheduledDay,
    scheduledMin,
    locked,
    recurrence,
    seriesId,
    tags,
    blockedBy,
    focusDay,
    postponeCount,
    stuckHandledAt,
    completedAt,
    completedDay,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(Insertable<Task> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(_notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    } else if (isInserting) {
      context.missing(_notesMeta);
    }
    if (data.containsKey('area_id')) {
      context.handle(_areaIdMeta, areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta, projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(_goalIdMeta, goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta));
    }
    if (data.containsKey('priority')) {
      context.handle(_priorityMeta, priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta));
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('estimate_min')) {
      context.handle(_estimateMinMeta, estimateMin.isAcceptableOrUnknown(data['estimate_min']!, _estimateMinMeta));
    }
    if (data.containsKey('actual_min')) {
      context.handle(_actualMinMeta, actualMin.isAcceptableOrUnknown(data['actual_min']!, _actualMinMeta));
    } else if (isInserting) {
      context.missing(_actualMinMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(_dueDayMeta, dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta));
    }
    if (data.containsKey('scheduled_day')) {
      context.handle(_scheduledDayMeta, scheduledDay.isAcceptableOrUnknown(data['scheduled_day']!, _scheduledDayMeta));
    }
    if (data.containsKey('scheduled_min')) {
      context.handle(_scheduledMinMeta, scheduledMin.isAcceptableOrUnknown(data['scheduled_min']!, _scheduledMinMeta));
    }
    if (data.containsKey('locked')) {
      context.handle(_lockedMeta, locked.isAcceptableOrUnknown(data['locked']!, _lockedMeta));
    } else if (isInserting) {
      context.missing(_lockedMeta);
    }
    if (data.containsKey('series_id')) {
      context.handle(_seriesIdMeta, seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta));
    }
    if (data.containsKey('focus_day')) {
      context.handle(_focusDayMeta, focusDay.isAcceptableOrUnknown(data['focus_day']!, _focusDayMeta));
    }
    if (data.containsKey('postpone_count')) {
      context.handle(_postponeCountMeta, postponeCount.isAcceptableOrUnknown(data['postpone_count']!, _postponeCountMeta));
    } else if (isInserting) {
      context.missing(_postponeCountMeta);
    }
    if (data.containsKey('stuck_handled_at')) {
      context.handle(_stuckHandledAtMeta, stuckHandledAt.isAcceptableOrUnknown(data['stuck_handled_at']!, _stuckHandledAtMeta));
    } else if (isInserting) {
      context.missing(_stuckHandledAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(_completedAtMeta, completedAt.isAcceptableOrUnknown(data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('completed_day')) {
      context.handle(_completedDayMeta, completedDay.isAcceptableOrUnknown(data['completed_day']!, _completedDayMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Task map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Task(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      notes: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      areaId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}area_id']),
      projectId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project_id']),
      goalId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}goal_id']),
      status: $TaskRowsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      ),
      priority: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}priority'])!,
      estimateMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}estimate_min']),
      actualMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}actual_min'])!,
      energy: $TaskRowsTable.$converterenergyn.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}energy']),
      ),
      dueDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}due_day']),
      scheduledDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}scheduled_day']),
      scheduledMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}scheduled_min']),
      locked: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}locked'])!,
      recurrence: $TaskRowsTable.$converterrecurrencen.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}recurrence']),
      ),
      seriesId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}series_id']),
      tags: $TaskRowsTable.$convertertags.fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}tags'])!),
      blockedBy: $TaskRowsTable.$converterblockedBy.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}blocked_by'])!,
      ),
      focusDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}focus_day']),
      postponeCount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}postpone_count'])!,
      stuckHandledAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}stuck_handled_at'])!,
      completedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}completed_at']),
      completedDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}completed_day']),
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $TaskRowsTable createAlias(String alias) {
    return $TaskRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TaskStatus, String, String> $converterstatus = const EnumNameConverter<TaskStatus>(TaskStatus.values);
  static JsonTypeConverter2<Energy, String, String> $converterenergy = const EnumNameConverter<Energy>(Energy.values);
  static JsonTypeConverter2<Energy?, String?, String?> $converterenergyn = JsonTypeConverter2.asNullable($converterenergy);
  static TypeConverter<Map<String, Object?>, String> $converterrecurrence = const JsonMapConverter();
  static TypeConverter<Map<String, Object?>?, String?> $converterrecurrencen = NullAwareTypeConverter.wrap($converterrecurrence);
  static TypeConverter<List<String>, String> $convertertags = const StringListConverter();
  static TypeConverter<List<String>, String> $converterblockedBy = const StringListConverter();
}

class TaskRowsCompanion extends UpdateCompanion<Task> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> title;
  final Value<String> notes;
  final Value<String?> areaId;
  final Value<String?> projectId;
  final Value<String?> goalId;
  final Value<TaskStatus> status;
  final Value<int> priority;
  final Value<int?> estimateMin;
  final Value<int> actualMin;
  final Value<Energy?> energy;
  final Value<String?> dueDay;
  final Value<String?> scheduledDay;
  final Value<int?> scheduledMin;
  final Value<bool> locked;
  final Value<Map<String, Object?>?> recurrence;
  final Value<String?> seriesId;
  final Value<List<String>> tags;
  final Value<List<String>> blockedBy;
  final Value<String?> focusDay;
  final Value<int> postponeCount;
  final Value<int> stuckHandledAt;
  final Value<int?> completedAt;
  final Value<String?> completedDay;
  final Value<double> sortOrder;
  final Value<int> rowid;
  const TaskRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.areaId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.goalId = const Value.absent(),
    this.status = const Value.absent(),
    this.priority = const Value.absent(),
    this.estimateMin = const Value.absent(),
    this.actualMin = const Value.absent(),
    this.energy = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.scheduledDay = const Value.absent(),
    this.scheduledMin = const Value.absent(),
    this.locked = const Value.absent(),
    this.recurrence = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.tags = const Value.absent(),
    this.blockedBy = const Value.absent(),
    this.focusDay = const Value.absent(),
    this.postponeCount = const Value.absent(),
    this.stuckHandledAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.completedDay = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String title,
    required String notes,
    this.areaId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.goalId = const Value.absent(),
    required TaskStatus status,
    required int priority,
    this.estimateMin = const Value.absent(),
    required int actualMin,
    this.energy = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.scheduledDay = const Value.absent(),
    this.scheduledMin = const Value.absent(),
    required bool locked,
    this.recurrence = const Value.absent(),
    this.seriesId = const Value.absent(),
    required List<String> tags,
    required List<String> blockedBy,
    this.focusDay = const Value.absent(),
    required int postponeCount,
    required int stuckHandledAt,
    this.completedAt = const Value.absent(),
    this.completedDay = const Value.absent(),
    required double sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       title = Value(title),
       notes = Value(notes),
       status = Value(status),
       priority = Value(priority),
       actualMin = Value(actualMin),
       locked = Value(locked),
       tags = Value(tags),
       blockedBy = Value(blockedBy),
       postponeCount = Value(postponeCount),
       stuckHandledAt = Value(stuckHandledAt),
       sortOrder = Value(sortOrder);
  static Insertable<Task> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<String>? areaId,
    Expression<String>? projectId,
    Expression<String>? goalId,
    Expression<String>? status,
    Expression<int>? priority,
    Expression<int>? estimateMin,
    Expression<int>? actualMin,
    Expression<String>? energy,
    Expression<String>? dueDay,
    Expression<String>? scheduledDay,
    Expression<int>? scheduledMin,
    Expression<bool>? locked,
    Expression<String>? recurrence,
    Expression<String>? seriesId,
    Expression<String>? tags,
    Expression<String>? blockedBy,
    Expression<String>? focusDay,
    Expression<int>? postponeCount,
    Expression<int>? stuckHandledAt,
    Expression<int>? completedAt,
    Expression<String>? completedDay,
    Expression<double>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (areaId != null) 'area_id': areaId,
      if (projectId != null) 'project_id': projectId,
      if (goalId != null) 'goal_id': goalId,
      if (status != null) 'status': status,
      if (priority != null) 'priority': priority,
      if (estimateMin != null) 'estimate_min': estimateMin,
      if (actualMin != null) 'actual_min': actualMin,
      if (energy != null) 'energy': energy,
      if (dueDay != null) 'due_day': dueDay,
      if (scheduledDay != null) 'scheduled_day': scheduledDay,
      if (scheduledMin != null) 'scheduled_min': scheduledMin,
      if (locked != null) 'locked': locked,
      if (recurrence != null) 'recurrence': recurrence,
      if (seriesId != null) 'series_id': seriesId,
      if (tags != null) 'tags': tags,
      if (blockedBy != null) 'blocked_by': blockedBy,
      if (focusDay != null) 'focus_day': focusDay,
      if (postponeCount != null) 'postpone_count': postponeCount,
      if (stuckHandledAt != null) 'stuck_handled_at': stuckHandledAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (completedDay != null) 'completed_day': completedDay,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? title,
    Value<String>? notes,
    Value<String?>? areaId,
    Value<String?>? projectId,
    Value<String?>? goalId,
    Value<TaskStatus>? status,
    Value<int>? priority,
    Value<int?>? estimateMin,
    Value<int>? actualMin,
    Value<Energy?>? energy,
    Value<String?>? dueDay,
    Value<String?>? scheduledDay,
    Value<int?>? scheduledMin,
    Value<bool>? locked,
    Value<Map<String, Object?>?>? recurrence,
    Value<String?>? seriesId,
    Value<List<String>>? tags,
    Value<List<String>>? blockedBy,
    Value<String?>? focusDay,
    Value<int>? postponeCount,
    Value<int>? stuckHandledAt,
    Value<int?>? completedAt,
    Value<String?>? completedDay,
    Value<double>? sortOrder,
    Value<int>? rowid,
  }) {
    return TaskRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      areaId: areaId ?? this.areaId,
      projectId: projectId ?? this.projectId,
      goalId: goalId ?? this.goalId,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      estimateMin: estimateMin ?? this.estimateMin,
      actualMin: actualMin ?? this.actualMin,
      energy: energy ?? this.energy,
      dueDay: dueDay ?? this.dueDay,
      scheduledDay: scheduledDay ?? this.scheduledDay,
      scheduledMin: scheduledMin ?? this.scheduledMin,
      locked: locked ?? this.locked,
      recurrence: recurrence ?? this.recurrence,
      seriesId: seriesId ?? this.seriesId,
      tags: tags ?? this.tags,
      blockedBy: blockedBy ?? this.blockedBy,
      focusDay: focusDay ?? this.focusDay,
      postponeCount: postponeCount ?? this.postponeCount,
      stuckHandledAt: stuckHandledAt ?? this.stuckHandledAt,
      completedAt: completedAt ?? this.completedAt,
      completedDay: completedDay ?? this.completedDay,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>($TaskRowsTable.$converterstatus.toSql(status.value));
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (estimateMin.present) {
      map['estimate_min'] = Variable<int>(estimateMin.value);
    }
    if (actualMin.present) {
      map['actual_min'] = Variable<int>(actualMin.value);
    }
    if (energy.present) {
      map['energy'] = Variable<String>($TaskRowsTable.$converterenergyn.toSql(energy.value));
    }
    if (dueDay.present) {
      map['due_day'] = Variable<String>(dueDay.value);
    }
    if (scheduledDay.present) {
      map['scheduled_day'] = Variable<String>(scheduledDay.value);
    }
    if (scheduledMin.present) {
      map['scheduled_min'] = Variable<int>(scheduledMin.value);
    }
    if (locked.present) {
      map['locked'] = Variable<bool>(locked.value);
    }
    if (recurrence.present) {
      map['recurrence'] = Variable<String>($TaskRowsTable.$converterrecurrencen.toSql(recurrence.value));
    }
    if (seriesId.present) {
      map['series_id'] = Variable<String>(seriesId.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>($TaskRowsTable.$convertertags.toSql(tags.value));
    }
    if (blockedBy.present) {
      map['blocked_by'] = Variable<String>($TaskRowsTable.$converterblockedBy.toSql(blockedBy.value));
    }
    if (focusDay.present) {
      map['focus_day'] = Variable<String>(focusDay.value);
    }
    if (postponeCount.present) {
      map['postpone_count'] = Variable<int>(postponeCount.value);
    }
    if (stuckHandledAt.present) {
      map['stuck_handled_at'] = Variable<int>(stuckHandledAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (completedDay.present) {
      map['completed_day'] = Variable<String>(completedDay.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('areaId: $areaId, ')
          ..write('projectId: $projectId, ')
          ..write('goalId: $goalId, ')
          ..write('status: $status, ')
          ..write('priority: $priority, ')
          ..write('estimateMin: $estimateMin, ')
          ..write('actualMin: $actualMin, ')
          ..write('energy: $energy, ')
          ..write('dueDay: $dueDay, ')
          ..write('scheduledDay: $scheduledDay, ')
          ..write('scheduledMin: $scheduledMin, ')
          ..write('locked: $locked, ')
          ..write('recurrence: $recurrence, ')
          ..write('seriesId: $seriesId, ')
          ..write('tags: $tags, ')
          ..write('blockedBy: $blockedBy, ')
          ..write('focusDay: $focusDay, ')
          ..write('postponeCount: $postponeCount, ')
          ..write('stuckHandledAt: $stuckHandledAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('completedDay: $completedDay, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubtaskRowsTable extends SubtaskRows with TableInfo<$SubtaskRowsTable, Subtask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubtaskRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("done" IN (0, 1))'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, revision, deletedAt, taskId, title, done, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subtasks';
  @override
  VerificationContext validateIntegrity(Insertable<Subtask> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('task_id')) {
      context.handle(_taskIdMeta, taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta));
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('done')) {
      context.handle(_doneMeta, done.isAcceptableOrUnknown(data['done']!, _doneMeta));
    } else if (isInserting) {
      context.missing(_doneMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Subtask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Subtask(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      taskId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}task_id'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      done: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}done'])!,
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $SubtaskRowsTable createAlias(String alias) {
    return $SubtaskRowsTable(attachedDatabase, alias);
  }
}

class SubtaskRowsCompanion extends UpdateCompanion<Subtask> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> taskId;
  final Value<String> title;
  final Value<bool> done;
  final Value<double> sortOrder;
  final Value<int> rowid;
  const SubtaskRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.taskId = const Value.absent(),
    this.title = const Value.absent(),
    this.done = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubtaskRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String taskId,
    required String title,
    required bool done,
    required double sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       taskId = Value(taskId),
       title = Value(title),
       done = Value(done),
       sortOrder = Value(sortOrder);
  static Insertable<Subtask> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? taskId,
    Expression<String>? title,
    Expression<bool>? done,
    Expression<double>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (taskId != null) 'task_id': taskId,
      if (title != null) 'title': title,
      if (done != null) 'done': done,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubtaskRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? taskId,
    Value<String>? title,
    Value<bool>? done,
    Value<double>? sortOrder,
    Value<int>? rowid,
  }) {
    return SubtaskRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      taskId: taskId ?? this.taskId,
      title: title ?? this.title,
      done: done ?? this.done,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubtaskRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('taskId: $taskId, ')
          ..write('title: $title, ')
          ..write('done: $done, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TimeBlockRowsTable extends TimeBlockRows with TableInfo<$TimeBlockRowsTable, TimeBlock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimeBlockRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMinMeta = const VerificationMeta('startMin');
  @override
  late final GeneratedColumn<int> startMin = GeneratedColumn<int>(
    'start_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMinMeta = const VerificationMeta('endMin');
  @override
  late final GeneratedColumn<int> endMin = GeneratedColumn<int>(
    'end_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BlockKind, String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<BlockKind>($TimeBlockRowsTable.$converterkind);
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lockedMeta = const VerificationMeta('locked');
  @override
  late final GeneratedColumn<bool> locked = GeneratedColumn<bool>(
    'locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("locked" IN (0, 1))'),
  );
  static const VerificationMeta _externalIdMeta = const VerificationMeta('externalId');
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
    'external_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    day,
    startMin,
    endMin,
    title,
    kind,
    taskId,
    locked,
    externalId,
    color,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'time_blocks';
  @override
  VerificationContext validateIntegrity(Insertable<TimeBlock> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('day')) {
      context.handle(_dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('start_min')) {
      context.handle(_startMinMeta, startMin.isAcceptableOrUnknown(data['start_min']!, _startMinMeta));
    } else if (isInserting) {
      context.missing(_startMinMeta);
    }
    if (data.containsKey('end_min')) {
      context.handle(_endMinMeta, endMin.isAcceptableOrUnknown(data['end_min']!, _endMinMeta));
    } else if (isInserting) {
      context.missing(_endMinMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(_taskIdMeta, taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta));
    }
    if (data.containsKey('locked')) {
      context.handle(_lockedMeta, locked.isAcceptableOrUnknown(data['locked']!, _lockedMeta));
    } else if (isInserting) {
      context.missing(_lockedMeta);
    }
    if (data.containsKey('external_id')) {
      context.handle(_externalIdMeta, externalId.isAcceptableOrUnknown(data['external_id']!, _externalIdMeta));
    }
    if (data.containsKey('color')) {
      context.handle(_colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TimeBlock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimeBlock(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      startMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}start_min'])!,
      endMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}end_min'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      kind: $TimeBlockRowsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ),
      taskId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}task_id']),
      locked: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}locked'])!,
      externalId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}external_id']),
      color: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}color']),
    );
  }

  @override
  $TimeBlockRowsTable createAlias(String alias) {
    return $TimeBlockRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BlockKind, String, String> $converterkind = const EnumNameConverter<BlockKind>(BlockKind.values);
}

class TimeBlockRowsCompanion extends UpdateCompanion<TimeBlock> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> day;
  final Value<int> startMin;
  final Value<int> endMin;
  final Value<String> title;
  final Value<BlockKind> kind;
  final Value<String?> taskId;
  final Value<bool> locked;
  final Value<String?> externalId;
  final Value<int?> color;
  final Value<int> rowid;
  const TimeBlockRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.day = const Value.absent(),
    this.startMin = const Value.absent(),
    this.endMin = const Value.absent(),
    this.title = const Value.absent(),
    this.kind = const Value.absent(),
    this.taskId = const Value.absent(),
    this.locked = const Value.absent(),
    this.externalId = const Value.absent(),
    this.color = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TimeBlockRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String day,
    required int startMin,
    required int endMin,
    required String title,
    required BlockKind kind,
    this.taskId = const Value.absent(),
    required bool locked,
    this.externalId = const Value.absent(),
    this.color = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       day = Value(day),
       startMin = Value(startMin),
       endMin = Value(endMin),
       title = Value(title),
       kind = Value(kind),
       locked = Value(locked);
  static Insertable<TimeBlock> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? day,
    Expression<int>? startMin,
    Expression<int>? endMin,
    Expression<String>? title,
    Expression<String>? kind,
    Expression<String>? taskId,
    Expression<bool>? locked,
    Expression<String>? externalId,
    Expression<int>? color,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (day != null) 'day': day,
      if (startMin != null) 'start_min': startMin,
      if (endMin != null) 'end_min': endMin,
      if (title != null) 'title': title,
      if (kind != null) 'kind': kind,
      if (taskId != null) 'task_id': taskId,
      if (locked != null) 'locked': locked,
      if (externalId != null) 'external_id': externalId,
      if (color != null) 'color': color,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TimeBlockRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? day,
    Value<int>? startMin,
    Value<int>? endMin,
    Value<String>? title,
    Value<BlockKind>? kind,
    Value<String?>? taskId,
    Value<bool>? locked,
    Value<String?>? externalId,
    Value<int?>? color,
    Value<int>? rowid,
  }) {
    return TimeBlockRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      day: day ?? this.day,
      startMin: startMin ?? this.startMin,
      endMin: endMin ?? this.endMin,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      taskId: taskId ?? this.taskId,
      locked: locked ?? this.locked,
      externalId: externalId ?? this.externalId,
      color: color ?? this.color,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (startMin.present) {
      map['start_min'] = Variable<int>(startMin.value);
    }
    if (endMin.present) {
      map['end_min'] = Variable<int>(endMin.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>($TimeBlockRowsTable.$converterkind.toSql(kind.value));
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (locked.present) {
      map['locked'] = Variable<bool>(locked.value);
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimeBlockRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('day: $day, ')
          ..write('startMin: $startMin, ')
          ..write('endMin: $endMin, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('taskId: $taskId, ')
          ..write('locked: $locked, ')
          ..write('externalId: $externalId, ')
          ..write('color: $color, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HabitRowsTable extends HabitRows with TableInfo<$HabitRowsTable, Habit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
    'goal_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<HabitType, String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<HabitType>($HabitRowsTable.$convertertype);
  @override
  late final GeneratedColumnWithTypeConverter<HabitSchedule, String> schedule = GeneratedColumn<String>(
    'schedule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<HabitSchedule>($HabitRowsTable.$converterschedule);
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> days = GeneratedColumn<String>(
    'days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<int>>($HabitRowsTable.$converterdays);
  static const VerificationMeta _perWeekMeta = const VerificationMeta('perWeek');
  @override
  late final GeneratedColumn<int> perWeek = GeneratedColumn<int>(
    'per_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cueMeta = const VerificationMeta('cue');
  @override
  late final GeneratedColumn<String> cue = GeneratedColumn<String>(
    'cue',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<double> target = GeneratedColumn<double>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minTargetMeta = const VerificationMeta('minTarget');
  @override
  late final GeneratedColumn<double> minTarget = GeneratedColumn<double>(
    'min_target',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minLabelMeta = const VerificationMeta('minLabel');
  @override
  late final GeneratedColumn<String> minLabel = GeneratedColumn<String>(
    'min_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<HabitSource, String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<HabitSource>($HabitRowsTable.$convertersource);
  static const VerificationMeta _strengthMeta = const VerificationMeta('strength');
  @override
  late final GeneratedColumn<double> strength = GeneratedColumn<double>(
    'strength',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reminderMinMeta = const VerificationMeta('reminderMin');
  @override
  late final GeneratedColumn<int> reminderMin = GeneratedColumn<int>(
    'reminder_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDayMeta = const VerificationMeta('startDay');
  @override
  late final GeneratedColumn<String> startDay = GeneratedColumn<String>(
    'start_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta('archivedAt');
  @override
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    areaId,
    goalId,
    title,
    icon,
    color,
    type,
    schedule,
    days,
    perWeek,
    cue,
    unit,
    target,
    minTarget,
    minLabel,
    source,
    strength,
    reminderMin,
    startDay,
    archivedAt,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habits';
  @override
  VerificationContext validateIntegrity(Insertable<Habit> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('area_id')) {
      context.handle(_areaIdMeta, areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(_goalIdMeta, goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta));
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(_iconMeta, icon.isAcceptableOrUnknown(data['icon']!, _iconMeta));
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('color')) {
      context.handle(_colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('per_week')) {
      context.handle(_perWeekMeta, perWeek.isAcceptableOrUnknown(data['per_week']!, _perWeekMeta));
    } else if (isInserting) {
      context.missing(_perWeekMeta);
    }
    if (data.containsKey('cue')) {
      context.handle(_cueMeta, cue.isAcceptableOrUnknown(data['cue']!, _cueMeta));
    } else if (isInserting) {
      context.missing(_cueMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(_unitMeta, unit.isAcceptableOrUnknown(data['unit']!, _unitMeta));
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('target')) {
      context.handle(_targetMeta, target.isAcceptableOrUnknown(data['target']!, _targetMeta));
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('min_target')) {
      context.handle(_minTargetMeta, minTarget.isAcceptableOrUnknown(data['min_target']!, _minTargetMeta));
    } else if (isInserting) {
      context.missing(_minTargetMeta);
    }
    if (data.containsKey('min_label')) {
      context.handle(_minLabelMeta, minLabel.isAcceptableOrUnknown(data['min_label']!, _minLabelMeta));
    } else if (isInserting) {
      context.missing(_minLabelMeta);
    }
    if (data.containsKey('strength')) {
      context.handle(_strengthMeta, strength.isAcceptableOrUnknown(data['strength']!, _strengthMeta));
    } else if (isInserting) {
      context.missing(_strengthMeta);
    }
    if (data.containsKey('reminder_min')) {
      context.handle(_reminderMinMeta, reminderMin.isAcceptableOrUnknown(data['reminder_min']!, _reminderMinMeta));
    }
    if (data.containsKey('start_day')) {
      context.handle(_startDayMeta, startDay.isAcceptableOrUnknown(data['start_day']!, _startDayMeta));
    } else if (isInserting) {
      context.missing(_startDayMeta);
    }
    if (data.containsKey('archived_at')) {
      context.handle(_archivedAtMeta, archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Habit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Habit(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      areaId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}area_id']),
      goalId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}goal_id']),
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      icon: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}icon'])!,
      color: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}color'])!,
      type: $HabitRowsTable.$convertertype.fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}type'])!),
      schedule: $HabitRowsTable.$converterschedule.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}schedule'])!,
      ),
      days: $HabitRowsTable.$converterdays.fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}days'])!),
      perWeek: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}per_week'])!,
      cue: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}cue'])!,
      unit: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}unit'])!,
      target: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}target'])!,
      minTarget: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}min_target'])!,
      minLabel: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}min_label'])!,
      source: $HabitRowsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      ),
      strength: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}strength'])!,
      reminderMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}reminder_min']),
      startDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}start_day'])!,
      archivedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}archived_at']),
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $HabitRowsTable createAlias(String alias) {
    return $HabitRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<HabitType, String, String> $convertertype = const EnumNameConverter<HabitType>(HabitType.values);
  static JsonTypeConverter2<HabitSchedule, String, String> $converterschedule = const EnumNameConverter<HabitSchedule>(
    HabitSchedule.values,
  );
  static TypeConverter<List<int>, String> $converterdays = const IntListConverter();
  static JsonTypeConverter2<HabitSource, String, String> $convertersource = const EnumNameConverter<HabitSource>(HabitSource.values);
}

class HabitRowsCompanion extends UpdateCompanion<Habit> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String?> areaId;
  final Value<String?> goalId;
  final Value<String> title;
  final Value<String> icon;
  final Value<int> color;
  final Value<HabitType> type;
  final Value<HabitSchedule> schedule;
  final Value<List<int>> days;
  final Value<int> perWeek;
  final Value<String> cue;
  final Value<String> unit;
  final Value<double> target;
  final Value<double> minTarget;
  final Value<String> minLabel;
  final Value<HabitSource> source;
  final Value<double> strength;
  final Value<int?> reminderMin;
  final Value<String> startDay;
  final Value<int?> archivedAt;
  final Value<double> sortOrder;
  final Value<int> rowid;
  const HabitRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.areaId = const Value.absent(),
    this.goalId = const Value.absent(),
    this.title = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.type = const Value.absent(),
    this.schedule = const Value.absent(),
    this.days = const Value.absent(),
    this.perWeek = const Value.absent(),
    this.cue = const Value.absent(),
    this.unit = const Value.absent(),
    this.target = const Value.absent(),
    this.minTarget = const Value.absent(),
    this.minLabel = const Value.absent(),
    this.source = const Value.absent(),
    this.strength = const Value.absent(),
    this.reminderMin = const Value.absent(),
    this.startDay = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    this.areaId = const Value.absent(),
    this.goalId = const Value.absent(),
    required String title,
    required String icon,
    required int color,
    required HabitType type,
    required HabitSchedule schedule,
    required List<int> days,
    required int perWeek,
    required String cue,
    required String unit,
    required double target,
    required double minTarget,
    required String minLabel,
    required HabitSource source,
    required double strength,
    this.reminderMin = const Value.absent(),
    required String startDay,
    this.archivedAt = const Value.absent(),
    required double sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       title = Value(title),
       icon = Value(icon),
       color = Value(color),
       type = Value(type),
       schedule = Value(schedule),
       days = Value(days),
       perWeek = Value(perWeek),
       cue = Value(cue),
       unit = Value(unit),
       target = Value(target),
       minTarget = Value(minTarget),
       minLabel = Value(minLabel),
       source = Value(source),
       strength = Value(strength),
       startDay = Value(startDay),
       sortOrder = Value(sortOrder);
  static Insertable<Habit> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? areaId,
    Expression<String>? goalId,
    Expression<String>? title,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<String>? type,
    Expression<String>? schedule,
    Expression<String>? days,
    Expression<int>? perWeek,
    Expression<String>? cue,
    Expression<String>? unit,
    Expression<double>? target,
    Expression<double>? minTarget,
    Expression<String>? minLabel,
    Expression<String>? source,
    Expression<double>? strength,
    Expression<int>? reminderMin,
    Expression<String>? startDay,
    Expression<int>? archivedAt,
    Expression<double>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (areaId != null) 'area_id': areaId,
      if (goalId != null) 'goal_id': goalId,
      if (title != null) 'title': title,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (type != null) 'type': type,
      if (schedule != null) 'schedule': schedule,
      if (days != null) 'days': days,
      if (perWeek != null) 'per_week': perWeek,
      if (cue != null) 'cue': cue,
      if (unit != null) 'unit': unit,
      if (target != null) 'target': target,
      if (minTarget != null) 'min_target': minTarget,
      if (minLabel != null) 'min_label': minLabel,
      if (source != null) 'source': source,
      if (strength != null) 'strength': strength,
      if (reminderMin != null) 'reminder_min': reminderMin,
      if (startDay != null) 'start_day': startDay,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String?>? areaId,
    Value<String?>? goalId,
    Value<String>? title,
    Value<String>? icon,
    Value<int>? color,
    Value<HabitType>? type,
    Value<HabitSchedule>? schedule,
    Value<List<int>>? days,
    Value<int>? perWeek,
    Value<String>? cue,
    Value<String>? unit,
    Value<double>? target,
    Value<double>? minTarget,
    Value<String>? minLabel,
    Value<HabitSource>? source,
    Value<double>? strength,
    Value<int?>? reminderMin,
    Value<String>? startDay,
    Value<int?>? archivedAt,
    Value<double>? sortOrder,
    Value<int>? rowid,
  }) {
    return HabitRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      areaId: areaId ?? this.areaId,
      goalId: goalId ?? this.goalId,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      type: type ?? this.type,
      schedule: schedule ?? this.schedule,
      days: days ?? this.days,
      perWeek: perWeek ?? this.perWeek,
      cue: cue ?? this.cue,
      unit: unit ?? this.unit,
      target: target ?? this.target,
      minTarget: minTarget ?? this.minTarget,
      minLabel: minLabel ?? this.minLabel,
      source: source ?? this.source,
      strength: strength ?? this.strength,
      reminderMin: reminderMin ?? this.reminderMin,
      startDay: startDay ?? this.startDay,
      archivedAt: archivedAt ?? this.archivedAt,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (type.present) {
      map['type'] = Variable<String>($HabitRowsTable.$convertertype.toSql(type.value));
    }
    if (schedule.present) {
      map['schedule'] = Variable<String>($HabitRowsTable.$converterschedule.toSql(schedule.value));
    }
    if (days.present) {
      map['days'] = Variable<String>($HabitRowsTable.$converterdays.toSql(days.value));
    }
    if (perWeek.present) {
      map['per_week'] = Variable<int>(perWeek.value);
    }
    if (cue.present) {
      map['cue'] = Variable<String>(cue.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (target.present) {
      map['target'] = Variable<double>(target.value);
    }
    if (minTarget.present) {
      map['min_target'] = Variable<double>(minTarget.value);
    }
    if (minLabel.present) {
      map['min_label'] = Variable<String>(minLabel.value);
    }
    if (source.present) {
      map['source'] = Variable<String>($HabitRowsTable.$convertersource.toSql(source.value));
    }
    if (strength.present) {
      map['strength'] = Variable<double>(strength.value);
    }
    if (reminderMin.present) {
      map['reminder_min'] = Variable<int>(reminderMin.value);
    }
    if (startDay.present) {
      map['start_day'] = Variable<String>(startDay.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('areaId: $areaId, ')
          ..write('goalId: $goalId, ')
          ..write('title: $title, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('type: $type, ')
          ..write('schedule: $schedule, ')
          ..write('days: $days, ')
          ..write('perWeek: $perWeek, ')
          ..write('cue: $cue, ')
          ..write('unit: $unit, ')
          ..write('target: $target, ')
          ..write('minTarget: $minTarget, ')
          ..write('minLabel: $minLabel, ')
          ..write('source: $source, ')
          ..write('strength: $strength, ')
          ..write('reminderMin: $reminderMin, ')
          ..write('startDay: $startDay, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HabitLogRowsTable extends HabitLogRows with TableInfo<$HabitLogRowsTable, HabitLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitLogRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _habitIdMeta = const VerificationMeta('habitId');
  @override
  late final GeneratedColumn<String> habitId = GeneratedColumn<String>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logicalDayMeta = const VerificationMeta('logicalDay');
  @override
  late final GeneratedColumn<String> logicalDay = GeneratedColumn<String>(
    'logical_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LogLevel, String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<LogLevel>($HabitLogRowsTable.$converterlevel);
  @override
  late final GeneratedColumnWithTypeConverter<HabitSource, String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<HabitSource>($HabitLogRowsTable.$convertersource);
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, revision, deletedAt, habitId, logicalDay, value, level, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_logs';
  @override
  VerificationContext validateIntegrity(Insertable<HabitLog> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('habit_id')) {
      context.handle(_habitIdMeta, habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta));
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('logical_day')) {
      context.handle(_logicalDayMeta, logicalDay.isAcceptableOrUnknown(data['logical_day']!, _logicalDayMeta));
    } else if (isInserting) {
      context.missing(_logicalDayMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {habitId, logicalDay},
  ];
  @override
  HabitLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitLog(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      habitId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}habit_id'])!,
      logicalDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}logical_day'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}value'])!,
      level: $HabitLogRowsTable.$converterlevel.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}level'])!,
      ),
      source: $HabitLogRowsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      ),
    );
  }

  @override
  $HabitLogRowsTable createAlias(String alias) {
    return $HabitLogRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LogLevel, String, String> $converterlevel = const EnumNameConverter<LogLevel>(LogLevel.values);
  static JsonTypeConverter2<HabitSource, String, String> $convertersource = const EnumNameConverter<HabitSource>(HabitSource.values);
}

class HabitLogRowsCompanion extends UpdateCompanion<HabitLog> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> habitId;
  final Value<String> logicalDay;
  final Value<double> value;
  final Value<LogLevel> level;
  final Value<HabitSource> source;
  final Value<int> rowid;
  const HabitLogRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.habitId = const Value.absent(),
    this.logicalDay = const Value.absent(),
    this.value = const Value.absent(),
    this.level = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitLogRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String habitId,
    required String logicalDay,
    required double value,
    required LogLevel level,
    required HabitSource source,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       habitId = Value(habitId),
       logicalDay = Value(logicalDay),
       value = Value(value),
       level = Value(level),
       source = Value(source);
  static Insertable<HabitLog> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? habitId,
    Expression<String>? logicalDay,
    Expression<double>? value,
    Expression<String>? level,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (habitId != null) 'habit_id': habitId,
      if (logicalDay != null) 'logical_day': logicalDay,
      if (value != null) 'value': value,
      if (level != null) 'level': level,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitLogRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? habitId,
    Value<String>? logicalDay,
    Value<double>? value,
    Value<LogLevel>? level,
    Value<HabitSource>? source,
    Value<int>? rowid,
  }) {
    return HabitLogRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      habitId: habitId ?? this.habitId,
      logicalDay: logicalDay ?? this.logicalDay,
      value: value ?? this.value,
      level: level ?? this.level,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (habitId.present) {
      map['habit_id'] = Variable<String>(habitId.value);
    }
    if (logicalDay.present) {
      map['logical_day'] = Variable<String>(logicalDay.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (level.present) {
      map['level'] = Variable<String>($HabitLogRowsTable.$converterlevel.toSql(level.value));
    }
    if (source.present) {
      map['source'] = Variable<String>($HabitLogRowsTable.$convertersource.toSql(source.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitLogRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('habitId: $habitId, ')
          ..write('logicalDay: $logicalDay, ')
          ..write('value: $value, ')
          ..write('level: $level, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineRowsTable extends RoutineRows with TableInfo<$RoutineRowsTable, Routine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RoutineKind, String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<RoutineKind>($RoutineRowsTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<RoutineTrigger, String> trigger = GeneratedColumn<String>(
    'trigger',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<RoutineTrigger>($RoutineRowsTable.$convertertrigger);
  static const VerificationMeta _triggerMinMeta = const VerificationMeta('triggerMin');
  @override
  late final GeneratedColumn<int> triggerMin = GeneratedColumn<int>(
    'trigger_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> days = GeneratedColumn<String>(
    'days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<int>>($RoutineRowsTable.$converterdays);
  static const VerificationMeta _enabledMeta = const VerificationMeta('enabled');
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("enabled" IN (0, 1))'),
  );
  static const VerificationMeta _remindMeta = const VerificationMeta('remind');
  @override
  late final GeneratedColumn<bool> remind = GeneratedColumn<bool>(
    'remind',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("remind" IN (0, 1))'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    title,
    kind,
    trigger,
    triggerMin,
    days,
    enabled,
    remind,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routines';
  @override
  VerificationContext validateIntegrity(Insertable<Routine> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('trigger_min')) {
      context.handle(_triggerMinMeta, triggerMin.isAcceptableOrUnknown(data['trigger_min']!, _triggerMinMeta));
    } else if (isInserting) {
      context.missing(_triggerMinMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(_enabledMeta, enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta));
    } else if (isInserting) {
      context.missing(_enabledMeta);
    }
    if (data.containsKey('remind')) {
      context.handle(_remindMeta, remind.isAcceptableOrUnknown(data['remind']!, _remindMeta));
    } else if (isInserting) {
      context.missing(_remindMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Routine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Routine(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      kind: $RoutineRowsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ),
      trigger: $RoutineRowsTable.$convertertrigger.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}trigger'])!,
      ),
      triggerMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}trigger_min'])!,
      days: $RoutineRowsTable.$converterdays.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}days'])!,
      ),
      enabled: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}enabled'])!,
      remind: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}remind'])!,
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $RoutineRowsTable createAlias(String alias) {
    return $RoutineRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RoutineKind, String, String> $converterkind = const EnumNameConverter<RoutineKind>(RoutineKind.values);
  static JsonTypeConverter2<RoutineTrigger, String, String> $convertertrigger = const EnumNameConverter<RoutineTrigger>(
    RoutineTrigger.values,
  );
  static TypeConverter<List<int>, String> $converterdays = const IntListConverter();
}

class RoutineRowsCompanion extends UpdateCompanion<Routine> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> title;
  final Value<RoutineKind> kind;
  final Value<RoutineTrigger> trigger;
  final Value<int> triggerMin;
  final Value<List<int>> days;
  final Value<bool> enabled;
  final Value<bool> remind;
  final Value<double> sortOrder;
  final Value<int> rowid;
  const RoutineRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.title = const Value.absent(),
    this.kind = const Value.absent(),
    this.trigger = const Value.absent(),
    this.triggerMin = const Value.absent(),
    this.days = const Value.absent(),
    this.enabled = const Value.absent(),
    this.remind = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String title,
    required RoutineKind kind,
    required RoutineTrigger trigger,
    required int triggerMin,
    required List<int> days,
    required bool enabled,
    required bool remind,
    required double sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       title = Value(title),
       kind = Value(kind),
       trigger = Value(trigger),
       triggerMin = Value(triggerMin),
       days = Value(days),
       enabled = Value(enabled),
       remind = Value(remind),
       sortOrder = Value(sortOrder);
  static Insertable<Routine> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? title,
    Expression<String>? kind,
    Expression<String>? trigger,
    Expression<int>? triggerMin,
    Expression<String>? days,
    Expression<bool>? enabled,
    Expression<bool>? remind,
    Expression<double>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (title != null) 'title': title,
      if (kind != null) 'kind': kind,
      if (trigger != null) 'trigger': trigger,
      if (triggerMin != null) 'trigger_min': triggerMin,
      if (days != null) 'days': days,
      if (enabled != null) 'enabled': enabled,
      if (remind != null) 'remind': remind,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? title,
    Value<RoutineKind>? kind,
    Value<RoutineTrigger>? trigger,
    Value<int>? triggerMin,
    Value<List<int>>? days,
    Value<bool>? enabled,
    Value<bool>? remind,
    Value<double>? sortOrder,
    Value<int>? rowid,
  }) {
    return RoutineRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      trigger: trigger ?? this.trigger,
      triggerMin: triggerMin ?? this.triggerMin,
      days: days ?? this.days,
      enabled: enabled ?? this.enabled,
      remind: remind ?? this.remind,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>($RoutineRowsTable.$converterkind.toSql(kind.value));
    }
    if (trigger.present) {
      map['trigger'] = Variable<String>($RoutineRowsTable.$convertertrigger.toSql(trigger.value));
    }
    if (triggerMin.present) {
      map['trigger_min'] = Variable<int>(triggerMin.value);
    }
    if (days.present) {
      map['days'] = Variable<String>($RoutineRowsTable.$converterdays.toSql(days.value));
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (remind.present) {
      map['remind'] = Variable<bool>(remind.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('trigger: $trigger, ')
          ..write('triggerMin: $triggerMin, ')
          ..write('days: $days, ')
          ..write('enabled: $enabled, ')
          ..write('remind: $remind, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineStepRowsTable extends RoutineStepRows with TableInfo<$RoutineStepRowsTable, RoutineStep> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineStepRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta('routineId');
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta('durationSec');
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shortSecMeta = const VerificationMeta('shortSec');
  @override
  late final GeneratedColumn<int> shortSec = GeneratedColumn<int>(
    'short_sec',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasTimerMeta = const VerificationMeta('hasTimer');
  @override
  late final GeneratedColumn<bool> hasTimer = GeneratedColumn<bool>(
    'has_timer',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("has_timer" IN (0, 1))'),
  );
  static const VerificationMeta _optionalMeta = const VerificationMeta('optional');
  @override
  late final GeneratedColumn<bool> optional = GeneratedColumn<bool>(
    'optional',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("optional" IN (0, 1))'),
  );
  static const VerificationMeta _habitIdMeta = const VerificationMeta('habitId');
  @override
  late final GeneratedColumn<String> habitId = GeneratedColumn<String>(
    'habit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    routineId,
    title,
    durationSec,
    shortSec,
    hasTimer,
    optional,
    habitId,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_steps';
  @override
  VerificationContext validateIntegrity(Insertable<RoutineStep> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('routine_id')) {
      context.handle(_routineIdMeta, routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta));
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('duration_sec')) {
      context.handle(_durationSecMeta, durationSec.isAcceptableOrUnknown(data['duration_sec']!, _durationSecMeta));
    } else if (isInserting) {
      context.missing(_durationSecMeta);
    }
    if (data.containsKey('short_sec')) {
      context.handle(_shortSecMeta, shortSec.isAcceptableOrUnknown(data['short_sec']!, _shortSecMeta));
    }
    if (data.containsKey('has_timer')) {
      context.handle(_hasTimerMeta, hasTimer.isAcceptableOrUnknown(data['has_timer']!, _hasTimerMeta));
    } else if (isInserting) {
      context.missing(_hasTimerMeta);
    }
    if (data.containsKey('optional')) {
      context.handle(_optionalMeta, optional.isAcceptableOrUnknown(data['optional']!, _optionalMeta));
    } else if (isInserting) {
      context.missing(_optionalMeta);
    }
    if (data.containsKey('habit_id')) {
      context.handle(_habitIdMeta, habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineStep map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineStep(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      routineId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}routine_id'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      durationSec: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}duration_sec'])!,
      shortSec: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}short_sec']),
      hasTimer: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}has_timer'])!,
      optional: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}optional'])!,
      habitId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}habit_id']),
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $RoutineStepRowsTable createAlias(String alias) {
    return $RoutineStepRowsTable(attachedDatabase, alias);
  }
}

class RoutineStepRowsCompanion extends UpdateCompanion<RoutineStep> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> routineId;
  final Value<String> title;
  final Value<int> durationSec;
  final Value<int?> shortSec;
  final Value<bool> hasTimer;
  final Value<bool> optional;
  final Value<String?> habitId;
  final Value<double> sortOrder;
  final Value<int> rowid;
  const RoutineStepRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.routineId = const Value.absent(),
    this.title = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.shortSec = const Value.absent(),
    this.hasTimer = const Value.absent(),
    this.optional = const Value.absent(),
    this.habitId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineStepRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String routineId,
    required String title,
    required int durationSec,
    this.shortSec = const Value.absent(),
    required bool hasTimer,
    required bool optional,
    this.habitId = const Value.absent(),
    required double sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       routineId = Value(routineId),
       title = Value(title),
       durationSec = Value(durationSec),
       hasTimer = Value(hasTimer),
       optional = Value(optional),
       sortOrder = Value(sortOrder);
  static Insertable<RoutineStep> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? routineId,
    Expression<String>? title,
    Expression<int>? durationSec,
    Expression<int>? shortSec,
    Expression<bool>? hasTimer,
    Expression<bool>? optional,
    Expression<String>? habitId,
    Expression<double>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (routineId != null) 'routine_id': routineId,
      if (title != null) 'title': title,
      if (durationSec != null) 'duration_sec': durationSec,
      if (shortSec != null) 'short_sec': shortSec,
      if (hasTimer != null) 'has_timer': hasTimer,
      if (optional != null) 'optional': optional,
      if (habitId != null) 'habit_id': habitId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineStepRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? routineId,
    Value<String>? title,
    Value<int>? durationSec,
    Value<int?>? shortSec,
    Value<bool>? hasTimer,
    Value<bool>? optional,
    Value<String?>? habitId,
    Value<double>? sortOrder,
    Value<int>? rowid,
  }) {
    return RoutineStepRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      routineId: routineId ?? this.routineId,
      title: title ?? this.title,
      durationSec: durationSec ?? this.durationSec,
      shortSec: shortSec ?? this.shortSec,
      hasTimer: hasTimer ?? this.hasTimer,
      optional: optional ?? this.optional,
      habitId: habitId ?? this.habitId,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (shortSec.present) {
      map['short_sec'] = Variable<int>(shortSec.value);
    }
    if (hasTimer.present) {
      map['has_timer'] = Variable<bool>(hasTimer.value);
    }
    if (optional.present) {
      map['optional'] = Variable<bool>(optional.value);
    }
    if (habitId.present) {
      map['habit_id'] = Variable<String>(habitId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineStepRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('routineId: $routineId, ')
          ..write('title: $title, ')
          ..write('durationSec: $durationSec, ')
          ..write('shortSec: $shortSec, ')
          ..write('hasTimer: $hasTimer, ')
          ..write('optional: $optional, ')
          ..write('habitId: $habitId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineRunRowsTable extends RoutineRunRows with TableInfo<$RoutineRunRowsTable, RoutineRun> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineRunRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta('routineId');
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logicalDayMeta = const VerificationMeta('logicalDay');
  @override
  late final GeneratedColumn<String> logicalDay = GeneratedColumn<String>(
    'logical_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RunVersion, String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<RunVersion>($RoutineRunRowsTable.$converterversion);
  @override
  late final GeneratedColumnWithTypeConverter<RunStatus, String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<RunStatus>($RoutineRunRowsTable.$converterstatus);
  static const VerificationMeta _startedAtMeta = const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta('endedAt');
  @override
  late final GeneratedColumn<int> endedAt = GeneratedColumn<int>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepIndexMeta = const VerificationMeta('stepIndex');
  @override
  late final GeneratedColumn<int> stepIndex = GeneratedColumn<int>(
    'step_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepStartedAtMeta = const VerificationMeta('stepStartedAt');
  @override
  late final GeneratedColumn<int> stepStartedAt = GeneratedColumn<int>(
    'step_started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepExtraSecMeta = const VerificationMeta('stepExtraSec');
  @override
  late final GeneratedColumn<int> stepExtraSec = GeneratedColumn<int>(
    'step_extra_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta('pausedAt');
  @override
  late final GeneratedColumn<int> pausedAt = GeneratedColumn<int>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedMsMeta = const VerificationMeta('pausedMs');
  @override
  late final GeneratedColumn<int> pausedMs = GeneratedColumn<int>(
    'paused_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> doneSteps = GeneratedColumn<String>(
    'done_steps',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($RoutineRunRowsTable.$converterdoneSteps);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> skippedSteps = GeneratedColumn<String>(
    'skipped_steps',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($RoutineRunRowsTable.$converterskippedSteps);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    routineId,
    logicalDay,
    version,
    status,
    startedAt,
    endedAt,
    stepIndex,
    stepStartedAt,
    stepExtraSec,
    pausedAt,
    pausedMs,
    doneSteps,
    skippedSteps,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_runs';
  @override
  VerificationContext validateIntegrity(Insertable<RoutineRun> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('routine_id')) {
      context.handle(_routineIdMeta, routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta));
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('logical_day')) {
      context.handle(_logicalDayMeta, logicalDay.isAcceptableOrUnknown(data['logical_day']!, _logicalDayMeta));
    } else if (isInserting) {
      context.missing(_logicalDayMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta, startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(_endedAtMeta, endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta));
    }
    if (data.containsKey('step_index')) {
      context.handle(_stepIndexMeta, stepIndex.isAcceptableOrUnknown(data['step_index']!, _stepIndexMeta));
    } else if (isInserting) {
      context.missing(_stepIndexMeta);
    }
    if (data.containsKey('step_started_at')) {
      context.handle(_stepStartedAtMeta, stepStartedAt.isAcceptableOrUnknown(data['step_started_at']!, _stepStartedAtMeta));
    } else if (isInserting) {
      context.missing(_stepStartedAtMeta);
    }
    if (data.containsKey('step_extra_sec')) {
      context.handle(_stepExtraSecMeta, stepExtraSec.isAcceptableOrUnknown(data['step_extra_sec']!, _stepExtraSecMeta));
    } else if (isInserting) {
      context.missing(_stepExtraSecMeta);
    }
    if (data.containsKey('paused_at')) {
      context.handle(_pausedAtMeta, pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta));
    }
    if (data.containsKey('paused_ms')) {
      context.handle(_pausedMsMeta, pausedMs.isAcceptableOrUnknown(data['paused_ms']!, _pausedMsMeta));
    } else if (isInserting) {
      context.missing(_pausedMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineRun map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineRun(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      routineId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}routine_id'])!,
      logicalDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}logical_day'])!,
      version: $RoutineRunRowsTable.$converterversion.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}version'])!,
      ),
      status: $RoutineRunRowsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      ),
      startedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}started_at'])!,
      endedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}ended_at']),
      stepIndex: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}step_index'])!,
      stepStartedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}step_started_at'])!,
      stepExtraSec: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}step_extra_sec'])!,
      pausedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}paused_at']),
      pausedMs: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}paused_ms'])!,
      doneSteps: $RoutineRunRowsTable.$converterdoneSteps.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}done_steps'])!,
      ),
      skippedSteps: $RoutineRunRowsTable.$converterskippedSteps.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}skipped_steps'])!,
      ),
    );
  }

  @override
  $RoutineRunRowsTable createAlias(String alias) {
    return $RoutineRunRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RunVersion, String, String> $converterversion = const EnumNameConverter<RunVersion>(RunVersion.values);
  static JsonTypeConverter2<RunStatus, String, String> $converterstatus = const EnumNameConverter<RunStatus>(RunStatus.values);
  static TypeConverter<List<String>, String> $converterdoneSteps = const StringListConverter();
  static TypeConverter<List<String>, String> $converterskippedSteps = const StringListConverter();
}

class RoutineRunRowsCompanion extends UpdateCompanion<RoutineRun> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> routineId;
  final Value<String> logicalDay;
  final Value<RunVersion> version;
  final Value<RunStatus> status;
  final Value<int> startedAt;
  final Value<int?> endedAt;
  final Value<int> stepIndex;
  final Value<int> stepStartedAt;
  final Value<int> stepExtraSec;
  final Value<int?> pausedAt;
  final Value<int> pausedMs;
  final Value<List<String>> doneSteps;
  final Value<List<String>> skippedSteps;
  final Value<int> rowid;
  const RoutineRunRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.routineId = const Value.absent(),
    this.logicalDay = const Value.absent(),
    this.version = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.stepIndex = const Value.absent(),
    this.stepStartedAt = const Value.absent(),
    this.stepExtraSec = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.pausedMs = const Value.absent(),
    this.doneSteps = const Value.absent(),
    this.skippedSteps = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineRunRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String routineId,
    required String logicalDay,
    required RunVersion version,
    required RunStatus status,
    required int startedAt,
    this.endedAt = const Value.absent(),
    required int stepIndex,
    required int stepStartedAt,
    required int stepExtraSec,
    this.pausedAt = const Value.absent(),
    required int pausedMs,
    required List<String> doneSteps,
    required List<String> skippedSteps,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       routineId = Value(routineId),
       logicalDay = Value(logicalDay),
       version = Value(version),
       status = Value(status),
       startedAt = Value(startedAt),
       stepIndex = Value(stepIndex),
       stepStartedAt = Value(stepStartedAt),
       stepExtraSec = Value(stepExtraSec),
       pausedMs = Value(pausedMs),
       doneSteps = Value(doneSteps),
       skippedSteps = Value(skippedSteps);
  static Insertable<RoutineRun> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? routineId,
    Expression<String>? logicalDay,
    Expression<String>? version,
    Expression<String>? status,
    Expression<int>? startedAt,
    Expression<int>? endedAt,
    Expression<int>? stepIndex,
    Expression<int>? stepStartedAt,
    Expression<int>? stepExtraSec,
    Expression<int>? pausedAt,
    Expression<int>? pausedMs,
    Expression<String>? doneSteps,
    Expression<String>? skippedSteps,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (routineId != null) 'routine_id': routineId,
      if (logicalDay != null) 'logical_day': logicalDay,
      if (version != null) 'version': version,
      if (status != null) 'status': status,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (stepIndex != null) 'step_index': stepIndex,
      if (stepStartedAt != null) 'step_started_at': stepStartedAt,
      if (stepExtraSec != null) 'step_extra_sec': stepExtraSec,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (pausedMs != null) 'paused_ms': pausedMs,
      if (doneSteps != null) 'done_steps': doneSteps,
      if (skippedSteps != null) 'skipped_steps': skippedSteps,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineRunRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? routineId,
    Value<String>? logicalDay,
    Value<RunVersion>? version,
    Value<RunStatus>? status,
    Value<int>? startedAt,
    Value<int?>? endedAt,
    Value<int>? stepIndex,
    Value<int>? stepStartedAt,
    Value<int>? stepExtraSec,
    Value<int?>? pausedAt,
    Value<int>? pausedMs,
    Value<List<String>>? doneSteps,
    Value<List<String>>? skippedSteps,
    Value<int>? rowid,
  }) {
    return RoutineRunRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      routineId: routineId ?? this.routineId,
      logicalDay: logicalDay ?? this.logicalDay,
      version: version ?? this.version,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      stepIndex: stepIndex ?? this.stepIndex,
      stepStartedAt: stepStartedAt ?? this.stepStartedAt,
      stepExtraSec: stepExtraSec ?? this.stepExtraSec,
      pausedAt: pausedAt ?? this.pausedAt,
      pausedMs: pausedMs ?? this.pausedMs,
      doneSteps: doneSteps ?? this.doneSteps,
      skippedSteps: skippedSteps ?? this.skippedSteps,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (logicalDay.present) {
      map['logical_day'] = Variable<String>(logicalDay.value);
    }
    if (version.present) {
      map['version'] = Variable<String>($RoutineRunRowsTable.$converterversion.toSql(version.value));
    }
    if (status.present) {
      map['status'] = Variable<String>($RoutineRunRowsTable.$converterstatus.toSql(status.value));
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(endedAt.value);
    }
    if (stepIndex.present) {
      map['step_index'] = Variable<int>(stepIndex.value);
    }
    if (stepStartedAt.present) {
      map['step_started_at'] = Variable<int>(stepStartedAt.value);
    }
    if (stepExtraSec.present) {
      map['step_extra_sec'] = Variable<int>(stepExtraSec.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<int>(pausedAt.value);
    }
    if (pausedMs.present) {
      map['paused_ms'] = Variable<int>(pausedMs.value);
    }
    if (doneSteps.present) {
      map['done_steps'] = Variable<String>($RoutineRunRowsTable.$converterdoneSteps.toSql(doneSteps.value));
    }
    if (skippedSteps.present) {
      map['skipped_steps'] = Variable<String>($RoutineRunRowsTable.$converterskippedSteps.toSql(skippedSteps.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineRunRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('routineId: $routineId, ')
          ..write('logicalDay: $logicalDay, ')
          ..write('version: $version, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('stepIndex: $stepIndex, ')
          ..write('stepStartedAt: $stepStartedAt, ')
          ..write('stepExtraSec: $stepExtraSec, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pausedMs: $pausedMs, ')
          ..write('doneSteps: $doneSteps, ')
          ..write('skippedSteps: $skippedSteps, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SleepPlanRowsTable extends SleepPlanRows with TableInfo<$SleepPlanRowsTable, SleepPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SleepPlanRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wakeMinMeta = const VerificationMeta('wakeMin');
  @override
  late final GeneratedColumn<int> wakeMin = GeneratedColumn<int>(
    'wake_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _freeWakeMinMeta = const VerificationMeta('freeWakeMin');
  @override
  late final GeneratedColumn<int> freeWakeMin = GeneratedColumn<int>(
    'free_wake_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> freeDays = GeneratedColumn<String>(
    'free_days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<int>>($SleepPlanRowsTable.$converterfreeDays);
  static const VerificationMeta _targetMinMeta = const VerificationMeta('targetMin');
  @override
  late final GeneratedColumn<int> targetMin = GeneratedColumn<int>(
    'target_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _windDownMinMeta = const VerificationMeta('windDownMin');
  @override
  late final GeneratedColumn<int> windDownMin = GeneratedColumn<int>(
    'wind_down_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alarmOnMeta = const VerificationMeta('alarmOn');
  @override
  late final GeneratedColumn<bool> alarmOn = GeneratedColumn<bool>(
    'alarm_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("alarm_on" IN (0, 1))'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<WakeCheck, String> wakeCheck = GeneratedColumn<String>(
    'wake_check',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<WakeCheck>($SleepPlanRowsTable.$converterwakeCheck);
  static const VerificationMeta _shiftFromMinMeta = const VerificationMeta('shiftFromMin');
  @override
  late final GeneratedColumn<int> shiftFromMin = GeneratedColumn<int>(
    'shift_from_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shiftToMinMeta = const VerificationMeta('shiftToMin');
  @override
  late final GeneratedColumn<int> shiftToMin = GeneratedColumn<int>(
    'shift_to_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shiftStartDayMeta = const VerificationMeta('shiftStartDay');
  @override
  late final GeneratedColumn<String> shiftStartDay = GeneratedColumn<String>(
    'shift_start_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shiftHeldDaysMeta = const VerificationMeta('shiftHeldDays');
  @override
  late final GeneratedColumn<int> shiftHeldDays = GeneratedColumn<int>(
    'shift_held_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    wakeMin,
    freeWakeMin,
    freeDays,
    targetMin,
    windDownMin,
    alarmOn,
    wakeCheck,
    shiftFromMin,
    shiftToMin,
    shiftStartDay,
    shiftHeldDays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sleep_plans';
  @override
  VerificationContext validateIntegrity(Insertable<SleepPlan> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('wake_min')) {
      context.handle(_wakeMinMeta, wakeMin.isAcceptableOrUnknown(data['wake_min']!, _wakeMinMeta));
    } else if (isInserting) {
      context.missing(_wakeMinMeta);
    }
    if (data.containsKey('free_wake_min')) {
      context.handle(_freeWakeMinMeta, freeWakeMin.isAcceptableOrUnknown(data['free_wake_min']!, _freeWakeMinMeta));
    } else if (isInserting) {
      context.missing(_freeWakeMinMeta);
    }
    if (data.containsKey('target_min')) {
      context.handle(_targetMinMeta, targetMin.isAcceptableOrUnknown(data['target_min']!, _targetMinMeta));
    } else if (isInserting) {
      context.missing(_targetMinMeta);
    }
    if (data.containsKey('wind_down_min')) {
      context.handle(_windDownMinMeta, windDownMin.isAcceptableOrUnknown(data['wind_down_min']!, _windDownMinMeta));
    } else if (isInserting) {
      context.missing(_windDownMinMeta);
    }
    if (data.containsKey('alarm_on')) {
      context.handle(_alarmOnMeta, alarmOn.isAcceptableOrUnknown(data['alarm_on']!, _alarmOnMeta));
    } else if (isInserting) {
      context.missing(_alarmOnMeta);
    }
    if (data.containsKey('shift_from_min')) {
      context.handle(_shiftFromMinMeta, shiftFromMin.isAcceptableOrUnknown(data['shift_from_min']!, _shiftFromMinMeta));
    }
    if (data.containsKey('shift_to_min')) {
      context.handle(_shiftToMinMeta, shiftToMin.isAcceptableOrUnknown(data['shift_to_min']!, _shiftToMinMeta));
    }
    if (data.containsKey('shift_start_day')) {
      context.handle(_shiftStartDayMeta, shiftStartDay.isAcceptableOrUnknown(data['shift_start_day']!, _shiftStartDayMeta));
    }
    if (data.containsKey('shift_held_days')) {
      context.handle(_shiftHeldDaysMeta, shiftHeldDays.isAcceptableOrUnknown(data['shift_held_days']!, _shiftHeldDaysMeta));
    } else if (isInserting) {
      context.missing(_shiftHeldDaysMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SleepPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SleepPlan(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      wakeMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}wake_min'])!,
      freeWakeMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}free_wake_min'])!,
      freeDays: $SleepPlanRowsTable.$converterfreeDays.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}free_days'])!,
      ),
      targetMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}target_min'])!,
      windDownMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}wind_down_min'])!,
      alarmOn: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}alarm_on'])!,
      wakeCheck: $SleepPlanRowsTable.$converterwakeCheck.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}wake_check'])!,
      ),
      shiftFromMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}shift_from_min']),
      shiftToMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}shift_to_min']),
      shiftStartDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}shift_start_day']),
      shiftHeldDays: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}shift_held_days'])!,
    );
  }

  @override
  $SleepPlanRowsTable createAlias(String alias) {
    return $SleepPlanRowsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<int>, String> $converterfreeDays = const IntListConverter();
  static JsonTypeConverter2<WakeCheck, String, String> $converterwakeCheck = const EnumNameConverter<WakeCheck>(WakeCheck.values);
}

class SleepPlanRowsCompanion extends UpdateCompanion<SleepPlan> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<int> wakeMin;
  final Value<int> freeWakeMin;
  final Value<List<int>> freeDays;
  final Value<int> targetMin;
  final Value<int> windDownMin;
  final Value<bool> alarmOn;
  final Value<WakeCheck> wakeCheck;
  final Value<int?> shiftFromMin;
  final Value<int?> shiftToMin;
  final Value<String?> shiftStartDay;
  final Value<int> shiftHeldDays;
  final Value<int> rowid;
  const SleepPlanRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.wakeMin = const Value.absent(),
    this.freeWakeMin = const Value.absent(),
    this.freeDays = const Value.absent(),
    this.targetMin = const Value.absent(),
    this.windDownMin = const Value.absent(),
    this.alarmOn = const Value.absent(),
    this.wakeCheck = const Value.absent(),
    this.shiftFromMin = const Value.absent(),
    this.shiftToMin = const Value.absent(),
    this.shiftStartDay = const Value.absent(),
    this.shiftHeldDays = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SleepPlanRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required int wakeMin,
    required int freeWakeMin,
    required List<int> freeDays,
    required int targetMin,
    required int windDownMin,
    required bool alarmOn,
    required WakeCheck wakeCheck,
    this.shiftFromMin = const Value.absent(),
    this.shiftToMin = const Value.absent(),
    this.shiftStartDay = const Value.absent(),
    required int shiftHeldDays,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       wakeMin = Value(wakeMin),
       freeWakeMin = Value(freeWakeMin),
       freeDays = Value(freeDays),
       targetMin = Value(targetMin),
       windDownMin = Value(windDownMin),
       alarmOn = Value(alarmOn),
       wakeCheck = Value(wakeCheck),
       shiftHeldDays = Value(shiftHeldDays);
  static Insertable<SleepPlan> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<int>? wakeMin,
    Expression<int>? freeWakeMin,
    Expression<String>? freeDays,
    Expression<int>? targetMin,
    Expression<int>? windDownMin,
    Expression<bool>? alarmOn,
    Expression<String>? wakeCheck,
    Expression<int>? shiftFromMin,
    Expression<int>? shiftToMin,
    Expression<String>? shiftStartDay,
    Expression<int>? shiftHeldDays,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (wakeMin != null) 'wake_min': wakeMin,
      if (freeWakeMin != null) 'free_wake_min': freeWakeMin,
      if (freeDays != null) 'free_days': freeDays,
      if (targetMin != null) 'target_min': targetMin,
      if (windDownMin != null) 'wind_down_min': windDownMin,
      if (alarmOn != null) 'alarm_on': alarmOn,
      if (wakeCheck != null) 'wake_check': wakeCheck,
      if (shiftFromMin != null) 'shift_from_min': shiftFromMin,
      if (shiftToMin != null) 'shift_to_min': shiftToMin,
      if (shiftStartDay != null) 'shift_start_day': shiftStartDay,
      if (shiftHeldDays != null) 'shift_held_days': shiftHeldDays,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SleepPlanRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<int>? wakeMin,
    Value<int>? freeWakeMin,
    Value<List<int>>? freeDays,
    Value<int>? targetMin,
    Value<int>? windDownMin,
    Value<bool>? alarmOn,
    Value<WakeCheck>? wakeCheck,
    Value<int?>? shiftFromMin,
    Value<int?>? shiftToMin,
    Value<String?>? shiftStartDay,
    Value<int>? shiftHeldDays,
    Value<int>? rowid,
  }) {
    return SleepPlanRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      wakeMin: wakeMin ?? this.wakeMin,
      freeWakeMin: freeWakeMin ?? this.freeWakeMin,
      freeDays: freeDays ?? this.freeDays,
      targetMin: targetMin ?? this.targetMin,
      windDownMin: windDownMin ?? this.windDownMin,
      alarmOn: alarmOn ?? this.alarmOn,
      wakeCheck: wakeCheck ?? this.wakeCheck,
      shiftFromMin: shiftFromMin ?? this.shiftFromMin,
      shiftToMin: shiftToMin ?? this.shiftToMin,
      shiftStartDay: shiftStartDay ?? this.shiftStartDay,
      shiftHeldDays: shiftHeldDays ?? this.shiftHeldDays,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (wakeMin.present) {
      map['wake_min'] = Variable<int>(wakeMin.value);
    }
    if (freeWakeMin.present) {
      map['free_wake_min'] = Variable<int>(freeWakeMin.value);
    }
    if (freeDays.present) {
      map['free_days'] = Variable<String>($SleepPlanRowsTable.$converterfreeDays.toSql(freeDays.value));
    }
    if (targetMin.present) {
      map['target_min'] = Variable<int>(targetMin.value);
    }
    if (windDownMin.present) {
      map['wind_down_min'] = Variable<int>(windDownMin.value);
    }
    if (alarmOn.present) {
      map['alarm_on'] = Variable<bool>(alarmOn.value);
    }
    if (wakeCheck.present) {
      map['wake_check'] = Variable<String>($SleepPlanRowsTable.$converterwakeCheck.toSql(wakeCheck.value));
    }
    if (shiftFromMin.present) {
      map['shift_from_min'] = Variable<int>(shiftFromMin.value);
    }
    if (shiftToMin.present) {
      map['shift_to_min'] = Variable<int>(shiftToMin.value);
    }
    if (shiftStartDay.present) {
      map['shift_start_day'] = Variable<String>(shiftStartDay.value);
    }
    if (shiftHeldDays.present) {
      map['shift_held_days'] = Variable<int>(shiftHeldDays.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SleepPlanRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('wakeMin: $wakeMin, ')
          ..write('freeWakeMin: $freeWakeMin, ')
          ..write('freeDays: $freeDays, ')
          ..write('targetMin: $targetMin, ')
          ..write('windDownMin: $windDownMin, ')
          ..write('alarmOn: $alarmOn, ')
          ..write('wakeCheck: $wakeCheck, ')
          ..write('shiftFromMin: $shiftFromMin, ')
          ..write('shiftToMin: $shiftToMin, ')
          ..write('shiftStartDay: $shiftStartDay, ')
          ..write('shiftHeldDays: $shiftHeldDays, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SleepLogRowsTable extends SleepLogRows with TableInfo<$SleepLogRowsTable, SleepLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SleepLogRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _logicalDayMeta = const VerificationMeta('logicalDay');
  @override
  late final GeneratedColumn<String> logicalDay = GeneratedColumn<String>(
    'logical_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bedAtMeta = const VerificationMeta('bedAt');
  @override
  late final GeneratedColumn<int> bedAt = GeneratedColumn<int>(
    'bed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wakeAtMeta = const VerificationMeta('wakeAt');
  @override
  late final GeneratedColumn<int> wakeAt = GeneratedColumn<int>(
    'wake_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _asleepMinMeta = const VerificationMeta('asleepMin');
  @override
  late final GeneratedColumn<int> asleepMin = GeneratedColumn<int>(
    'asleep_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DataSource, String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<DataSource>($SleepLogRowsTable.$convertersource);
  static const VerificationMeta _externalIdMeta = const VerificationMeta('externalId');
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
    'external_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta('quality');
  @override
  late final GeneratedColumn<int> quality = GeneratedColumn<int>(
    'quality',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    logicalDay,
    bedAt,
    wakeAt,
    asleepMin,
    source,
    externalId,
    quality,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sleep_logs';
  @override
  VerificationContext validateIntegrity(Insertable<SleepLog> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('logical_day')) {
      context.handle(_logicalDayMeta, logicalDay.isAcceptableOrUnknown(data['logical_day']!, _logicalDayMeta));
    } else if (isInserting) {
      context.missing(_logicalDayMeta);
    }
    if (data.containsKey('bed_at')) {
      context.handle(_bedAtMeta, bedAt.isAcceptableOrUnknown(data['bed_at']!, _bedAtMeta));
    } else if (isInserting) {
      context.missing(_bedAtMeta);
    }
    if (data.containsKey('wake_at')) {
      context.handle(_wakeAtMeta, wakeAt.isAcceptableOrUnknown(data['wake_at']!, _wakeAtMeta));
    } else if (isInserting) {
      context.missing(_wakeAtMeta);
    }
    if (data.containsKey('asleep_min')) {
      context.handle(_asleepMinMeta, asleepMin.isAcceptableOrUnknown(data['asleep_min']!, _asleepMinMeta));
    } else if (isInserting) {
      context.missing(_asleepMinMeta);
    }
    if (data.containsKey('external_id')) {
      context.handle(_externalIdMeta, externalId.isAcceptableOrUnknown(data['external_id']!, _externalIdMeta));
    }
    if (data.containsKey('quality')) {
      context.handle(_qualityMeta, quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SleepLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SleepLog(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      logicalDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}logical_day'])!,
      bedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}bed_at'])!,
      wakeAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}wake_at'])!,
      asleepMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}asleep_min'])!,
      source: $SleepLogRowsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      ),
      externalId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}external_id']),
      quality: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}quality']),
    );
  }

  @override
  $SleepLogRowsTable createAlias(String alias) {
    return $SleepLogRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DataSource, String, String> $convertersource = const EnumNameConverter<DataSource>(DataSource.values);
}

class SleepLogRowsCompanion extends UpdateCompanion<SleepLog> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> logicalDay;
  final Value<int> bedAt;
  final Value<int> wakeAt;
  final Value<int> asleepMin;
  final Value<DataSource> source;
  final Value<String?> externalId;
  final Value<int?> quality;
  final Value<int> rowid;
  const SleepLogRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.logicalDay = const Value.absent(),
    this.bedAt = const Value.absent(),
    this.wakeAt = const Value.absent(),
    this.asleepMin = const Value.absent(),
    this.source = const Value.absent(),
    this.externalId = const Value.absent(),
    this.quality = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SleepLogRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String logicalDay,
    required int bedAt,
    required int wakeAt,
    required int asleepMin,
    required DataSource source,
    this.externalId = const Value.absent(),
    this.quality = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       logicalDay = Value(logicalDay),
       bedAt = Value(bedAt),
       wakeAt = Value(wakeAt),
       asleepMin = Value(asleepMin),
       source = Value(source);
  static Insertable<SleepLog> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? logicalDay,
    Expression<int>? bedAt,
    Expression<int>? wakeAt,
    Expression<int>? asleepMin,
    Expression<String>? source,
    Expression<String>? externalId,
    Expression<int>? quality,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (logicalDay != null) 'logical_day': logicalDay,
      if (bedAt != null) 'bed_at': bedAt,
      if (wakeAt != null) 'wake_at': wakeAt,
      if (asleepMin != null) 'asleep_min': asleepMin,
      if (source != null) 'source': source,
      if (externalId != null) 'external_id': externalId,
      if (quality != null) 'quality': quality,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SleepLogRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? logicalDay,
    Value<int>? bedAt,
    Value<int>? wakeAt,
    Value<int>? asleepMin,
    Value<DataSource>? source,
    Value<String?>? externalId,
    Value<int?>? quality,
    Value<int>? rowid,
  }) {
    return SleepLogRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      logicalDay: logicalDay ?? this.logicalDay,
      bedAt: bedAt ?? this.bedAt,
      wakeAt: wakeAt ?? this.wakeAt,
      asleepMin: asleepMin ?? this.asleepMin,
      source: source ?? this.source,
      externalId: externalId ?? this.externalId,
      quality: quality ?? this.quality,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (logicalDay.present) {
      map['logical_day'] = Variable<String>(logicalDay.value);
    }
    if (bedAt.present) {
      map['bed_at'] = Variable<int>(bedAt.value);
    }
    if (wakeAt.present) {
      map['wake_at'] = Variable<int>(wakeAt.value);
    }
    if (asleepMin.present) {
      map['asleep_min'] = Variable<int>(asleepMin.value);
    }
    if (source.present) {
      map['source'] = Variable<String>($SleepLogRowsTable.$convertersource.toSql(source.value));
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (quality.present) {
      map['quality'] = Variable<int>(quality.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SleepLogRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('logicalDay: $logicalDay, ')
          ..write('bedAt: $bedAt, ')
          ..write('wakeAt: $wakeAt, ')
          ..write('asleepMin: $asleepMin, ')
          ..write('source: $source, ')
          ..write('externalId: $externalId, ')
          ..write('quality: $quality, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FocusSessionRowsTable extends FocusSessionRows with TableInfo<$FocusSessionRowsTable, FocusSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FocusSessionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _logicalDayMeta = const VerificationMeta('logicalDay');
  @override
  late final GeneratedColumn<String> logicalDay = GeneratedColumn<String>(
    'logical_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countUpMeta = const VerificationMeta('countUp');
  @override
  late final GeneratedColumn<bool> countUp = GeneratedColumn<bool>(
    'count_up',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("count_up" IN (0, 1))'),
  );
  static const VerificationMeta _plannedMinMeta = const VerificationMeta('plannedMin');
  @override
  late final GeneratedColumn<int> plannedMin = GeneratedColumn<int>(
    'planned_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _breakMinMeta = const VerificationMeta('breakMin');
  @override
  late final GeneratedColumn<int> breakMin = GeneratedColumn<int>(
    'break_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intentionMeta = const VerificationMeta('intention');
  @override
  late final GeneratedColumn<String> intention = GeneratedColumn<String>(
    'intention',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deepMeta = const VerificationMeta('deep');
  @override
  late final GeneratedColumn<bool> deep = GeneratedColumn<bool>(
    'deep',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deep" IN (0, 1))'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<RunStatus, String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<RunStatus>($FocusSessionRowsTable.$converterstatus);
  static const VerificationMeta _startedAtMeta = const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta('endedAt');
  @override
  late final GeneratedColumn<int> endedAt = GeneratedColumn<int>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta('pausedAt');
  @override
  late final GeneratedColumn<int> pausedAt = GeneratedColumn<int>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedMsMeta = const VerificationMeta('pausedMs');
  @override
  late final GeneratedColumn<int> pausedMs = GeneratedColumn<int>(
    'paused_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _focusedMinMeta = const VerificationMeta('focusedMin');
  @override
  late final GeneratedColumn<int> focusedMin = GeneratedColumn<int>(
    'focused_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FocusOutcome?, String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<FocusOutcome?>($FocusSessionRowsTable.$converteroutcomen);
  static const VerificationMeta _distractionsMeta = const VerificationMeta('distractions');
  @override
  late final GeneratedColumn<int> distractions = GeneratedColumn<int>(
    'distractions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    logicalDay,
    taskId,
    bookId,
    projectId,
    countUp,
    plannedMin,
    breakMin,
    intention,
    deep,
    status,
    startedAt,
    endedAt,
    pausedAt,
    pausedMs,
    focusedMin,
    outcome,
    distractions,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'focus_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<FocusSession> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('logical_day')) {
      context.handle(_logicalDayMeta, logicalDay.isAcceptableOrUnknown(data['logical_day']!, _logicalDayMeta));
    } else if (isInserting) {
      context.missing(_logicalDayMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(_taskIdMeta, taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta, bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta, projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    }
    if (data.containsKey('count_up')) {
      context.handle(_countUpMeta, countUp.isAcceptableOrUnknown(data['count_up']!, _countUpMeta));
    } else if (isInserting) {
      context.missing(_countUpMeta);
    }
    if (data.containsKey('planned_min')) {
      context.handle(_plannedMinMeta, plannedMin.isAcceptableOrUnknown(data['planned_min']!, _plannedMinMeta));
    } else if (isInserting) {
      context.missing(_plannedMinMeta);
    }
    if (data.containsKey('break_min')) {
      context.handle(_breakMinMeta, breakMin.isAcceptableOrUnknown(data['break_min']!, _breakMinMeta));
    } else if (isInserting) {
      context.missing(_breakMinMeta);
    }
    if (data.containsKey('intention')) {
      context.handle(_intentionMeta, intention.isAcceptableOrUnknown(data['intention']!, _intentionMeta));
    } else if (isInserting) {
      context.missing(_intentionMeta);
    }
    if (data.containsKey('deep')) {
      context.handle(_deepMeta, deep.isAcceptableOrUnknown(data['deep']!, _deepMeta));
    } else if (isInserting) {
      context.missing(_deepMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta, startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(_endedAtMeta, endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta));
    }
    if (data.containsKey('paused_at')) {
      context.handle(_pausedAtMeta, pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta));
    }
    if (data.containsKey('paused_ms')) {
      context.handle(_pausedMsMeta, pausedMs.isAcceptableOrUnknown(data['paused_ms']!, _pausedMsMeta));
    } else if (isInserting) {
      context.missing(_pausedMsMeta);
    }
    if (data.containsKey('focused_min')) {
      context.handle(_focusedMinMeta, focusedMin.isAcceptableOrUnknown(data['focused_min']!, _focusedMinMeta));
    } else if (isInserting) {
      context.missing(_focusedMinMeta);
    }
    if (data.containsKey('distractions')) {
      context.handle(_distractionsMeta, distractions.isAcceptableOrUnknown(data['distractions']!, _distractionsMeta));
    } else if (isInserting) {
      context.missing(_distractionsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FocusSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FocusSession(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      logicalDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}logical_day'])!,
      taskId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}task_id']),
      bookId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}book_id']),
      projectId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project_id']),
      countUp: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}count_up'])!,
      plannedMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}planned_min'])!,
      breakMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}break_min'])!,
      intention: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}intention'])!,
      deep: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deep'])!,
      status: $FocusSessionRowsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      ),
      startedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}started_at'])!,
      endedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}ended_at']),
      pausedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}paused_at']),
      pausedMs: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}paused_ms'])!,
      focusedMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}focused_min'])!,
      outcome: $FocusSessionRowsTable.$converteroutcomen.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}outcome']),
      ),
      distractions: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}distractions'])!,
    );
  }

  @override
  $FocusSessionRowsTable createAlias(String alias) {
    return $FocusSessionRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RunStatus, String, String> $converterstatus = const EnumNameConverter<RunStatus>(RunStatus.values);
  static JsonTypeConverter2<FocusOutcome, String, String> $converteroutcome = const EnumNameConverter<FocusOutcome>(FocusOutcome.values);
  static JsonTypeConverter2<FocusOutcome?, String?, String?> $converteroutcomen = JsonTypeConverter2.asNullable($converteroutcome);
}

class FocusSessionRowsCompanion extends UpdateCompanion<FocusSession> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> logicalDay;
  final Value<String?> taskId;
  final Value<String?> bookId;
  final Value<String?> projectId;
  final Value<bool> countUp;
  final Value<int> plannedMin;
  final Value<int> breakMin;
  final Value<String> intention;
  final Value<bool> deep;
  final Value<RunStatus> status;
  final Value<int> startedAt;
  final Value<int?> endedAt;
  final Value<int?> pausedAt;
  final Value<int> pausedMs;
  final Value<int> focusedMin;
  final Value<FocusOutcome?> outcome;
  final Value<int> distractions;
  final Value<int> rowid;
  const FocusSessionRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.logicalDay = const Value.absent(),
    this.taskId = const Value.absent(),
    this.bookId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.countUp = const Value.absent(),
    this.plannedMin = const Value.absent(),
    this.breakMin = const Value.absent(),
    this.intention = const Value.absent(),
    this.deep = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.pausedMs = const Value.absent(),
    this.focusedMin = const Value.absent(),
    this.outcome = const Value.absent(),
    this.distractions = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FocusSessionRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String logicalDay,
    this.taskId = const Value.absent(),
    this.bookId = const Value.absent(),
    this.projectId = const Value.absent(),
    required bool countUp,
    required int plannedMin,
    required int breakMin,
    required String intention,
    required bool deep,
    required RunStatus status,
    required int startedAt,
    this.endedAt = const Value.absent(),
    this.pausedAt = const Value.absent(),
    required int pausedMs,
    required int focusedMin,
    this.outcome = const Value.absent(),
    required int distractions,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       logicalDay = Value(logicalDay),
       countUp = Value(countUp),
       plannedMin = Value(plannedMin),
       breakMin = Value(breakMin),
       intention = Value(intention),
       deep = Value(deep),
       status = Value(status),
       startedAt = Value(startedAt),
       pausedMs = Value(pausedMs),
       focusedMin = Value(focusedMin),
       distractions = Value(distractions);
  static Insertable<FocusSession> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? logicalDay,
    Expression<String>? taskId,
    Expression<String>? bookId,
    Expression<String>? projectId,
    Expression<bool>? countUp,
    Expression<int>? plannedMin,
    Expression<int>? breakMin,
    Expression<String>? intention,
    Expression<bool>? deep,
    Expression<String>? status,
    Expression<int>? startedAt,
    Expression<int>? endedAt,
    Expression<int>? pausedAt,
    Expression<int>? pausedMs,
    Expression<int>? focusedMin,
    Expression<String>? outcome,
    Expression<int>? distractions,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (logicalDay != null) 'logical_day': logicalDay,
      if (taskId != null) 'task_id': taskId,
      if (bookId != null) 'book_id': bookId,
      if (projectId != null) 'project_id': projectId,
      if (countUp != null) 'count_up': countUp,
      if (plannedMin != null) 'planned_min': plannedMin,
      if (breakMin != null) 'break_min': breakMin,
      if (intention != null) 'intention': intention,
      if (deep != null) 'deep': deep,
      if (status != null) 'status': status,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (pausedMs != null) 'paused_ms': pausedMs,
      if (focusedMin != null) 'focused_min': focusedMin,
      if (outcome != null) 'outcome': outcome,
      if (distractions != null) 'distractions': distractions,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FocusSessionRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? logicalDay,
    Value<String?>? taskId,
    Value<String?>? bookId,
    Value<String?>? projectId,
    Value<bool>? countUp,
    Value<int>? plannedMin,
    Value<int>? breakMin,
    Value<String>? intention,
    Value<bool>? deep,
    Value<RunStatus>? status,
    Value<int>? startedAt,
    Value<int?>? endedAt,
    Value<int?>? pausedAt,
    Value<int>? pausedMs,
    Value<int>? focusedMin,
    Value<FocusOutcome?>? outcome,
    Value<int>? distractions,
    Value<int>? rowid,
  }) {
    return FocusSessionRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      logicalDay: logicalDay ?? this.logicalDay,
      taskId: taskId ?? this.taskId,
      bookId: bookId ?? this.bookId,
      projectId: projectId ?? this.projectId,
      countUp: countUp ?? this.countUp,
      plannedMin: plannedMin ?? this.plannedMin,
      breakMin: breakMin ?? this.breakMin,
      intention: intention ?? this.intention,
      deep: deep ?? this.deep,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      pausedAt: pausedAt ?? this.pausedAt,
      pausedMs: pausedMs ?? this.pausedMs,
      focusedMin: focusedMin ?? this.focusedMin,
      outcome: outcome ?? this.outcome,
      distractions: distractions ?? this.distractions,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (logicalDay.present) {
      map['logical_day'] = Variable<String>(logicalDay.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (countUp.present) {
      map['count_up'] = Variable<bool>(countUp.value);
    }
    if (plannedMin.present) {
      map['planned_min'] = Variable<int>(plannedMin.value);
    }
    if (breakMin.present) {
      map['break_min'] = Variable<int>(breakMin.value);
    }
    if (intention.present) {
      map['intention'] = Variable<String>(intention.value);
    }
    if (deep.present) {
      map['deep'] = Variable<bool>(deep.value);
    }
    if (status.present) {
      map['status'] = Variable<String>($FocusSessionRowsTable.$converterstatus.toSql(status.value));
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(endedAt.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<int>(pausedAt.value);
    }
    if (pausedMs.present) {
      map['paused_ms'] = Variable<int>(pausedMs.value);
    }
    if (focusedMin.present) {
      map['focused_min'] = Variable<int>(focusedMin.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>($FocusSessionRowsTable.$converteroutcomen.toSql(outcome.value));
    }
    if (distractions.present) {
      map['distractions'] = Variable<int>(distractions.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FocusSessionRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('logicalDay: $logicalDay, ')
          ..write('taskId: $taskId, ')
          ..write('bookId: $bookId, ')
          ..write('projectId: $projectId, ')
          ..write('countUp: $countUp, ')
          ..write('plannedMin: $plannedMin, ')
          ..write('breakMin: $breakMin, ')
          ..write('intention: $intention, ')
          ..write('deep: $deep, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pausedMs: $pausedMs, ')
          ..write('focusedMin: $focusedMin, ')
          ..write('outcome: $outcome, ')
          ..write('distractions: $distractions, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScreenGroupRowsTable extends ScreenGroupRows with TableInfo<$ScreenGroupRowsTable, ScreenGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScreenGroupRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _limitMinMeta = const VerificationMeta('limitMin');
  @override
  late final GeneratedColumn<int> limitMin = GeneratedColumn<int>(
    'limit_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalMinMeta = const VerificationMeta('goalMin');
  @override
  late final GeneratedColumn<int> goalMin = GeneratedColumn<int>(
    'goal_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baselineMinMeta = const VerificationMeta('baselineMin');
  @override
  late final GeneratedColumn<double> baselineMin = GeneratedColumn<double>(
    'baseline_min',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baselineStartMeta = const VerificationMeta('baselineStart');
  @override
  late final GeneratedColumn<String> baselineStart = GeneratedColumn<String>(
    'baseline_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shieldOnMeta = const VerificationMeta('shieldOn');
  @override
  late final GeneratedColumn<bool> shieldOn = GeneratedColumn<bool>(
    'shield_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("shield_on" IN (0, 1))'),
  );
  static const VerificationMeta _hasSelectionMeta = const VerificationMeta('hasSelection');
  @override
  late final GeneratedColumn<bool> hasSelection = GeneratedColumn<bool>(
    'has_selection',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("has_selection" IN (0, 1))'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    name,
    color,
    limitMin,
    goalMin,
    baselineMin,
    baselineStart,
    shieldOn,
    hasSelection,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'screen_groups';
  @override
  VerificationContext validateIntegrity(Insertable<ScreenGroup> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(_colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('limit_min')) {
      context.handle(_limitMinMeta, limitMin.isAcceptableOrUnknown(data['limit_min']!, _limitMinMeta));
    }
    if (data.containsKey('goal_min')) {
      context.handle(_goalMinMeta, goalMin.isAcceptableOrUnknown(data['goal_min']!, _goalMinMeta));
    } else if (isInserting) {
      context.missing(_goalMinMeta);
    }
    if (data.containsKey('baseline_min')) {
      context.handle(_baselineMinMeta, baselineMin.isAcceptableOrUnknown(data['baseline_min']!, _baselineMinMeta));
    }
    if (data.containsKey('baseline_start')) {
      context.handle(_baselineStartMeta, baselineStart.isAcceptableOrUnknown(data['baseline_start']!, _baselineStartMeta));
    } else if (isInserting) {
      context.missing(_baselineStartMeta);
    }
    if (data.containsKey('shield_on')) {
      context.handle(_shieldOnMeta, shieldOn.isAcceptableOrUnknown(data['shield_on']!, _shieldOnMeta));
    } else if (isInserting) {
      context.missing(_shieldOnMeta);
    }
    if (data.containsKey('has_selection')) {
      context.handle(_hasSelectionMeta, hasSelection.isAcceptableOrUnknown(data['has_selection']!, _hasSelectionMeta));
    } else if (isInserting) {
      context.missing(_hasSelectionMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScreenGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScreenGroup(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      color: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}color'])!,
      limitMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}limit_min']),
      goalMin: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}goal_min'])!,
      baselineMin: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}baseline_min']),
      baselineStart: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}baseline_start'])!,
      shieldOn: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}shield_on'])!,
      hasSelection: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}has_selection'])!,
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $ScreenGroupRowsTable createAlias(String alias) {
    return $ScreenGroupRowsTable(attachedDatabase, alias);
  }
}

class ScreenGroupRowsCompanion extends UpdateCompanion<ScreenGroup> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> name;
  final Value<int> color;
  final Value<int?> limitMin;
  final Value<int> goalMin;
  final Value<double?> baselineMin;
  final Value<String> baselineStart;
  final Value<bool> shieldOn;
  final Value<bool> hasSelection;
  final Value<double> sortOrder;
  final Value<int> rowid;
  const ScreenGroupRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.limitMin = const Value.absent(),
    this.goalMin = const Value.absent(),
    this.baselineMin = const Value.absent(),
    this.baselineStart = const Value.absent(),
    this.shieldOn = const Value.absent(),
    this.hasSelection = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScreenGroupRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String name,
    required int color,
    this.limitMin = const Value.absent(),
    required int goalMin,
    this.baselineMin = const Value.absent(),
    required String baselineStart,
    required bool shieldOn,
    required bool hasSelection,
    required double sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       name = Value(name),
       color = Value(color),
       goalMin = Value(goalMin),
       baselineStart = Value(baselineStart),
       shieldOn = Value(shieldOn),
       hasSelection = Value(hasSelection),
       sortOrder = Value(sortOrder);
  static Insertable<ScreenGroup> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? name,
    Expression<int>? color,
    Expression<int>? limitMin,
    Expression<int>? goalMin,
    Expression<double>? baselineMin,
    Expression<String>? baselineStart,
    Expression<bool>? shieldOn,
    Expression<bool>? hasSelection,
    Expression<double>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (limitMin != null) 'limit_min': limitMin,
      if (goalMin != null) 'goal_min': goalMin,
      if (baselineMin != null) 'baseline_min': baselineMin,
      if (baselineStart != null) 'baseline_start': baselineStart,
      if (shieldOn != null) 'shield_on': shieldOn,
      if (hasSelection != null) 'has_selection': hasSelection,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScreenGroupRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? name,
    Value<int>? color,
    Value<int?>? limitMin,
    Value<int>? goalMin,
    Value<double?>? baselineMin,
    Value<String>? baselineStart,
    Value<bool>? shieldOn,
    Value<bool>? hasSelection,
    Value<double>? sortOrder,
    Value<int>? rowid,
  }) {
    return ScreenGroupRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      color: color ?? this.color,
      limitMin: limitMin ?? this.limitMin,
      goalMin: goalMin ?? this.goalMin,
      baselineMin: baselineMin ?? this.baselineMin,
      baselineStart: baselineStart ?? this.baselineStart,
      shieldOn: shieldOn ?? this.shieldOn,
      hasSelection: hasSelection ?? this.hasSelection,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (limitMin.present) {
      map['limit_min'] = Variable<int>(limitMin.value);
    }
    if (goalMin.present) {
      map['goal_min'] = Variable<int>(goalMin.value);
    }
    if (baselineMin.present) {
      map['baseline_min'] = Variable<double>(baselineMin.value);
    }
    if (baselineStart.present) {
      map['baseline_start'] = Variable<String>(baselineStart.value);
    }
    if (shieldOn.present) {
      map['shield_on'] = Variable<bool>(shieldOn.value);
    }
    if (hasSelection.present) {
      map['has_selection'] = Variable<bool>(hasSelection.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScreenGroupRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('limitMin: $limitMin, ')
          ..write('goalMin: $goalMin, ')
          ..write('baselineMin: $baselineMin, ')
          ..write('baselineStart: $baselineStart, ')
          ..write('shieldOn: $shieldOn, ')
          ..write('hasSelection: $hasSelection, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScreenSampleRowsTable extends ScreenSampleRows with TableInfo<$ScreenSampleRowsTable, ScreenSample> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScreenSampleRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta('groupId');
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logicalDayMeta = const VerificationMeta('logicalDay');
  @override
  late final GeneratedColumn<String> logicalDay = GeneratedColumn<String>(
    'logical_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta('minutes');
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>('at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<DataSource, String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<DataSource>($ScreenSampleRowsTable.$convertersource);
  static const VerificationMeta _acceptedMeta = const VerificationMeta('accepted');
  @override
  late final GeneratedColumn<bool> accepted = GeneratedColumn<bool>(
    'accepted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("accepted" IN (0, 1))'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, revision, deletedAt, groupId, logicalDay, minutes, at, source, accepted];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'screen_samples';
  @override
  VerificationContext validateIntegrity(Insertable<ScreenSample> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(_groupIdMeta, groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta));
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('logical_day')) {
      context.handle(_logicalDayMeta, logicalDay.isAcceptableOrUnknown(data['logical_day']!, _logicalDayMeta));
    } else if (isInserting) {
      context.missing(_logicalDayMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(_minutesMeta, minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta));
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('accepted')) {
      context.handle(_acceptedMeta, accepted.isAcceptableOrUnknown(data['accepted']!, _acceptedMeta));
    } else if (isInserting) {
      context.missing(_acceptedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScreenSample map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScreenSample(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      groupId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}group_id'])!,
      logicalDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}logical_day'])!,
      minutes: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}minutes'])!,
      at: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}at'])!,
      source: $ScreenSampleRowsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      ),
      accepted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}accepted'])!,
    );
  }

  @override
  $ScreenSampleRowsTable createAlias(String alias) {
    return $ScreenSampleRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DataSource, String, String> $convertersource = const EnumNameConverter<DataSource>(DataSource.values);
}

class ScreenSampleRowsCompanion extends UpdateCompanion<ScreenSample> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> groupId;
  final Value<String> logicalDay;
  final Value<int> minutes;
  final Value<int> at;
  final Value<DataSource> source;
  final Value<bool> accepted;
  final Value<int> rowid;
  const ScreenSampleRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.groupId = const Value.absent(),
    this.logicalDay = const Value.absent(),
    this.minutes = const Value.absent(),
    this.at = const Value.absent(),
    this.source = const Value.absent(),
    this.accepted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScreenSampleRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String groupId,
    required String logicalDay,
    required int minutes,
    required int at,
    required DataSource source,
    required bool accepted,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       groupId = Value(groupId),
       logicalDay = Value(logicalDay),
       minutes = Value(minutes),
       at = Value(at),
       source = Value(source),
       accepted = Value(accepted);
  static Insertable<ScreenSample> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? groupId,
    Expression<String>? logicalDay,
    Expression<int>? minutes,
    Expression<int>? at,
    Expression<String>? source,
    Expression<bool>? accepted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (groupId != null) 'group_id': groupId,
      if (logicalDay != null) 'logical_day': logicalDay,
      if (minutes != null) 'minutes': minutes,
      if (at != null) 'at': at,
      if (source != null) 'source': source,
      if (accepted != null) 'accepted': accepted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScreenSampleRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? groupId,
    Value<String>? logicalDay,
    Value<int>? minutes,
    Value<int>? at,
    Value<DataSource>? source,
    Value<bool>? accepted,
    Value<int>? rowid,
  }) {
    return ScreenSampleRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      groupId: groupId ?? this.groupId,
      logicalDay: logicalDay ?? this.logicalDay,
      minutes: minutes ?? this.minutes,
      at: at ?? this.at,
      source: source ?? this.source,
      accepted: accepted ?? this.accepted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (logicalDay.present) {
      map['logical_day'] = Variable<String>(logicalDay.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (source.present) {
      map['source'] = Variable<String>($ScreenSampleRowsTable.$convertersource.toSql(source.value));
    }
    if (accepted.present) {
      map['accepted'] = Variable<bool>(accepted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScreenSampleRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('groupId: $groupId, ')
          ..write('logicalDay: $logicalDay, ')
          ..write('minutes: $minutes, ')
          ..write('at: $at, ')
          ..write('source: $source, ')
          ..write('accepted: $accepted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScreenPassRowsTable extends ScreenPassRows with TableInfo<$ScreenPassRowsTable, ScreenPass> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScreenPassRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta('groupId');
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logicalDayMeta = const VerificationMeta('logicalDay');
  @override
  late final GeneratedColumn<String> logicalDay = GeneratedColumn<String>(
    'logical_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta('minutes');
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _grantedAtMeta = const VerificationMeta('grantedAt');
  @override
  late final GeneratedColumn<int> grantedAt = GeneratedColumn<int>(
    'granted_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, revision, deletedAt, groupId, logicalDay, minutes, reason, grantedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'screen_passes';
  @override
  VerificationContext validateIntegrity(Insertable<ScreenPass> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(_groupIdMeta, groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta));
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('logical_day')) {
      context.handle(_logicalDayMeta, logicalDay.isAcceptableOrUnknown(data['logical_day']!, _logicalDayMeta));
    } else if (isInserting) {
      context.missing(_logicalDayMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(_minutesMeta, minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta));
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta, reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('granted_at')) {
      context.handle(_grantedAtMeta, grantedAt.isAcceptableOrUnknown(data['granted_at']!, _grantedAtMeta));
    } else if (isInserting) {
      context.missing(_grantedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScreenPass map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScreenPass(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      groupId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}group_id'])!,
      logicalDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}logical_day'])!,
      minutes: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}minutes'])!,
      reason: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}reason'])!,
      grantedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}granted_at'])!,
    );
  }

  @override
  $ScreenPassRowsTable createAlias(String alias) {
    return $ScreenPassRowsTable(attachedDatabase, alias);
  }
}

class ScreenPassRowsCompanion extends UpdateCompanion<ScreenPass> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> groupId;
  final Value<String> logicalDay;
  final Value<int> minutes;
  final Value<String> reason;
  final Value<int> grantedAt;
  final Value<int> rowid;
  const ScreenPassRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.groupId = const Value.absent(),
    this.logicalDay = const Value.absent(),
    this.minutes = const Value.absent(),
    this.reason = const Value.absent(),
    this.grantedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScreenPassRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String groupId,
    required String logicalDay,
    required int minutes,
    required String reason,
    required int grantedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       groupId = Value(groupId),
       logicalDay = Value(logicalDay),
       minutes = Value(minutes),
       reason = Value(reason),
       grantedAt = Value(grantedAt);
  static Insertable<ScreenPass> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? groupId,
    Expression<String>? logicalDay,
    Expression<int>? minutes,
    Expression<String>? reason,
    Expression<int>? grantedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (groupId != null) 'group_id': groupId,
      if (logicalDay != null) 'logical_day': logicalDay,
      if (minutes != null) 'minutes': minutes,
      if (reason != null) 'reason': reason,
      if (grantedAt != null) 'granted_at': grantedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScreenPassRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? groupId,
    Value<String>? logicalDay,
    Value<int>? minutes,
    Value<String>? reason,
    Value<int>? grantedAt,
    Value<int>? rowid,
  }) {
    return ScreenPassRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      groupId: groupId ?? this.groupId,
      logicalDay: logicalDay ?? this.logicalDay,
      minutes: minutes ?? this.minutes,
      reason: reason ?? this.reason,
      grantedAt: grantedAt ?? this.grantedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (logicalDay.present) {
      map['logical_day'] = Variable<String>(logicalDay.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (grantedAt.present) {
      map['granted_at'] = Variable<int>(grantedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScreenPassRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('groupId: $groupId, ')
          ..write('logicalDay: $logicalDay, ')
          ..write('minutes: $minutes, ')
          ..write('reason: $reason, ')
          ..write('grantedAt: $grantedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookRowsTable extends BookRows with TableInfo<$BookRowsTable, Book> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BookStatus, String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<BookStatus>($BookRowsTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<BookMode, String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<BookMode>($BookRowsTable.$convertermode);
  static const VerificationMeta _totalPagesMeta = const VerificationMeta('totalPages');
  @override
  late final GeneratedColumn<int> totalPages = GeneratedColumn<int>(
    'total_pages',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta('position');
  @override
  late final GeneratedColumn<double> position = GeneratedColumn<double>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedDayMeta = const VerificationMeta('startedDay');
  @override
  late final GeneratedColumn<String> startedDay = GeneratedColumn<String>(
    'started_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finishedDayMeta = const VerificationMeta('finishedDay');
  @override
  late final GeneratedColumn<String> finishedDay = GeneratedColumn<String>(
    'finished_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    title,
    author,
    status,
    mode,
    totalPages,
    position,
    color,
    startedDay,
    finishedDay,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'books';
  @override
  VerificationContext validateIntegrity(Insertable<Book> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(_authorMeta, author.isAcceptableOrUnknown(data['author']!, _authorMeta));
    } else if (isInserting) {
      context.missing(_authorMeta);
    }
    if (data.containsKey('total_pages')) {
      context.handle(_totalPagesMeta, totalPages.isAcceptableOrUnknown(data['total_pages']!, _totalPagesMeta));
    } else if (isInserting) {
      context.missing(_totalPagesMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta, position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('color')) {
      context.handle(_colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('started_day')) {
      context.handle(_startedDayMeta, startedDay.isAcceptableOrUnknown(data['started_day']!, _startedDayMeta));
    }
    if (data.containsKey('finished_day')) {
      context.handle(_finishedDayMeta, finishedDay.isAcceptableOrUnknown(data['finished_day']!, _finishedDayMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Book map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Book(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      author: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}author'])!,
      status: $BookRowsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      ),
      mode: $BookRowsTable.$convertermode.fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}mode'])!),
      totalPages: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}total_pages'])!,
      position: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}position'])!,
      color: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}color'])!,
      startedDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}started_day']),
      finishedDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}finished_day']),
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $BookRowsTable createAlias(String alias) {
    return $BookRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BookStatus, String, String> $converterstatus = const EnumNameConverter<BookStatus>(BookStatus.values);
  static JsonTypeConverter2<BookMode, String, String> $convertermode = const EnumNameConverter<BookMode>(BookMode.values);
}

class BookRowsCompanion extends UpdateCompanion<Book> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> title;
  final Value<String> author;
  final Value<BookStatus> status;
  final Value<BookMode> mode;
  final Value<int> totalPages;
  final Value<double> position;
  final Value<int> color;
  final Value<String?> startedDay;
  final Value<String?> finishedDay;
  final Value<double> sortOrder;
  final Value<int> rowid;
  const BookRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.status = const Value.absent(),
    this.mode = const Value.absent(),
    this.totalPages = const Value.absent(),
    this.position = const Value.absent(),
    this.color = const Value.absent(),
    this.startedDay = const Value.absent(),
    this.finishedDay = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String title,
    required String author,
    required BookStatus status,
    required BookMode mode,
    required int totalPages,
    required double position,
    required int color,
    this.startedDay = const Value.absent(),
    this.finishedDay = const Value.absent(),
    required double sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       title = Value(title),
       author = Value(author),
       status = Value(status),
       mode = Value(mode),
       totalPages = Value(totalPages),
       position = Value(position),
       color = Value(color),
       sortOrder = Value(sortOrder);
  static Insertable<Book> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? status,
    Expression<String>? mode,
    Expression<int>? totalPages,
    Expression<double>? position,
    Expression<int>? color,
    Expression<String>? startedDay,
    Expression<String>? finishedDay,
    Expression<double>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (status != null) 'status': status,
      if (mode != null) 'mode': mode,
      if (totalPages != null) 'total_pages': totalPages,
      if (position != null) 'position': position,
      if (color != null) 'color': color,
      if (startedDay != null) 'started_day': startedDay,
      if (finishedDay != null) 'finished_day': finishedDay,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? title,
    Value<String>? author,
    Value<BookStatus>? status,
    Value<BookMode>? mode,
    Value<int>? totalPages,
    Value<double>? position,
    Value<int>? color,
    Value<String?>? startedDay,
    Value<String?>? finishedDay,
    Value<double>? sortOrder,
    Value<int>? rowid,
  }) {
    return BookRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      title: title ?? this.title,
      author: author ?? this.author,
      status: status ?? this.status,
      mode: mode ?? this.mode,
      totalPages: totalPages ?? this.totalPages,
      position: position ?? this.position,
      color: color ?? this.color,
      startedDay: startedDay ?? this.startedDay,
      finishedDay: finishedDay ?? this.finishedDay,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (status.present) {
      map['status'] = Variable<String>($BookRowsTable.$converterstatus.toSql(status.value));
    }
    if (mode.present) {
      map['mode'] = Variable<String>($BookRowsTable.$convertermode.toSql(mode.value));
    }
    if (totalPages.present) {
      map['total_pages'] = Variable<int>(totalPages.value);
    }
    if (position.present) {
      map['position'] = Variable<double>(position.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (startedDay.present) {
      map['started_day'] = Variable<String>(startedDay.value);
    }
    if (finishedDay.present) {
      map['finished_day'] = Variable<String>(finishedDay.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('status: $status, ')
          ..write('mode: $mode, ')
          ..write('totalPages: $totalPages, ')
          ..write('position: $position, ')
          ..write('color: $color, ')
          ..write('startedDay: $startedDay, ')
          ..write('finishedDay: $finishedDay, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookNoteRowsTable extends BookNoteRows with TableInfo<$BookNoteRowsTable, BookNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookNoteRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BookNoteKind, String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<BookNoteKind>($BookNoteRowsTable.$converterkind);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta('position');
  @override
  late final GeneratedColumn<double> position = GeneratedColumn<double>(
    'position',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, revision, deletedAt, bookId, kind, body, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_notes';
  @override
  VerificationContext validateIntegrity(Insertable<BookNote> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta, bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta, position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookNote(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      bookId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}book_id'])!,
      kind: $BookNoteRowsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ),
      body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      position: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}position']),
    );
  }

  @override
  $BookNoteRowsTable createAlias(String alias) {
    return $BookNoteRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BookNoteKind, String, String> $converterkind = const EnumNameConverter<BookNoteKind>(BookNoteKind.values);
}

class BookNoteRowsCompanion extends UpdateCompanion<BookNote> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> bookId;
  final Value<BookNoteKind> kind;
  final Value<String> body;
  final Value<double?> position;
  final Value<int> rowid;
  const BookNoteRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.bookId = const Value.absent(),
    this.kind = const Value.absent(),
    this.body = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookNoteRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String bookId,
    required BookNoteKind kind,
    required String body,
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       bookId = Value(bookId),
       kind = Value(kind),
       body = Value(body);
  static Insertable<BookNote> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? bookId,
    Expression<String>? kind,
    Expression<String>? body,
    Expression<double>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (bookId != null) 'book_id': bookId,
      if (kind != null) 'kind': kind,
      if (body != null) 'body': body,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookNoteRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? bookId,
    Value<BookNoteKind>? kind,
    Value<String>? body,
    Value<double?>? position,
    Value<int>? rowid,
  }) {
    return BookNoteRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      bookId: bookId ?? this.bookId,
      kind: kind ?? this.kind,
      body: body ?? this.body,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>($BookNoteRowsTable.$converterkind.toSql(kind.value));
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (position.present) {
      map['position'] = Variable<double>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookNoteRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('bookId: $bookId, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingSessionRowsTable extends ReadingSessionRows with TableInfo<$ReadingSessionRowsTable, ReadingSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingSessionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logicalDayMeta = const VerificationMeta('logicalDay');
  @override
  late final GeneratedColumn<String> logicalDay = GeneratedColumn<String>(
    'logical_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta('endedAt');
  @override
  late final GeneratedColumn<int> endedAt = GeneratedColumn<int>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta('minutes');
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromPositionMeta = const VerificationMeta('fromPosition');
  @override
  late final GeneratedColumn<double> fromPosition = GeneratedColumn<double>(
    'from_position',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toPositionMeta = const VerificationMeta('toPosition');
  @override
  late final GeneratedColumn<double> toPosition = GeneratedColumn<double>(
    'to_position',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    bookId,
    logicalDay,
    startedAt,
    endedAt,
    minutes,
    fromPosition,
    toPosition,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<ReadingSession> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta, bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('logical_day')) {
      context.handle(_logicalDayMeta, logicalDay.isAcceptableOrUnknown(data['logical_day']!, _logicalDayMeta));
    } else if (isInserting) {
      context.missing(_logicalDayMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta, startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(_endedAtMeta, endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta));
    }
    if (data.containsKey('minutes')) {
      context.handle(_minutesMeta, minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta));
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    if (data.containsKey('from_position')) {
      context.handle(_fromPositionMeta, fromPosition.isAcceptableOrUnknown(data['from_position']!, _fromPositionMeta));
    } else if (isInserting) {
      context.missing(_fromPositionMeta);
    }
    if (data.containsKey('to_position')) {
      context.handle(_toPositionMeta, toPosition.isAcceptableOrUnknown(data['to_position']!, _toPositionMeta));
    } else if (isInserting) {
      context.missing(_toPositionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingSession(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      bookId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}book_id'])!,
      logicalDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}logical_day'])!,
      startedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}started_at'])!,
      endedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}ended_at']),
      minutes: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}minutes'])!,
      fromPosition: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}from_position'])!,
      toPosition: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}to_position'])!,
    );
  }

  @override
  $ReadingSessionRowsTable createAlias(String alias) {
    return $ReadingSessionRowsTable(attachedDatabase, alias);
  }
}

class ReadingSessionRowsCompanion extends UpdateCompanion<ReadingSession> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> bookId;
  final Value<String> logicalDay;
  final Value<int> startedAt;
  final Value<int?> endedAt;
  final Value<int> minutes;
  final Value<double> fromPosition;
  final Value<double> toPosition;
  final Value<int> rowid;
  const ReadingSessionRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.bookId = const Value.absent(),
    this.logicalDay = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.minutes = const Value.absent(),
    this.fromPosition = const Value.absent(),
    this.toPosition = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingSessionRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String bookId,
    required String logicalDay,
    required int startedAt,
    this.endedAt = const Value.absent(),
    required int minutes,
    required double fromPosition,
    required double toPosition,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       bookId = Value(bookId),
       logicalDay = Value(logicalDay),
       startedAt = Value(startedAt),
       minutes = Value(minutes),
       fromPosition = Value(fromPosition),
       toPosition = Value(toPosition);
  static Insertable<ReadingSession> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? bookId,
    Expression<String>? logicalDay,
    Expression<int>? startedAt,
    Expression<int>? endedAt,
    Expression<int>? minutes,
    Expression<double>? fromPosition,
    Expression<double>? toPosition,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (bookId != null) 'book_id': bookId,
      if (logicalDay != null) 'logical_day': logicalDay,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (minutes != null) 'minutes': minutes,
      if (fromPosition != null) 'from_position': fromPosition,
      if (toPosition != null) 'to_position': toPosition,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingSessionRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? bookId,
    Value<String>? logicalDay,
    Value<int>? startedAt,
    Value<int?>? endedAt,
    Value<int>? minutes,
    Value<double>? fromPosition,
    Value<double>? toPosition,
    Value<int>? rowid,
  }) {
    return ReadingSessionRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      bookId: bookId ?? this.bookId,
      logicalDay: logicalDay ?? this.logicalDay,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      minutes: minutes ?? this.minutes,
      fromPosition: fromPosition ?? this.fromPosition,
      toPosition: toPosition ?? this.toPosition,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (logicalDay.present) {
      map['logical_day'] = Variable<String>(logicalDay.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(endedAt.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (fromPosition.present) {
      map['from_position'] = Variable<double>(fromPosition.value);
    }
    if (toPosition.present) {
      map['to_position'] = Variable<double>(toPosition.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingSessionRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('bookId: $bookId, ')
          ..write('logicalDay: $logicalDay, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('minutes: $minutes, ')
          ..write('fromPosition: $fromPosition, ')
          ..write('toPosition: $toPosition, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutRowsTable extends WorkoutRows with TableInfo<$WorkoutRowsTable, Workout> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _logicalDayMeta = const VerificationMeta('logicalDay');
  @override
  late final GeneratedColumn<String> logicalDay = GeneratedColumn<String>(
    'logical_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta('endedAt');
  @override
  late final GeneratedColumn<int> endedAt = GeneratedColumn<int>(
    'ended_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta('minutes');
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effortMeta = const VerificationMeta('effort');
  @override
  late final GeneratedColumn<int> effort = GeneratedColumn<int>(
    'effort',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DataSource, String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<DataSource>($WorkoutRowsTable.$convertersource);
  static const VerificationMeta _externalIdMeta = const VerificationMeta('externalId');
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
    'external_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    logicalDay,
    kind,
    startedAt,
    endedAt,
    minutes,
    effort,
    notes,
    source,
    externalId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workouts';
  @override
  VerificationContext validateIntegrity(Insertable<Workout> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('logical_day')) {
      context.handle(_logicalDayMeta, logicalDay.isAcceptableOrUnknown(data['logical_day']!, _logicalDayMeta));
    } else if (isInserting) {
      context.missing(_logicalDayMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta, startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(_endedAtMeta, endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta));
    } else if (isInserting) {
      context.missing(_endedAtMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(_minutesMeta, minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta));
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    if (data.containsKey('effort')) {
      context.handle(_effortMeta, effort.isAcceptableOrUnknown(data['effort']!, _effortMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(_notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    } else if (isInserting) {
      context.missing(_notesMeta);
    }
    if (data.containsKey('external_id')) {
      context.handle(_externalIdMeta, externalId.isAcceptableOrUnknown(data['external_id']!, _externalIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Workout map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Workout(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      logicalDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}logical_day'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      startedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}started_at'])!,
      endedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}ended_at'])!,
      minutes: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}minutes'])!,
      effort: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}effort']),
      notes: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      source: $WorkoutRowsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      ),
      externalId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}external_id']),
    );
  }

  @override
  $WorkoutRowsTable createAlias(String alias) {
    return $WorkoutRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DataSource, String, String> $convertersource = const EnumNameConverter<DataSource>(DataSource.values);
}

class WorkoutRowsCompanion extends UpdateCompanion<Workout> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> logicalDay;
  final Value<String> kind;
  final Value<int> startedAt;
  final Value<int> endedAt;
  final Value<int> minutes;
  final Value<int?> effort;
  final Value<String> notes;
  final Value<DataSource> source;
  final Value<String?> externalId;
  final Value<int> rowid;
  const WorkoutRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.logicalDay = const Value.absent(),
    this.kind = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.minutes = const Value.absent(),
    this.effort = const Value.absent(),
    this.notes = const Value.absent(),
    this.source = const Value.absent(),
    this.externalId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String logicalDay,
    required String kind,
    required int startedAt,
    required int endedAt,
    required int minutes,
    this.effort = const Value.absent(),
    required String notes,
    required DataSource source,
    this.externalId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       logicalDay = Value(logicalDay),
       kind = Value(kind),
       startedAt = Value(startedAt),
       endedAt = Value(endedAt),
       minutes = Value(minutes),
       notes = Value(notes),
       source = Value(source);
  static Insertable<Workout> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? logicalDay,
    Expression<String>? kind,
    Expression<int>? startedAt,
    Expression<int>? endedAt,
    Expression<int>? minutes,
    Expression<int>? effort,
    Expression<String>? notes,
    Expression<String>? source,
    Expression<String>? externalId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (logicalDay != null) 'logical_day': logicalDay,
      if (kind != null) 'kind': kind,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (minutes != null) 'minutes': minutes,
      if (effort != null) 'effort': effort,
      if (notes != null) 'notes': notes,
      if (source != null) 'source': source,
      if (externalId != null) 'external_id': externalId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? logicalDay,
    Value<String>? kind,
    Value<int>? startedAt,
    Value<int>? endedAt,
    Value<int>? minutes,
    Value<int?>? effort,
    Value<String>? notes,
    Value<DataSource>? source,
    Value<String?>? externalId,
    Value<int>? rowid,
  }) {
    return WorkoutRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      logicalDay: logicalDay ?? this.logicalDay,
      kind: kind ?? this.kind,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      minutes: minutes ?? this.minutes,
      effort: effort ?? this.effort,
      notes: notes ?? this.notes,
      source: source ?? this.source,
      externalId: externalId ?? this.externalId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (logicalDay.present) {
      map['logical_day'] = Variable<String>(logicalDay.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(endedAt.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (effort.present) {
      map['effort'] = Variable<int>(effort.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (source.present) {
      map['source'] = Variable<String>($WorkoutRowsTable.$convertersource.toSql(source.value));
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('logicalDay: $logicalDay, ')
          ..write('kind: $kind, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('minutes: $minutes, ')
          ..write('effort: $effort, ')
          ..write('notes: $notes, ')
          ..write('source: $source, ')
          ..write('externalId: $externalId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkSessionRowsTable extends WorkSessionRows with TableInfo<$WorkSessionRowsTable, WorkSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkSessionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _logicalDayMeta = const VerificationMeta('logicalDay');
  @override
  late final GeneratedColumn<String> logicalDay = GeneratedColumn<String>(
    'logical_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<WorkKind, String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<WorkKind>($WorkSessionRowsTable.$converterkind);
  static const VerificationMeta _startedAtMeta = const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta('endedAt');
  @override
  late final GeneratedColumn<int> endedAt = GeneratedColumn<int>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    logicalDay,
    projectId,
    kind,
    startedAt,
    endedAt,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'work_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<WorkSession> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('logical_day')) {
      context.handle(_logicalDayMeta, logicalDay.isAcceptableOrUnknown(data['logical_day']!, _logicalDayMeta));
    } else if (isInserting) {
      context.missing(_logicalDayMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta, projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta, startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(_endedAtMeta, endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(_notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    } else if (isInserting) {
      context.missing(_notesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkSession(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      logicalDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}logical_day'])!,
      projectId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project_id']),
      kind: $WorkSessionRowsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ),
      startedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}started_at'])!,
      endedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}ended_at']),
      notes: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
    );
  }

  @override
  $WorkSessionRowsTable createAlias(String alias) {
    return $WorkSessionRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<WorkKind, String, String> $converterkind = const EnumNameConverter<WorkKind>(WorkKind.values);
}

class WorkSessionRowsCompanion extends UpdateCompanion<WorkSession> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> logicalDay;
  final Value<String?> projectId;
  final Value<WorkKind> kind;
  final Value<int> startedAt;
  final Value<int?> endedAt;
  final Value<String> notes;
  final Value<int> rowid;
  const WorkSessionRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.logicalDay = const Value.absent(),
    this.projectId = const Value.absent(),
    this.kind = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkSessionRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String logicalDay,
    this.projectId = const Value.absent(),
    required WorkKind kind,
    required int startedAt,
    this.endedAt = const Value.absent(),
    required String notes,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       logicalDay = Value(logicalDay),
       kind = Value(kind),
       startedAt = Value(startedAt),
       notes = Value(notes);
  static Insertable<WorkSession> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? logicalDay,
    Expression<String>? projectId,
    Expression<String>? kind,
    Expression<int>? startedAt,
    Expression<int>? endedAt,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (logicalDay != null) 'logical_day': logicalDay,
      if (projectId != null) 'project_id': projectId,
      if (kind != null) 'kind': kind,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkSessionRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? logicalDay,
    Value<String?>? projectId,
    Value<WorkKind>? kind,
    Value<int>? startedAt,
    Value<int?>? endedAt,
    Value<String>? notes,
    Value<int>? rowid,
  }) {
    return WorkSessionRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      logicalDay: logicalDay ?? this.logicalDay,
      projectId: projectId ?? this.projectId,
      kind: kind ?? this.kind,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (logicalDay.present) {
      map['logical_day'] = Variable<String>(logicalDay.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>($WorkSessionRowsTable.$converterkind.toSql(kind.value));
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(endedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkSessionRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('logicalDay: $logicalDay, ')
          ..write('projectId: $projectId, ')
          ..write('kind: $kind, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CheckInRowsTable extends CheckInRows with TableInfo<$CheckInRowsTable, CheckIn> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CheckInRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _logicalDayMeta = const VerificationMeta('logicalDay');
  @override
  late final GeneratedColumn<String> logicalDay = GeneratedColumn<String>(
    'logical_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CheckInKind, String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<CheckInKind>($CheckInRowsTable.$converterkind);
  static const VerificationMeta _energyMeta = const VerificationMeta('energy');
  @override
  late final GeneratedColumn<int> energy = GeneratedColumn<int>(
    'energy',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextTaskIdMeta = const VerificationMeta('nextTaskId');
  @override
  late final GeneratedColumn<String> nextTaskId = GeneratedColumn<String>(
    'next_task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, revision, deletedAt, logicalDay, kind, energy, note, nextTaskId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'check_ins';
  @override
  VerificationContext validateIntegrity(Insertable<CheckIn> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('logical_day')) {
      context.handle(_logicalDayMeta, logicalDay.isAcceptableOrUnknown(data['logical_day']!, _logicalDayMeta));
    } else if (isInserting) {
      context.missing(_logicalDayMeta);
    }
    if (data.containsKey('energy')) {
      context.handle(_energyMeta, energy.isAcceptableOrUnknown(data['energy']!, _energyMeta));
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('next_task_id')) {
      context.handle(_nextTaskIdMeta, nextTaskId.isAcceptableOrUnknown(data['next_task_id']!, _nextTaskIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {logicalDay, kind},
  ];
  @override
  CheckIn map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CheckIn(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      logicalDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}logical_day'])!,
      kind: $CheckInRowsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ),
      energy: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}energy']),
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      nextTaskId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}next_task_id']),
    );
  }

  @override
  $CheckInRowsTable createAlias(String alias) {
    return $CheckInRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CheckInKind, String, String> $converterkind = const EnumNameConverter<CheckInKind>(CheckInKind.values);
}

class CheckInRowsCompanion extends UpdateCompanion<CheckIn> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> logicalDay;
  final Value<CheckInKind> kind;
  final Value<int?> energy;
  final Value<String> note;
  final Value<String?> nextTaskId;
  final Value<int> rowid;
  const CheckInRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.logicalDay = const Value.absent(),
    this.kind = const Value.absent(),
    this.energy = const Value.absent(),
    this.note = const Value.absent(),
    this.nextTaskId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CheckInRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String logicalDay,
    required CheckInKind kind,
    this.energy = const Value.absent(),
    required String note,
    this.nextTaskId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       logicalDay = Value(logicalDay),
       kind = Value(kind),
       note = Value(note);
  static Insertable<CheckIn> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? logicalDay,
    Expression<String>? kind,
    Expression<int>? energy,
    Expression<String>? note,
    Expression<String>? nextTaskId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (logicalDay != null) 'logical_day': logicalDay,
      if (kind != null) 'kind': kind,
      if (energy != null) 'energy': energy,
      if (note != null) 'note': note,
      if (nextTaskId != null) 'next_task_id': nextTaskId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CheckInRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? logicalDay,
    Value<CheckInKind>? kind,
    Value<int?>? energy,
    Value<String>? note,
    Value<String?>? nextTaskId,
    Value<int>? rowid,
  }) {
    return CheckInRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      logicalDay: logicalDay ?? this.logicalDay,
      kind: kind ?? this.kind,
      energy: energy ?? this.energy,
      note: note ?? this.note,
      nextTaskId: nextTaskId ?? this.nextTaskId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (logicalDay.present) {
      map['logical_day'] = Variable<String>(logicalDay.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>($CheckInRowsTable.$converterkind.toSql(kind.value));
    }
    if (energy.present) {
      map['energy'] = Variable<int>(energy.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (nextTaskId.present) {
      map['next_task_id'] = Variable<String>(nextTaskId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CheckInRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('logicalDay: $logicalDay, ')
          ..write('kind: $kind, ')
          ..write('energy: $energy, ')
          ..write('note: $note, ')
          ..write('nextTaskId: $nextTaskId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewRowsTable extends ReviewRows with TableInfo<$ReviewRowsTable, Review> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weekStartMeta = const VerificationMeta('weekStart');
  @override
  late final GeneratedColumn<String> weekStart = GeneratedColumn<String>(
    'week_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _winsMeta = const VerificationMeta('wins');
  @override
  late final GeneratedColumn<String> wins = GeneratedColumn<String>(
    'wins',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _missesMeta = const VerificationMeta('misses');
  @override
  late final GeneratedColumn<String> misses = GeneratedColumn<String>(
    'misses',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changeMeta = const VerificationMeta('change');
  @override
  late final GeneratedColumn<String> change = GeneratedColumn<String>(
    'change',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextFocusMeta = const VerificationMeta('nextFocus');
  @override
  late final GeneratedColumn<String> nextFocus = GeneratedColumn<String>(
    'next_focus',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    weekStart,
    wins,
    misses,
    change,
    nextFocus,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reviews';
  @override
  VerificationContext validateIntegrity(Insertable<Review> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('week_start')) {
      context.handle(_weekStartMeta, weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta));
    } else if (isInserting) {
      context.missing(_weekStartMeta);
    }
    if (data.containsKey('wins')) {
      context.handle(_winsMeta, wins.isAcceptableOrUnknown(data['wins']!, _winsMeta));
    } else if (isInserting) {
      context.missing(_winsMeta);
    }
    if (data.containsKey('misses')) {
      context.handle(_missesMeta, misses.isAcceptableOrUnknown(data['misses']!, _missesMeta));
    } else if (isInserting) {
      context.missing(_missesMeta);
    }
    if (data.containsKey('change')) {
      context.handle(_changeMeta, change.isAcceptableOrUnknown(data['change']!, _changeMeta));
    } else if (isInserting) {
      context.missing(_changeMeta);
    }
    if (data.containsKey('next_focus')) {
      context.handle(_nextFocusMeta, nextFocus.isAcceptableOrUnknown(data['next_focus']!, _nextFocusMeta));
    } else if (isInserting) {
      context.missing(_nextFocusMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(_completedAtMeta, completedAt.isAcceptableOrUnknown(data['completed_at']!, _completedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {weekStart},
  ];
  @override
  Review map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Review(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      weekStart: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}week_start'])!,
      wins: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}wins'])!,
      misses: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}misses'])!,
      change: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}change'])!,
      nextFocus: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}next_focus'])!,
      completedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}completed_at']),
    );
  }

  @override
  $ReviewRowsTable createAlias(String alias) {
    return $ReviewRowsTable(attachedDatabase, alias);
  }
}

class ReviewRowsCompanion extends UpdateCompanion<Review> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> weekStart;
  final Value<String> wins;
  final Value<String> misses;
  final Value<String> change;
  final Value<String> nextFocus;
  final Value<int?> completedAt;
  final Value<int> rowid;
  const ReviewRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.wins = const Value.absent(),
    this.misses = const Value.absent(),
    this.change = const Value.absent(),
    this.nextFocus = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String weekStart,
    required String wins,
    required String misses,
    required String change,
    required String nextFocus,
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       weekStart = Value(weekStart),
       wins = Value(wins),
       misses = Value(misses),
       change = Value(change),
       nextFocus = Value(nextFocus);
  static Insertable<Review> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? weekStart,
    Expression<String>? wins,
    Expression<String>? misses,
    Expression<String>? change,
    Expression<String>? nextFocus,
    Expression<int>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (weekStart != null) 'week_start': weekStart,
      if (wins != null) 'wins': wins,
      if (misses != null) 'misses': misses,
      if (change != null) 'change': change,
      if (nextFocus != null) 'next_focus': nextFocus,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? weekStart,
    Value<String>? wins,
    Value<String>? misses,
    Value<String>? change,
    Value<String>? nextFocus,
    Value<int?>? completedAt,
    Value<int>? rowid,
  }) {
    return ReviewRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      weekStart: weekStart ?? this.weekStart,
      wins: wins ?? this.wins,
      misses: misses ?? this.misses,
      change: change ?? this.change,
      nextFocus: nextFocus ?? this.nextFocus,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (weekStart.present) {
      map['week_start'] = Variable<String>(weekStart.value);
    }
    if (wins.present) {
      map['wins'] = Variable<String>(wins.value);
    }
    if (misses.present) {
      map['misses'] = Variable<String>(misses.value);
    }
    if (change.present) {
      map['change'] = Variable<String>(change.value);
    }
    if (nextFocus.present) {
      map['next_focus'] = Variable<String>(nextFocus.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('weekStart: $weekStart, ')
          ..write('wins: $wins, ')
          ..write('misses: $misses, ')
          ..write('change: $change, ')
          ..write('nextFocus: $nextFocus, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuestRowsTable extends QuestRows with TableInfo<$QuestRowsTable, Quest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<QuestKind, String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<QuestKind>($QuestRowsTable.$converterkind);
  static const VerificationMeta _templateMeta = const VerificationMeta('template');
  @override
  late final GeneratedColumn<String> template = GeneratedColumn<String>(
    'template',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodDayMeta = const VerificationMeta('periodDay');
  @override
  late final GeneratedColumn<String> periodDay = GeneratedColumn<String>(
    'period_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDayMeta = const VerificationMeta('endDay');
  @override
  late final GeneratedColumn<String> endDay = GeneratedColumn<String>(
    'end_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>?, String> args = GeneratedColumn<String>(
    'args',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Map<String, Object?>?>($QuestRowsTable.$converterargsn);
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<double> target = GeneratedColumn<double>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta('progress');
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<QuestStatus, String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<QuestStatus>($QuestRowsTable.$converterstatus);
  static const VerificationMeta _xpMeta = const VerificationMeta('xp');
  @override
  late final GeneratedColumn<int> xp = GeneratedColumn<int>('xp', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _coinsMeta = const VerificationMeta('coins');
  @override
  late final GeneratedColumn<int> coins = GeneratedColumn<int>(
    'coins',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refIdMeta = const VerificationMeta('refId');
  @override
  late final GeneratedColumn<String> refId = GeneratedColumn<String>(
    'ref_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    kind,
    template,
    periodDay,
    endDay,
    title,
    args,
    target,
    progress,
    status,
    xp,
    coins,
    refId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quests';
  @override
  VerificationContext validateIntegrity(Insertable<Quest> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('template')) {
      context.handle(_templateMeta, template.isAcceptableOrUnknown(data['template']!, _templateMeta));
    } else if (isInserting) {
      context.missing(_templateMeta);
    }
    if (data.containsKey('period_day')) {
      context.handle(_periodDayMeta, periodDay.isAcceptableOrUnknown(data['period_day']!, _periodDayMeta));
    } else if (isInserting) {
      context.missing(_periodDayMeta);
    }
    if (data.containsKey('end_day')) {
      context.handle(_endDayMeta, endDay.isAcceptableOrUnknown(data['end_day']!, _endDayMeta));
    } else if (isInserting) {
      context.missing(_endDayMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('target')) {
      context.handle(_targetMeta, target.isAcceptableOrUnknown(data['target']!, _targetMeta));
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(_progressMeta, progress.isAcceptableOrUnknown(data['progress']!, _progressMeta));
    } else if (isInserting) {
      context.missing(_progressMeta);
    }
    if (data.containsKey('xp')) {
      context.handle(_xpMeta, xp.isAcceptableOrUnknown(data['xp']!, _xpMeta));
    } else if (isInserting) {
      context.missing(_xpMeta);
    }
    if (data.containsKey('coins')) {
      context.handle(_coinsMeta, coins.isAcceptableOrUnknown(data['coins']!, _coinsMeta));
    } else if (isInserting) {
      context.missing(_coinsMeta);
    }
    if (data.containsKey('ref_id')) {
      context.handle(_refIdMeta, refId.isAcceptableOrUnknown(data['ref_id']!, _refIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Quest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Quest(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      kind: $QuestRowsTable.$converterkind.fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!),
      template: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}template'])!,
      periodDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}period_day'])!,
      endDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}end_day'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      args: $QuestRowsTable.$converterargsn.fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}args'])),
      target: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}target'])!,
      progress: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}progress'])!,
      status: $QuestRowsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      ),
      xp: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}xp'])!,
      coins: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}coins'])!,
      refId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}ref_id']),
    );
  }

  @override
  $QuestRowsTable createAlias(String alias) {
    return $QuestRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<QuestKind, String, String> $converterkind = const EnumNameConverter<QuestKind>(QuestKind.values);
  static TypeConverter<Map<String, Object?>, String> $converterargs = const JsonMapConverter();
  static TypeConverter<Map<String, Object?>?, String?> $converterargsn = NullAwareTypeConverter.wrap($converterargs);
  static JsonTypeConverter2<QuestStatus, String, String> $converterstatus = const EnumNameConverter<QuestStatus>(QuestStatus.values);
}

class QuestRowsCompanion extends UpdateCompanion<Quest> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<QuestKind> kind;
  final Value<String> template;
  final Value<String> periodDay;
  final Value<String> endDay;
  final Value<String> title;
  final Value<Map<String, Object?>?> args;
  final Value<double> target;
  final Value<double> progress;
  final Value<QuestStatus> status;
  final Value<int> xp;
  final Value<int> coins;
  final Value<String?> refId;
  final Value<int> rowid;
  const QuestRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.template = const Value.absent(),
    this.periodDay = const Value.absent(),
    this.endDay = const Value.absent(),
    this.title = const Value.absent(),
    this.args = const Value.absent(),
    this.target = const Value.absent(),
    this.progress = const Value.absent(),
    this.status = const Value.absent(),
    this.xp = const Value.absent(),
    this.coins = const Value.absent(),
    this.refId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required QuestKind kind,
    required String template,
    required String periodDay,
    required String endDay,
    required String title,
    this.args = const Value.absent(),
    required double target,
    required double progress,
    required QuestStatus status,
    required int xp,
    required int coins,
    this.refId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       kind = Value(kind),
       template = Value(template),
       periodDay = Value(periodDay),
       endDay = Value(endDay),
       title = Value(title),
       target = Value(target),
       progress = Value(progress),
       status = Value(status),
       xp = Value(xp),
       coins = Value(coins);
  static Insertable<Quest> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? kind,
    Expression<String>? template,
    Expression<String>? periodDay,
    Expression<String>? endDay,
    Expression<String>? title,
    Expression<String>? args,
    Expression<double>? target,
    Expression<double>? progress,
    Expression<String>? status,
    Expression<int>? xp,
    Expression<int>? coins,
    Expression<String>? refId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (kind != null) 'kind': kind,
      if (template != null) 'template': template,
      if (periodDay != null) 'period_day': periodDay,
      if (endDay != null) 'end_day': endDay,
      if (title != null) 'title': title,
      if (args != null) 'args': args,
      if (target != null) 'target': target,
      if (progress != null) 'progress': progress,
      if (status != null) 'status': status,
      if (xp != null) 'xp': xp,
      if (coins != null) 'coins': coins,
      if (refId != null) 'ref_id': refId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<QuestKind>? kind,
    Value<String>? template,
    Value<String>? periodDay,
    Value<String>? endDay,
    Value<String>? title,
    Value<Map<String, Object?>?>? args,
    Value<double>? target,
    Value<double>? progress,
    Value<QuestStatus>? status,
    Value<int>? xp,
    Value<int>? coins,
    Value<String?>? refId,
    Value<int>? rowid,
  }) {
    return QuestRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      kind: kind ?? this.kind,
      template: template ?? this.template,
      periodDay: periodDay ?? this.periodDay,
      endDay: endDay ?? this.endDay,
      title: title ?? this.title,
      args: args ?? this.args,
      target: target ?? this.target,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      xp: xp ?? this.xp,
      coins: coins ?? this.coins,
      refId: refId ?? this.refId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>($QuestRowsTable.$converterkind.toSql(kind.value));
    }
    if (template.present) {
      map['template'] = Variable<String>(template.value);
    }
    if (periodDay.present) {
      map['period_day'] = Variable<String>(periodDay.value);
    }
    if (endDay.present) {
      map['end_day'] = Variable<String>(endDay.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (args.present) {
      map['args'] = Variable<String>($QuestRowsTable.$converterargsn.toSql(args.value));
    }
    if (target.present) {
      map['target'] = Variable<double>(target.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (status.present) {
      map['status'] = Variable<String>($QuestRowsTable.$converterstatus.toSql(status.value));
    }
    if (xp.present) {
      map['xp'] = Variable<int>(xp.value);
    }
    if (coins.present) {
      map['coins'] = Variable<int>(coins.value);
    }
    if (refId.present) {
      map['ref_id'] = Variable<String>(refId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('kind: $kind, ')
          ..write('template: $template, ')
          ..write('periodDay: $periodDay, ')
          ..write('endDay: $endDay, ')
          ..write('title: $title, ')
          ..write('args: $args, ')
          ..write('target: $target, ')
          ..write('progress: $progress, ')
          ..write('status: $status, ')
          ..write('xp: $xp, ')
          ..write('coins: $coins, ')
          ..write('refId: $refId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StationModuleRowsTable extends StationModuleRows with TableInfo<$StationModuleRowsTable, StationModule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StationModuleRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ModuleKey, String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ModuleKey>($StationModuleRowsTable.$converterkey);
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<double> points = GeneratedColumn<double>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastActiveDayMeta = const VerificationMeta('lastActiveDay');
  @override
  late final GeneratedColumn<String> lastActiveDay = GeneratedColumn<String>(
    'last_active_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> decorations = GeneratedColumn<String>(
    'decorations',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($StationModuleRowsTable.$converterdecorations);
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, revision, deletedAt, key, points, lastActiveDay, slot, decorations];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'station_modules';
  @override
  VerificationContext validateIntegrity(Insertable<StationModule> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('points')) {
      context.handle(_pointsMeta, points.isAcceptableOrUnknown(data['points']!, _pointsMeta));
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('last_active_day')) {
      context.handle(_lastActiveDayMeta, lastActiveDay.isAcceptableOrUnknown(data['last_active_day']!, _lastActiveDayMeta));
    }
    if (data.containsKey('slot')) {
      context.handle(_slotMeta, slot.isAcceptableOrUnknown(data['slot']!, _slotMeta));
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {key},
  ];
  @override
  StationModule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StationModule(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      key: $StationModuleRowsTable.$converterkey.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      ),
      points: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}points'])!,
      lastActiveDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}last_active_day']),
      slot: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}slot'])!,
      decorations: $StationModuleRowsTable.$converterdecorations.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}decorations'])!,
      ),
    );
  }

  @override
  $StationModuleRowsTable createAlias(String alias) {
    return $StationModuleRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ModuleKey, String, String> $converterkey = const EnumNameConverter<ModuleKey>(ModuleKey.values);
  static TypeConverter<List<String>, String> $converterdecorations = const StringListConverter();
}

class StationModuleRowsCompanion extends UpdateCompanion<StationModule> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<ModuleKey> key;
  final Value<double> points;
  final Value<String?> lastActiveDay;
  final Value<int> slot;
  final Value<List<String>> decorations;
  final Value<int> rowid;
  const StationModuleRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.key = const Value.absent(),
    this.points = const Value.absent(),
    this.lastActiveDay = const Value.absent(),
    this.slot = const Value.absent(),
    this.decorations = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StationModuleRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required ModuleKey key,
    required double points,
    this.lastActiveDay = const Value.absent(),
    required int slot,
    required List<String> decorations,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       key = Value(key),
       points = Value(points),
       slot = Value(slot),
       decorations = Value(decorations);
  static Insertable<StationModule> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? key,
    Expression<double>? points,
    Expression<String>? lastActiveDay,
    Expression<int>? slot,
    Expression<String>? decorations,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (key != null) 'key': key,
      if (points != null) 'points': points,
      if (lastActiveDay != null) 'last_active_day': lastActiveDay,
      if (slot != null) 'slot': slot,
      if (decorations != null) 'decorations': decorations,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StationModuleRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<ModuleKey>? key,
    Value<double>? points,
    Value<String?>? lastActiveDay,
    Value<int>? slot,
    Value<List<String>>? decorations,
    Value<int>? rowid,
  }) {
    return StationModuleRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      key: key ?? this.key,
      points: points ?? this.points,
      lastActiveDay: lastActiveDay ?? this.lastActiveDay,
      slot: slot ?? this.slot,
      decorations: decorations ?? this.decorations,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (key.present) {
      map['key'] = Variable<String>($StationModuleRowsTable.$converterkey.toSql(key.value));
    }
    if (points.present) {
      map['points'] = Variable<double>(points.value);
    }
    if (lastActiveDay.present) {
      map['last_active_day'] = Variable<String>(lastActiveDay.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (decorations.present) {
      map['decorations'] = Variable<String>($StationModuleRowsTable.$converterdecorations.toSql(decorations.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StationModuleRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('key: $key, ')
          ..write('points: $points, ')
          ..write('lastActiveDay: $lastActiveDay, ')
          ..write('slot: $slot, ')
          ..write('decorations: $decorations, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShopItemRowsTable extends ShopItemRows with TableInfo<$ShopItemRowsTable, ShopItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShopItemRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ShopKind, String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ShopKind>($ShopItemRowsTable.$converterkind);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownedMeta = const VerificationMeta('owned');
  @override
  late final GeneratedColumn<bool> owned = GeneratedColumn<bool>(
    'owned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("owned" IN (0, 1))'),
  );
  static const VerificationMeta _equippedMeta = const VerificationMeta('equipped');
  @override
  late final GeneratedColumn<bool> equipped = GeneratedColumn<bool>(
    'equipped',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("equipped" IN (0, 1))'),
  );
  static const VerificationMeta _customMeta = const VerificationMeta('custom');
  @override
  late final GeneratedColumn<bool> custom = GeneratedColumn<bool>(
    'custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("custom" IN (0, 1))'),
  );
  static const VerificationMeta _timesBoughtMeta = const VerificationMeta('timesBought');
  @override
  late final GeneratedColumn<int> timesBought = GeneratedColumn<int>(
    'times_bought',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastBoughtDayMeta = const VerificationMeta('lastBoughtDay');
  @override
  late final GeneratedColumn<String> lastBoughtDay = GeneratedColumn<String>(
    'last_bought_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    key,
    kind,
    title,
    price,
    owned,
    equipped,
    custom,
    timesBought,
    lastBoughtDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shop_items';
  @override
  VerificationContext validateIntegrity(Insertable<ShopItem> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('price')) {
      context.handle(_priceMeta, price.isAcceptableOrUnknown(data['price']!, _priceMeta));
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('owned')) {
      context.handle(_ownedMeta, owned.isAcceptableOrUnknown(data['owned']!, _ownedMeta));
    } else if (isInserting) {
      context.missing(_ownedMeta);
    }
    if (data.containsKey('equipped')) {
      context.handle(_equippedMeta, equipped.isAcceptableOrUnknown(data['equipped']!, _equippedMeta));
    } else if (isInserting) {
      context.missing(_equippedMeta);
    }
    if (data.containsKey('custom')) {
      context.handle(_customMeta, custom.isAcceptableOrUnknown(data['custom']!, _customMeta));
    } else if (isInserting) {
      context.missing(_customMeta);
    }
    if (data.containsKey('times_bought')) {
      context.handle(_timesBoughtMeta, timesBought.isAcceptableOrUnknown(data['times_bought']!, _timesBoughtMeta));
    } else if (isInserting) {
      context.missing(_timesBoughtMeta);
    }
    if (data.containsKey('last_bought_day')) {
      context.handle(_lastBoughtDayMeta, lastBoughtDay.isAcceptableOrUnknown(data['last_bought_day']!, _lastBoughtDayMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {key},
  ];
  @override
  ShopItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShopItem(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      kind: $ShopItemRowsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ),
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      price: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}price'])!,
      owned: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}owned'])!,
      equipped: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}equipped'])!,
      custom: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}custom'])!,
      timesBought: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}times_bought'])!,
      lastBoughtDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}last_bought_day']),
    );
  }

  @override
  $ShopItemRowsTable createAlias(String alias) {
    return $ShopItemRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ShopKind, String, String> $converterkind = const EnumNameConverter<ShopKind>(ShopKind.values);
}

class ShopItemRowsCompanion extends UpdateCompanion<ShopItem> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> key;
  final Value<ShopKind> kind;
  final Value<String> title;
  final Value<int> price;
  final Value<bool> owned;
  final Value<bool> equipped;
  final Value<bool> custom;
  final Value<int> timesBought;
  final Value<String?> lastBoughtDay;
  final Value<int> rowid;
  const ShopItemRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.key = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.price = const Value.absent(),
    this.owned = const Value.absent(),
    this.equipped = const Value.absent(),
    this.custom = const Value.absent(),
    this.timesBought = const Value.absent(),
    this.lastBoughtDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShopItemRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String key,
    required ShopKind kind,
    required String title,
    required int price,
    required bool owned,
    required bool equipped,
    required bool custom,
    required int timesBought,
    this.lastBoughtDay = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       key = Value(key),
       kind = Value(kind),
       title = Value(title),
       price = Value(price),
       owned = Value(owned),
       equipped = Value(equipped),
       custom = Value(custom),
       timesBought = Value(timesBought);
  static Insertable<ShopItem> createCustom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? key,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<int>? price,
    Expression<bool>? owned,
    Expression<bool>? equipped,
    Expression<bool>? custom,
    Expression<int>? timesBought,
    Expression<String>? lastBoughtDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (key != null) 'key': key,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (price != null) 'price': price,
      if (owned != null) 'owned': owned,
      if (equipped != null) 'equipped': equipped,
      if (custom != null) 'custom': custom,
      if (timesBought != null) 'times_bought': timesBought,
      if (lastBoughtDay != null) 'last_bought_day': lastBoughtDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShopItemRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? key,
    Value<ShopKind>? kind,
    Value<String>? title,
    Value<int>? price,
    Value<bool>? owned,
    Value<bool>? equipped,
    Value<bool>? custom,
    Value<int>? timesBought,
    Value<String?>? lastBoughtDay,
    Value<int>? rowid,
  }) {
    return ShopItemRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      key: key ?? this.key,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      price: price ?? this.price,
      owned: owned ?? this.owned,
      equipped: equipped ?? this.equipped,
      custom: custom ?? this.custom,
      timesBought: timesBought ?? this.timesBought,
      lastBoughtDay: lastBoughtDay ?? this.lastBoughtDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>($ShopItemRowsTable.$converterkind.toSql(kind.value));
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (owned.present) {
      map['owned'] = Variable<bool>(owned.value);
    }
    if (equipped.present) {
      map['equipped'] = Variable<bool>(equipped.value);
    }
    if (custom.present) {
      map['custom'] = Variable<bool>(custom.value);
    }
    if (timesBought.present) {
      map['times_bought'] = Variable<int>(timesBought.value);
    }
    if (lastBoughtDay.present) {
      map['last_bought_day'] = Variable<String>(lastBoughtDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShopItemRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('key: $key, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('price: $price, ')
          ..write('owned: $owned, ')
          ..write('equipped: $equipped, ')
          ..write('custom: $custom, ')
          ..write('timesBought: $timesBought, ')
          ..write('lastBoughtDay: $lastBoughtDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AchievementRowsTable extends AchievementRows with TableInfo<$AchievementRowsTable, Achievement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedDayMeta = const VerificationMeta('unlockedDay');
  @override
  late final GeneratedColumn<String> unlockedDay = GeneratedColumn<String>(
    'unlocked_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, revision, deletedAt, key, unlockedDay];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievements';
  @override
  VerificationContext validateIntegrity(Insertable<Achievement> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('unlocked_day')) {
      context.handle(_unlockedDayMeta, unlockedDay.isAcceptableOrUnknown(data['unlocked_day']!, _unlockedDayMeta));
    } else if (isInserting) {
      context.missing(_unlockedDayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {key},
  ];
  @override
  Achievement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Achievement(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      unlockedDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}unlocked_day'])!,
    );
  }

  @override
  $AchievementRowsTable createAlias(String alias) {
    return $AchievementRowsTable(attachedDatabase, alias);
  }
}

class AchievementRowsCompanion extends UpdateCompanion<Achievement> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> key;
  final Value<String> unlockedDay;
  final Value<int> rowid;
  const AchievementRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.key = const Value.absent(),
    this.unlockedDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchievementRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String key,
    required String unlockedDay,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       key = Value(key),
       unlockedDay = Value(unlockedDay);
  static Insertable<Achievement> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? key,
    Expression<String>? unlockedDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (key != null) 'key': key,
      if (unlockedDay != null) 'unlocked_day': unlockedDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchievementRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? key,
    Value<String>? unlockedDay,
    Value<int>? rowid,
  }) {
    return AchievementRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      key: key ?? this.key,
      unlockedDay: unlockedDay ?? this.unlockedDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (unlockedDay.present) {
      map['unlocked_day'] = Variable<String>(unlockedDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('key: $key, ')
          ..write('unlockedDay: $unlockedDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DaySummaryRowsTable extends DaySummaryRows with TableInfo<$DaySummaryRowsTable, DaySummary> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DaySummaryRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _logicalDayMeta = const VerificationMeta('logicalDay');
  @override
  late final GeneratedColumn<String> logicalDay = GeneratedColumn<String>(
    'logical_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _closedMeta = const VerificationMeta('closed');
  @override
  late final GeneratedColumn<bool> closed = GeneratedColumn<bool>(
    'closed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("closed" IN (0, 1))'),
  );
  static const VerificationMeta _qualifiedMeta = const VerificationMeta('qualified');
  @override
  late final GeneratedColumn<bool> qualified = GeneratedColumn<bool>(
    'qualified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("qualified" IN (0, 1))'),
  );
  static const VerificationMeta _shieldUsedMeta = const VerificationMeta('shieldUsed');
  @override
  late final GeneratedColumn<bool> shieldUsed = GeneratedColumn<bool>(
    'shield_used',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("shield_used" IN (0, 1))'),
  );
  static const VerificationMeta _lowPowerMeta = const VerificationMeta('lowPower');
  @override
  late final GeneratedColumn<bool> lowPower = GeneratedColumn<bool>(
    'low_power',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("low_power" IN (0, 1))'),
  );
  static const VerificationMeta _commitmentsMeta = const VerificationMeta('commitments');
  @override
  late final GeneratedColumn<int> commitments = GeneratedColumn<int>(
    'commitments',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keptMeta = const VerificationMeta('kept');
  @override
  late final GeneratedColumn<int> kept = GeneratedColumn<int>(
    'kept',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _streakAfterMeta = const VerificationMeta('streakAfter');
  @override
  late final GeneratedColumn<int> streakAfter = GeneratedColumn<int>(
    'streak_after',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    logicalDay,
    closed,
    qualified,
    shieldUsed,
    lowPower,
    commitments,
    kept,
    streakAfter,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_summaries';
  @override
  VerificationContext validateIntegrity(Insertable<DaySummary> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('logical_day')) {
      context.handle(_logicalDayMeta, logicalDay.isAcceptableOrUnknown(data['logical_day']!, _logicalDayMeta));
    } else if (isInserting) {
      context.missing(_logicalDayMeta);
    }
    if (data.containsKey('closed')) {
      context.handle(_closedMeta, closed.isAcceptableOrUnknown(data['closed']!, _closedMeta));
    } else if (isInserting) {
      context.missing(_closedMeta);
    }
    if (data.containsKey('qualified')) {
      context.handle(_qualifiedMeta, qualified.isAcceptableOrUnknown(data['qualified']!, _qualifiedMeta));
    } else if (isInserting) {
      context.missing(_qualifiedMeta);
    }
    if (data.containsKey('shield_used')) {
      context.handle(_shieldUsedMeta, shieldUsed.isAcceptableOrUnknown(data['shield_used']!, _shieldUsedMeta));
    } else if (isInserting) {
      context.missing(_shieldUsedMeta);
    }
    if (data.containsKey('low_power')) {
      context.handle(_lowPowerMeta, lowPower.isAcceptableOrUnknown(data['low_power']!, _lowPowerMeta));
    } else if (isInserting) {
      context.missing(_lowPowerMeta);
    }
    if (data.containsKey('commitments')) {
      context.handle(_commitmentsMeta, commitments.isAcceptableOrUnknown(data['commitments']!, _commitmentsMeta));
    } else if (isInserting) {
      context.missing(_commitmentsMeta);
    }
    if (data.containsKey('kept')) {
      context.handle(_keptMeta, kept.isAcceptableOrUnknown(data['kept']!, _keptMeta));
    } else if (isInserting) {
      context.missing(_keptMeta);
    }
    if (data.containsKey('streak_after')) {
      context.handle(_streakAfterMeta, streakAfter.isAcceptableOrUnknown(data['streak_after']!, _streakAfterMeta));
    } else if (isInserting) {
      context.missing(_streakAfterMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {logicalDay},
  ];
  @override
  DaySummary map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DaySummary(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      logicalDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}logical_day'])!,
      closed: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}closed'])!,
      qualified: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}qualified'])!,
      shieldUsed: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}shield_used'])!,
      lowPower: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}low_power'])!,
      commitments: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}commitments'])!,
      kept: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}kept'])!,
      streakAfter: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}streak_after'])!,
    );
  }

  @override
  $DaySummaryRowsTable createAlias(String alias) {
    return $DaySummaryRowsTable(attachedDatabase, alias);
  }
}

class DaySummaryRowsCompanion extends UpdateCompanion<DaySummary> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> logicalDay;
  final Value<bool> closed;
  final Value<bool> qualified;
  final Value<bool> shieldUsed;
  final Value<bool> lowPower;
  final Value<int> commitments;
  final Value<int> kept;
  final Value<int> streakAfter;
  final Value<int> rowid;
  const DaySummaryRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.logicalDay = const Value.absent(),
    this.closed = const Value.absent(),
    this.qualified = const Value.absent(),
    this.shieldUsed = const Value.absent(),
    this.lowPower = const Value.absent(),
    this.commitments = const Value.absent(),
    this.kept = const Value.absent(),
    this.streakAfter = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DaySummaryRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String logicalDay,
    required bool closed,
    required bool qualified,
    required bool shieldUsed,
    required bool lowPower,
    required int commitments,
    required int kept,
    required int streakAfter,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       logicalDay = Value(logicalDay),
       closed = Value(closed),
       qualified = Value(qualified),
       shieldUsed = Value(shieldUsed),
       lowPower = Value(lowPower),
       commitments = Value(commitments),
       kept = Value(kept),
       streakAfter = Value(streakAfter);
  static Insertable<DaySummary> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? logicalDay,
    Expression<bool>? closed,
    Expression<bool>? qualified,
    Expression<bool>? shieldUsed,
    Expression<bool>? lowPower,
    Expression<int>? commitments,
    Expression<int>? kept,
    Expression<int>? streakAfter,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (logicalDay != null) 'logical_day': logicalDay,
      if (closed != null) 'closed': closed,
      if (qualified != null) 'qualified': qualified,
      if (shieldUsed != null) 'shield_used': shieldUsed,
      if (lowPower != null) 'low_power': lowPower,
      if (commitments != null) 'commitments': commitments,
      if (kept != null) 'kept': kept,
      if (streakAfter != null) 'streak_after': streakAfter,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DaySummaryRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? logicalDay,
    Value<bool>? closed,
    Value<bool>? qualified,
    Value<bool>? shieldUsed,
    Value<bool>? lowPower,
    Value<int>? commitments,
    Value<int>? kept,
    Value<int>? streakAfter,
    Value<int>? rowid,
  }) {
    return DaySummaryRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      logicalDay: logicalDay ?? this.logicalDay,
      closed: closed ?? this.closed,
      qualified: qualified ?? this.qualified,
      shieldUsed: shieldUsed ?? this.shieldUsed,
      lowPower: lowPower ?? this.lowPower,
      commitments: commitments ?? this.commitments,
      kept: kept ?? this.kept,
      streakAfter: streakAfter ?? this.streakAfter,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (logicalDay.present) {
      map['logical_day'] = Variable<String>(logicalDay.value);
    }
    if (closed.present) {
      map['closed'] = Variable<bool>(closed.value);
    }
    if (qualified.present) {
      map['qualified'] = Variable<bool>(qualified.value);
    }
    if (shieldUsed.present) {
      map['shield_used'] = Variable<bool>(shieldUsed.value);
    }
    if (lowPower.present) {
      map['low_power'] = Variable<bool>(lowPower.value);
    }
    if (commitments.present) {
      map['commitments'] = Variable<int>(commitments.value);
    }
    if (kept.present) {
      map['kept'] = Variable<int>(kept.value);
    }
    if (streakAfter.present) {
      map['streak_after'] = Variable<int>(streakAfter.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DaySummaryRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('logicalDay: $logicalDay, ')
          ..write('closed: $closed, ')
          ..write('qualified: $qualified, ')
          ..write('shieldUsed: $shieldUsed, ')
          ..write('lowPower: $lowPower, ')
          ..write('commitments: $commitments, ')
          ..write('kept: $kept, ')
          ..write('streakAfter: $streakAfter, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedViewRowsTable extends SavedViewRows with TableInfo<$SavedViewRowsTable, SavedView> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedViewRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>?, String> config = GeneratedColumn<String>(
    'config',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Map<String, Object?>?>($SavedViewRowsTable.$converterconfign);
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<double> sortOrder = GeneratedColumn<double>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, revision, deletedAt, name, config, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_views';
  @override
  VerificationContext validateIntegrity(Insertable<SavedView> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedView map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedView(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      config: $SavedViewRowsTable.$converterconfign.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}config']),
      ),
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $SavedViewRowsTable createAlias(String alias) {
    return $SavedViewRowsTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, Object?>, String> $converterconfig = const JsonMapConverter();
  static TypeConverter<Map<String, Object?>?, String?> $converterconfign = NullAwareTypeConverter.wrap($converterconfig);
}

class SavedViewRowsCompanion extends UpdateCompanion<SavedView> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> name;
  final Value<Map<String, Object?>?> config;
  final Value<double> sortOrder;
  final Value<int> rowid;
  const SavedViewRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.config = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedViewRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String name,
    this.config = const Value.absent(),
    required double sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       name = Value(name),
       sortOrder = Value(sortOrder);
  static Insertable<SavedView> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? name,
    Expression<String>? config,
    Expression<double>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (config != null) 'config': config,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedViewRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? name,
    Value<Map<String, Object?>?>? config,
    Value<double>? sortOrder,
    Value<int>? rowid,
  }) {
    return SavedViewRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      config: config ?? this.config,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (config.present) {
      map['config'] = Variable<String>($SavedViewRowsTable.$converterconfign.toSql(config.value));
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<double>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedViewRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('config: $config, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RuleRowsTable extends RuleRows with TableInfo<$RuleRowsTable, Rule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RuleRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta('enabled');
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("enabled" IN (0, 1))'),
  );
  static const VerificationMeta _triggerMeta = const VerificationMeta('trigger');
  @override
  late final GeneratedColumn<String> trigger = GeneratedColumn<String>(
    'trigger',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>?, String> triggerArgs = GeneratedColumn<String>(
    'trigger_args',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Map<String, Object?>?>($RuleRowsTable.$convertertriggerArgsn);
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>?, String> actionArgs = GeneratedColumn<String>(
    'action_args',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Map<String, Object?>?>($RuleRowsTable.$converteractionArgsn);
  static const VerificationMeta _lastRunAtMeta = const VerificationMeta('lastRunAt');
  @override
  late final GeneratedColumn<int> lastRunAt = GeneratedColumn<int>(
    'last_run_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    name,
    enabled,
    trigger,
    triggerArgs,
    action,
    actionArgs,
    lastRunAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rules';
  @override
  VerificationContext validateIntegrity(Insertable<Rule> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(_enabledMeta, enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta));
    } else if (isInserting) {
      context.missing(_enabledMeta);
    }
    if (data.containsKey('trigger')) {
      context.handle(_triggerMeta, trigger.isAcceptableOrUnknown(data['trigger']!, _triggerMeta));
    } else if (isInserting) {
      context.missing(_triggerMeta);
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta, action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('last_run_at')) {
      context.handle(_lastRunAtMeta, lastRunAt.isAcceptableOrUnknown(data['last_run_at']!, _lastRunAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Rule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Rule(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      enabled: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}enabled'])!,
      trigger: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}trigger'])!,
      triggerArgs: $RuleRowsTable.$convertertriggerArgsn.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}trigger_args']),
      ),
      action: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      actionArgs: $RuleRowsTable.$converteractionArgsn.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}action_args']),
      ),
      lastRunAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_run_at']),
    );
  }

  @override
  $RuleRowsTable createAlias(String alias) {
    return $RuleRowsTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, Object?>, String> $convertertriggerArgs = const JsonMapConverter();
  static TypeConverter<Map<String, Object?>?, String?> $convertertriggerArgsn = NullAwareTypeConverter.wrap($convertertriggerArgs);
  static TypeConverter<Map<String, Object?>, String> $converteractionArgs = const JsonMapConverter();
  static TypeConverter<Map<String, Object?>?, String?> $converteractionArgsn = NullAwareTypeConverter.wrap($converteractionArgs);
}

class RuleRowsCompanion extends UpdateCompanion<Rule> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> name;
  final Value<bool> enabled;
  final Value<String> trigger;
  final Value<Map<String, Object?>?> triggerArgs;
  final Value<String> action;
  final Value<Map<String, Object?>?> actionArgs;
  final Value<int?> lastRunAt;
  final Value<int> rowid;
  const RuleRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.enabled = const Value.absent(),
    this.trigger = const Value.absent(),
    this.triggerArgs = const Value.absent(),
    this.action = const Value.absent(),
    this.actionArgs = const Value.absent(),
    this.lastRunAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RuleRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String name,
    required bool enabled,
    required String trigger,
    this.triggerArgs = const Value.absent(),
    required String action,
    this.actionArgs = const Value.absent(),
    this.lastRunAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       name = Value(name),
       enabled = Value(enabled),
       trigger = Value(trigger),
       action = Value(action);
  static Insertable<Rule> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? name,
    Expression<bool>? enabled,
    Expression<String>? trigger,
    Expression<String>? triggerArgs,
    Expression<String>? action,
    Expression<String>? actionArgs,
    Expression<int>? lastRunAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (enabled != null) 'enabled': enabled,
      if (trigger != null) 'trigger': trigger,
      if (triggerArgs != null) 'trigger_args': triggerArgs,
      if (action != null) 'action': action,
      if (actionArgs != null) 'action_args': actionArgs,
      if (lastRunAt != null) 'last_run_at': lastRunAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RuleRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? name,
    Value<bool>? enabled,
    Value<String>? trigger,
    Value<Map<String, Object?>?>? triggerArgs,
    Value<String>? action,
    Value<Map<String, Object?>?>? actionArgs,
    Value<int?>? lastRunAt,
    Value<int>? rowid,
  }) {
    return RuleRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      enabled: enabled ?? this.enabled,
      trigger: trigger ?? this.trigger,
      triggerArgs: triggerArgs ?? this.triggerArgs,
      action: action ?? this.action,
      actionArgs: actionArgs ?? this.actionArgs,
      lastRunAt: lastRunAt ?? this.lastRunAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (trigger.present) {
      map['trigger'] = Variable<String>(trigger.value);
    }
    if (triggerArgs.present) {
      map['trigger_args'] = Variable<String>($RuleRowsTable.$convertertriggerArgsn.toSql(triggerArgs.value));
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (actionArgs.present) {
      map['action_args'] = Variable<String>($RuleRowsTable.$converteractionArgsn.toSql(actionArgs.value));
    }
    if (lastRunAt.present) {
      map['last_run_at'] = Variable<int>(lastRunAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RuleRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('enabled: $enabled, ')
          ..write('trigger: $trigger, ')
          ..write('triggerArgs: $triggerArgs, ')
          ..write('action: $action, ')
          ..write('actionArgs: $actionArgs, ')
          ..write('lastRunAt: $lastRunAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RuleRunRowsTable extends RuleRunRows with TableInfo<$RuleRunRowsTable, RuleRun> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RuleRunRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ruleIdMeta = const VerificationMeta('ruleId');
  @override
  late final GeneratedColumn<String> ruleId = GeneratedColumn<String>(
    'rule_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>('at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _okMeta = const VerificationMeta('ok');
  @override
  late final GeneratedColumn<bool> ok = GeneratedColumn<bool>(
    'ok',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("ok" IN (0, 1))'),
  );
  static const VerificationMeta _messageMeta = const VerificationMeta('message');
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, revision, deletedAt, ruleId, at, ok, message];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rule_runs';
  @override
  VerificationContext validateIntegrity(Insertable<RuleRun> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('rule_id')) {
      context.handle(_ruleIdMeta, ruleId.isAcceptableOrUnknown(data['rule_id']!, _ruleIdMeta));
    } else if (isInserting) {
      context.missing(_ruleIdMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('ok')) {
      context.handle(_okMeta, ok.isAcceptableOrUnknown(data['ok']!, _okMeta));
    } else if (isInserting) {
      context.missing(_okMeta);
    }
    if (data.containsKey('message')) {
      context.handle(_messageMeta, message.isAcceptableOrUnknown(data['message']!, _messageMeta));
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RuleRun map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RuleRun(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      ruleId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}rule_id'])!,
      at: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}at'])!,
      ok: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}ok'])!,
      message: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}message'])!,
    );
  }

  @override
  $RuleRunRowsTable createAlias(String alias) {
    return $RuleRunRowsTable(attachedDatabase, alias);
  }
}

class RuleRunRowsCompanion extends UpdateCompanion<RuleRun> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> ruleId;
  final Value<int> at;
  final Value<bool> ok;
  final Value<String> message;
  final Value<int> rowid;
  const RuleRunRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.ruleId = const Value.absent(),
    this.at = const Value.absent(),
    this.ok = const Value.absent(),
    this.message = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RuleRunRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String ruleId,
    required int at,
    required bool ok,
    required String message,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       ruleId = Value(ruleId),
       at = Value(at),
       ok = Value(ok),
       message = Value(message);
  static Insertable<RuleRun> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? ruleId,
    Expression<int>? at,
    Expression<bool>? ok,
    Expression<String>? message,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (ruleId != null) 'rule_id': ruleId,
      if (at != null) 'at': at,
      if (ok != null) 'ok': ok,
      if (message != null) 'message': message,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RuleRunRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? ruleId,
    Value<int>? at,
    Value<bool>? ok,
    Value<String>? message,
    Value<int>? rowid,
  }) {
    return RuleRunRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      ruleId: ruleId ?? this.ruleId,
      at: at ?? this.at,
      ok: ok ?? this.ok,
      message: message ?? this.message,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (ruleId.present) {
      map['rule_id'] = Variable<String>(ruleId.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (ok.present) {
      map['ok'] = Variable<bool>(ok.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RuleRunRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('ruleId: $ruleId, ')
          ..write('at: $at, ')
          ..write('ok: $ok, ')
          ..write('message: $message, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LedgerEntryRowsTable extends LedgerEntryRows with TableInfo<$LedgerEntryRowsTable, LedgerEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerEntryRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceKeyMeta = const VerificationMeta('sourceKey');
  @override
  late final GeneratedColumn<String> sourceKey = GeneratedColumn<String>(
    'source_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseKeyMeta = const VerificationMeta('baseKey');
  @override
  late final GeneratedColumn<String> baseKey = GeneratedColumn<String>(
    'base_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LedgerKind, String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<LedgerKind>($LedgerEntryRowsTable.$converterkind);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logicalDayMeta = const VerificationMeta('logicalDay');
  @override
  late final GeneratedColumn<String> logicalDay = GeneratedColumn<String>(
    'logical_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>('at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refIdMeta = const VerificationMeta('refId');
  @override
  late final GeneratedColumn<String> refId = GeneratedColumn<String>(
    'ref_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reversesMeta = const VerificationMeta('reverses');
  @override
  late final GeneratedColumn<String> reverses = GeneratedColumn<String>(
    'reverses',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    sourceKey,
    baseKey,
    kind,
    amount,
    logicalDay,
    at,
    reason,
    refId,
    reverses,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger';
  @override
  VerificationContext validateIntegrity(Insertable<LedgerEntry> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('source_key')) {
      context.handle(_sourceKeyMeta, sourceKey.isAcceptableOrUnknown(data['source_key']!, _sourceKeyMeta));
    } else if (isInserting) {
      context.missing(_sourceKeyMeta);
    }
    if (data.containsKey('base_key')) {
      context.handle(_baseKeyMeta, baseKey.isAcceptableOrUnknown(data['base_key']!, _baseKeyMeta));
    } else if (isInserting) {
      context.missing(_baseKeyMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta, amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('logical_day')) {
      context.handle(_logicalDayMeta, logicalDay.isAcceptableOrUnknown(data['logical_day']!, _logicalDayMeta));
    } else if (isInserting) {
      context.missing(_logicalDayMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta, reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('ref_id')) {
      context.handle(_refIdMeta, refId.isAcceptableOrUnknown(data['ref_id']!, _refIdMeta));
    }
    if (data.containsKey('reverses')) {
      context.handle(_reversesMeta, reverses.isAcceptableOrUnknown(data['reverses']!, _reversesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceKey},
  ];
  @override
  LedgerEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerEntry(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      sourceKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source_key'])!,
      baseKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}base_key'])!,
      kind: $LedgerEntryRowsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      ),
      amount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}amount'])!,
      logicalDay: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}logical_day'])!,
      at: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}at'])!,
      reason: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}reason'])!,
      refId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}ref_id']),
      reverses: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}reverses']),
    );
  }

  @override
  $LedgerEntryRowsTable createAlias(String alias) {
    return $LedgerEntryRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LedgerKind, String, String> $converterkind = const EnumNameConverter<LedgerKind>(LedgerKind.values);
}

class LedgerEntryRowsCompanion extends UpdateCompanion<LedgerEntry> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> sourceKey;
  final Value<String> baseKey;
  final Value<LedgerKind> kind;
  final Value<int> amount;
  final Value<String> logicalDay;
  final Value<int> at;
  final Value<String> reason;
  final Value<String?> refId;
  final Value<String?> reverses;
  final Value<int> rowid;
  const LedgerEntryRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.sourceKey = const Value.absent(),
    this.baseKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.logicalDay = const Value.absent(),
    this.at = const Value.absent(),
    this.reason = const Value.absent(),
    this.refId = const Value.absent(),
    this.reverses = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgerEntryRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String sourceKey,
    required String baseKey,
    required LedgerKind kind,
    required int amount,
    required String logicalDay,
    required int at,
    required String reason,
    this.refId = const Value.absent(),
    this.reverses = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       sourceKey = Value(sourceKey),
       baseKey = Value(baseKey),
       kind = Value(kind),
       amount = Value(amount),
       logicalDay = Value(logicalDay),
       at = Value(at),
       reason = Value(reason);
  static Insertable<LedgerEntry> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? sourceKey,
    Expression<String>? baseKey,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<String>? logicalDay,
    Expression<int>? at,
    Expression<String>? reason,
    Expression<String>? refId,
    Expression<String>? reverses,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (sourceKey != null) 'source_key': sourceKey,
      if (baseKey != null) 'base_key': baseKey,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (logicalDay != null) 'logical_day': logicalDay,
      if (at != null) 'at': at,
      if (reason != null) 'reason': reason,
      if (refId != null) 'ref_id': refId,
      if (reverses != null) 'reverses': reverses,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgerEntryRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? sourceKey,
    Value<String>? baseKey,
    Value<LedgerKind>? kind,
    Value<int>? amount,
    Value<String>? logicalDay,
    Value<int>? at,
    Value<String>? reason,
    Value<String?>? refId,
    Value<String?>? reverses,
    Value<int>? rowid,
  }) {
    return LedgerEntryRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      sourceKey: sourceKey ?? this.sourceKey,
      baseKey: baseKey ?? this.baseKey,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      logicalDay: logicalDay ?? this.logicalDay,
      at: at ?? this.at,
      reason: reason ?? this.reason,
      refId: refId ?? this.refId,
      reverses: reverses ?? this.reverses,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (sourceKey.present) {
      map['source_key'] = Variable<String>(sourceKey.value);
    }
    if (baseKey.present) {
      map['base_key'] = Variable<String>(baseKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>($LedgerEntryRowsTable.$converterkind.toSql(kind.value));
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (logicalDay.present) {
      map['logical_day'] = Variable<String>(logicalDay.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (refId.present) {
      map['ref_id'] = Variable<String>(refId.value);
    }
    if (reverses.present) {
      map['reverses'] = Variable<String>(reverses.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEntryRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('sourceKey: $sourceKey, ')
          ..write('baseKey: $baseKey, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('logicalDay: $logicalDay, ')
          ..write('at: $at, ')
          ..write('reason: $reason, ')
          ..write('refId: $refId, ')
          ..write('reverses: $reverses, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PairedBrowserRowsTable extends PairedBrowserRows with TableInfo<$PairedBrowserRowsTable, PairedBrowser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PairedBrowserRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tokenHashMeta = const VerificationMeta('tokenHash');
  @override
  late final GeneratedColumn<String> tokenHash = GeneratedColumn<String>(
    'token_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trustedMeta = const VerificationMeta('trusted');
  @override
  late final GeneratedColumn<bool> trusted = GeneratedColumn<bool>(
    'trusted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("trusted" IN (0, 1))'),
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta('lastSeenAt');
  @override
  late final GeneratedColumn<int> lastSeenAt = GeneratedColumn<int>(
    'last_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revokedAtMeta = const VerificationMeta('revokedAt');
  @override
  late final GeneratedColumn<int> revokedAt = GeneratedColumn<int>(
    'revoked_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, revision, deletedAt, name, tokenHash, trusted, lastSeenAt, revokedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'paired_browsers';
  @override
  VerificationContext validateIntegrity(Insertable<PairedBrowser> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('token_hash')) {
      context.handle(_tokenHashMeta, tokenHash.isAcceptableOrUnknown(data['token_hash']!, _tokenHashMeta));
    } else if (isInserting) {
      context.missing(_tokenHashMeta);
    }
    if (data.containsKey('trusted')) {
      context.handle(_trustedMeta, trusted.isAcceptableOrUnknown(data['trusted']!, _trustedMeta));
    } else if (isInserting) {
      context.missing(_trustedMeta);
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(_lastSeenAtMeta, lastSeenAt.isAcceptableOrUnknown(data['last_seen_at']!, _lastSeenAtMeta));
    } else if (isInserting) {
      context.missing(_lastSeenAtMeta);
    }
    if (data.containsKey('revoked_at')) {
      context.handle(_revokedAtMeta, revokedAt.isAcceptableOrUnknown(data['revoked_at']!, _revokedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PairedBrowser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PairedBrowser(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      tokenHash: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}token_hash'])!,
      trusted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}trusted'])!,
      lastSeenAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_seen_at'])!,
      revokedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revoked_at']),
    );
  }

  @override
  $PairedBrowserRowsTable createAlias(String alias) {
    return $PairedBrowserRowsTable(attachedDatabase, alias);
  }
}

class PairedBrowserRowsCompanion extends UpdateCompanion<PairedBrowser> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> name;
  final Value<String> tokenHash;
  final Value<bool> trusted;
  final Value<int> lastSeenAt;
  final Value<int?> revokedAt;
  final Value<int> rowid;
  const PairedBrowserRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.tokenHash = const Value.absent(),
    this.trusted = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.revokedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PairedBrowserRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String name,
    required String tokenHash,
    required bool trusted,
    required int lastSeenAt,
    this.revokedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       name = Value(name),
       tokenHash = Value(tokenHash),
       trusted = Value(trusted),
       lastSeenAt = Value(lastSeenAt);
  static Insertable<PairedBrowser> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? name,
    Expression<String>? tokenHash,
    Expression<bool>? trusted,
    Expression<int>? lastSeenAt,
    Expression<int>? revokedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (tokenHash != null) 'token_hash': tokenHash,
      if (trusted != null) 'trusted': trusted,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (revokedAt != null) 'revoked_at': revokedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PairedBrowserRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? name,
    Value<String>? tokenHash,
    Value<bool>? trusted,
    Value<int>? lastSeenAt,
    Value<int?>? revokedAt,
    Value<int>? rowid,
  }) {
    return PairedBrowserRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      tokenHash: tokenHash ?? this.tokenHash,
      trusted: trusted ?? this.trusted,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      revokedAt: revokedAt ?? this.revokedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (tokenHash.present) {
      map['token_hash'] = Variable<String>(tokenHash.value);
    }
    if (trusted.present) {
      map['trusted'] = Variable<bool>(trusted.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<int>(lastSeenAt.value);
    }
    if (revokedAt.present) {
      map['revoked_at'] = Variable<int>(revokedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PairedBrowserRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('tokenHash: $tokenHash, ')
          ..write('trusted: $trusted, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('revokedAt: $revokedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppliedOperationRowsTable extends AppliedOperationRows with TableInfo<$AppliedOperationRowsTable, AppliedOperation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppliedOperationRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commandMeta = const VerificationMeta('command');
  @override
  late final GeneratedColumn<String> command = GeneratedColumn<String>(
    'command',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>('at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _undoableMeta = const VerificationMeta('undoable');
  @override
  late final GeneratedColumn<bool> undoable = GeneratedColumn<bool>(
    'undoable',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("undoable" IN (0, 1))'),
  );
  static const VerificationMeta _undoneAtMeta = const VerificationMeta('undoneAt');
  @override
  late final GeneratedColumn<int> undoneAt = GeneratedColumn<int>(
    'undone_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _changesMeta = const VerificationMeta('changes');
  @override
  late final GeneratedColumn<String> changes = GeneratedColumn<String>(
    'changes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    revision,
    deletedAt,
    command,
    label,
    origin,
    at,
    undoable,
    undoneAt,
    changes,
    result,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'applied_operations';
  @override
  VerificationContext validateIntegrity(Insertable<AppliedOperation> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta, revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('command')) {
      context.handle(_commandMeta, command.isAcceptableOrUnknown(data['command']!, _commandMeta));
    } else if (isInserting) {
      context.missing(_commandMeta);
    }
    if (data.containsKey('label')) {
      context.handle(_labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(_originMeta, origin.isAcceptableOrUnknown(data['origin']!, _originMeta));
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('undoable')) {
      context.handle(_undoableMeta, undoable.isAcceptableOrUnknown(data['undoable']!, _undoableMeta));
    } else if (isInserting) {
      context.missing(_undoableMeta);
    }
    if (data.containsKey('undone_at')) {
      context.handle(_undoneAtMeta, undoneAt.isAcceptableOrUnknown(data['undone_at']!, _undoneAtMeta));
    }
    if (data.containsKey('changes')) {
      context.handle(_changesMeta, changes.isAcceptableOrUnknown(data['changes']!, _changesMeta));
    } else if (isInserting) {
      context.missing(_changesMeta);
    }
    if (data.containsKey('result')) {
      context.handle(_resultMeta, result.isAcceptableOrUnknown(data['result']!, _resultMeta));
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppliedOperation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppliedOperation(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      revision: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
      command: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}command'])!,
      label: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}label'])!,
      origin: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}origin'])!,
      at: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}at'])!,
      undoable: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}undoable'])!,
      undoneAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}undone_at']),
      changes: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}changes'])!,
      result: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}result'])!,
    );
  }

  @override
  $AppliedOperationRowsTable createAlias(String alias) {
    return $AppliedOperationRowsTable(attachedDatabase, alias);
  }
}

class AppliedOperationRowsCompanion extends UpdateCompanion<AppliedOperation> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> revision;
  final Value<int?> deletedAt;
  final Value<String> command;
  final Value<String> label;
  final Value<String> origin;
  final Value<int> at;
  final Value<bool> undoable;
  final Value<int?> undoneAt;
  final Value<String> changes;
  final Value<String> result;
  final Value<int> rowid;
  const AppliedOperationRowsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.command = const Value.absent(),
    this.label = const Value.absent(),
    this.origin = const Value.absent(),
    this.at = const Value.absent(),
    this.undoable = const Value.absent(),
    this.undoneAt = const Value.absent(),
    this.changes = const Value.absent(),
    this.result = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppliedOperationRowsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    required int revision,
    this.deletedAt = const Value.absent(),
    required String command,
    required String label,
    required String origin,
    required int at,
    required bool undoable,
    this.undoneAt = const Value.absent(),
    required String changes,
    required String result,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       revision = Value(revision),
       command = Value(command),
       label = Value(label),
       origin = Value(origin),
       at = Value(at),
       undoable = Value(undoable),
       changes = Value(changes),
       result = Value(result);
  static Insertable<AppliedOperation> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? revision,
    Expression<int>? deletedAt,
    Expression<String>? command,
    Expression<String>? label,
    Expression<String>? origin,
    Expression<int>? at,
    Expression<bool>? undoable,
    Expression<int>? undoneAt,
    Expression<String>? changes,
    Expression<String>? result,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (command != null) 'command': command,
      if (label != null) 'label': label,
      if (origin != null) 'origin': origin,
      if (at != null) 'at': at,
      if (undoable != null) 'undoable': undoable,
      if (undoneAt != null) 'undone_at': undoneAt,
      if (changes != null) 'changes': changes,
      if (result != null) 'result': result,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppliedOperationRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? revision,
    Value<int?>? deletedAt,
    Value<String>? command,
    Value<String>? label,
    Value<String>? origin,
    Value<int>? at,
    Value<bool>? undoable,
    Value<int?>? undoneAt,
    Value<String>? changes,
    Value<String>? result,
    Value<int>? rowid,
  }) {
    return AppliedOperationRowsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      deletedAt: deletedAt ?? this.deletedAt,
      command: command ?? this.command,
      label: label ?? this.label,
      origin: origin ?? this.origin,
      at: at ?? this.at,
      undoable: undoable ?? this.undoable,
      undoneAt: undoneAt ?? this.undoneAt,
      changes: changes ?? this.changes,
      result: result ?? this.result,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (command.present) {
      map['command'] = Variable<String>(command.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (undoable.present) {
      map['undoable'] = Variable<bool>(undoable.value);
    }
    if (undoneAt.present) {
      map['undone_at'] = Variable<int>(undoneAt.value);
    }
    if (changes.present) {
      map['changes'] = Variable<String>(changes.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppliedOperationRowsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('command: $command, ')
          ..write('label: $label, ')
          ..write('origin: $origin, ')
          ..write('at: $at, ')
          ..write('undoable: $undoable, ')
          ..write('undoneAt: $undoneAt, ')
          ..write('changes: $changes, ')
          ..write('result: $result, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SettingRowsTable settingRows = $SettingRowsTable(this);
  late final $AreaRowsTable areaRows = $AreaRowsTable(this);
  late final $GoalRowsTable goalRows = $GoalRowsTable(this);
  late final $MilestoneRowsTable milestoneRows = $MilestoneRowsTable(this);
  late final $ProjectRowsTable projectRows = $ProjectRowsTable(this);
  late final $TaskRowsTable taskRows = $TaskRowsTable(this);
  late final $SubtaskRowsTable subtaskRows = $SubtaskRowsTable(this);
  late final $TimeBlockRowsTable timeBlockRows = $TimeBlockRowsTable(this);
  late final $HabitRowsTable habitRows = $HabitRowsTable(this);
  late final $HabitLogRowsTable habitLogRows = $HabitLogRowsTable(this);
  late final $RoutineRowsTable routineRows = $RoutineRowsTable(this);
  late final $RoutineStepRowsTable routineStepRows = $RoutineStepRowsTable(this);
  late final $RoutineRunRowsTable routineRunRows = $RoutineRunRowsTable(this);
  late final $SleepPlanRowsTable sleepPlanRows = $SleepPlanRowsTable(this);
  late final $SleepLogRowsTable sleepLogRows = $SleepLogRowsTable(this);
  late final $FocusSessionRowsTable focusSessionRows = $FocusSessionRowsTable(this);
  late final $ScreenGroupRowsTable screenGroupRows = $ScreenGroupRowsTable(this);
  late final $ScreenSampleRowsTable screenSampleRows = $ScreenSampleRowsTable(this);
  late final $ScreenPassRowsTable screenPassRows = $ScreenPassRowsTable(this);
  late final $BookRowsTable bookRows = $BookRowsTable(this);
  late final $BookNoteRowsTable bookNoteRows = $BookNoteRowsTable(this);
  late final $ReadingSessionRowsTable readingSessionRows = $ReadingSessionRowsTable(this);
  late final $WorkoutRowsTable workoutRows = $WorkoutRowsTable(this);
  late final $WorkSessionRowsTable workSessionRows = $WorkSessionRowsTable(this);
  late final $CheckInRowsTable checkInRows = $CheckInRowsTable(this);
  late final $ReviewRowsTable reviewRows = $ReviewRowsTable(this);
  late final $QuestRowsTable questRows = $QuestRowsTable(this);
  late final $StationModuleRowsTable stationModuleRows = $StationModuleRowsTable(this);
  late final $ShopItemRowsTable shopItemRows = $ShopItemRowsTable(this);
  late final $AchievementRowsTable achievementRows = $AchievementRowsTable(this);
  late final $DaySummaryRowsTable daySummaryRows = $DaySummaryRowsTable(this);
  late final $SavedViewRowsTable savedViewRows = $SavedViewRowsTable(this);
  late final $RuleRowsTable ruleRows = $RuleRowsTable(this);
  late final $RuleRunRowsTable ruleRunRows = $RuleRunRowsTable(this);
  late final $LedgerEntryRowsTable ledgerEntryRows = $LedgerEntryRowsTable(this);
  late final $PairedBrowserRowsTable pairedBrowserRows = $PairedBrowserRowsTable(this);
  late final $AppliedOperationRowsTable appliedOperationRows = $AppliedOperationRowsTable(this);
  late final Index tasksStatus = Index('tasks_status', 'CREATE INDEX tasks_status ON tasks (status)');
  late final Index tasksScheduledDay = Index('tasks_scheduled_day', 'CREATE INDEX tasks_scheduled_day ON tasks (scheduled_day)');
  late final Index tasksCompletedDay = Index('tasks_completed_day', 'CREATE INDEX tasks_completed_day ON tasks (completed_day)');
  late final Index tasksProjectId = Index('tasks_project_id', 'CREATE INDEX tasks_project_id ON tasks (project_id)');
  late final Index subtasksTaskId = Index('subtasks_task_id', 'CREATE INDEX subtasks_task_id ON subtasks (task_id)');
  late final Index timeBlocksDay = Index('time_blocks_day', 'CREATE INDEX time_blocks_day ON time_blocks (day)');
  late final Index habitLogsHabitId = Index('habit_logs_habit_id', 'CREATE INDEX habit_logs_habit_id ON habit_logs (habit_id)');
  late final Index habitLogsLogicalDay = Index('habit_logs_logical_day', 'CREATE INDEX habit_logs_logical_day ON habit_logs (logical_day)');
  late final Index routineStepsRoutineId = Index(
    'routine_steps_routine_id',
    'CREATE INDEX routine_steps_routine_id ON routine_steps (routine_id)',
  );
  late final Index routineRunsLogicalDay = Index(
    'routine_runs_logical_day',
    'CREATE INDEX routine_runs_logical_day ON routine_runs (logical_day)',
  );
  late final Index sleepLogsLogicalDay = Index('sleep_logs_logical_day', 'CREATE INDEX sleep_logs_logical_day ON sleep_logs (logical_day)');
  late final Index focusSessionsLogicalDay = Index(
    'focus_sessions_logical_day',
    'CREATE INDEX focus_sessions_logical_day ON focus_sessions (logical_day)',
  );
  late final Index screenSamplesLogicalDay = Index(
    'screen_samples_logical_day',
    'CREATE INDEX screen_samples_logical_day ON screen_samples (logical_day)',
  );
  late final Index screenSamplesGroupId = Index(
    'screen_samples_group_id',
    'CREATE INDEX screen_samples_group_id ON screen_samples (group_id)',
  );
  late final Index bookNotesBookId = Index('book_notes_book_id', 'CREATE INDEX book_notes_book_id ON book_notes (book_id)');
  late final Index readingSessionsLogicalDay = Index(
    'reading_sessions_logical_day',
    'CREATE INDEX reading_sessions_logical_day ON reading_sessions (logical_day)',
  );
  late final Index workoutsLogicalDay = Index('workouts_logical_day', 'CREATE INDEX workouts_logical_day ON workouts (logical_day)');
  late final Index workSessionsLogicalDay = Index(
    'work_sessions_logical_day',
    'CREATE INDEX work_sessions_logical_day ON work_sessions (logical_day)',
  );
  late final Index questsPeriodDay = Index('quests_period_day', 'CREATE INDEX quests_period_day ON quests (period_day)');
  late final Index ledgerKind = Index('ledger_kind', 'CREATE INDEX ledger_kind ON ledger (kind)');
  late final Index ledgerLogicalDay = Index('ledger_logical_day', 'CREATE INDEX ledger_logical_day ON ledger (logical_day)');
  late final Index ledgerBaseKey = Index('ledger_base_key', 'CREATE INDEX ledger_base_key ON ledger (base_key)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settingRows,
    areaRows,
    goalRows,
    milestoneRows,
    projectRows,
    taskRows,
    subtaskRows,
    timeBlockRows,
    habitRows,
    habitLogRows,
    routineRows,
    routineStepRows,
    routineRunRows,
    sleepPlanRows,
    sleepLogRows,
    focusSessionRows,
    screenGroupRows,
    screenSampleRows,
    screenPassRows,
    bookRows,
    bookNoteRows,
    readingSessionRows,
    workoutRows,
    workSessionRows,
    checkInRows,
    reviewRows,
    questRows,
    stationModuleRows,
    shopItemRows,
    achievementRows,
    daySummaryRows,
    savedViewRows,
    ruleRows,
    ruleRunRows,
    ledgerEntryRows,
    pairedBrowserRows,
    appliedOperationRows,
    tasksStatus,
    tasksScheduledDay,
    tasksCompletedDay,
    tasksProjectId,
    subtasksTaskId,
    timeBlocksDay,
    habitLogsHabitId,
    habitLogsLogicalDay,
    routineStepsRoutineId,
    routineRunsLogicalDay,
    sleepLogsLogicalDay,
    focusSessionsLogicalDay,
    screenSamplesLogicalDay,
    screenSamplesGroupId,
    bookNotesBookId,
    readingSessionsLogicalDay,
    workoutsLogicalDay,
    workSessionsLogicalDay,
    questsPeriodDay,
    ledgerKind,
    ledgerLogicalDay,
    ledgerBaseKey,
  ];
}

typedef $$SettingRowsTableCreateCompanionBuilder = SettingRowsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingRowsTableUpdateCompanionBuilder = SettingRowsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingRowsTableFilterComposer extends Composer<_$AppDatabase, $SettingRowsTable> {
  $$SettingRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SettingRowsTableOrderingComposer extends Composer<_$AppDatabase, $SettingRowsTable> {
  $$SettingRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SettingRowsTableAnnotationComposer extends Composer<_$AppDatabase, $SettingRowsTable> {
  $$SettingRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value => $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingRowsTable,
          SettingRow,
          $$SettingRowsTableFilterComposer,
          $$SettingRowsTableOrderingComposer,
          $$SettingRowsTableAnnotationComposer,
          $$SettingRowsTableCreateCompanionBuilder,
          $$SettingRowsTableUpdateCompanionBuilder,
          (SettingRow, BaseReferences<_$AppDatabase, $SettingRowsTable, SettingRow>),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingRowsTableTableManager(_$AppDatabase db, $SettingRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SettingRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SettingRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SettingRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingRowsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({required String key, required String value, Value<int> rowid = const Value.absent()}) =>
              SettingRowsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingRowsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingRowsTable, SettingRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingRowsTable,
      SettingRow,
      $$SettingRowsTableFilterComposer,
      $$SettingRowsTableOrderingComposer,
      $$SettingRowsTableAnnotationComposer,
      $$SettingRowsTableCreateCompanionBuilder,
      $$SettingRowsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingRowsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$AreaRowsTableCreateCompanionBuilder = AreaRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String name,
  required String icon,
  required int color,
  Value<ModuleKey?> module,
  required double sortOrder,
  Value<int> rowid,
});
typedef $$AreaRowsTableUpdateCompanionBuilder = AreaRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> name,
  Value<String> icon,
  Value<int> color,
  Value<ModuleKey?> module,
  Value<double> sortOrder,
  Value<int> rowid,
});

class $$AreaRowsTableFilterComposer extends Composer<_$AppDatabase, $AreaRowsTable> {
  $$AreaRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get icon => $composableBuilder(column: $table.icon, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get color => $composableBuilder(column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<ModuleKey?, ModuleKey, String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$AreaRowsTableOrderingComposer extends Composer<_$AppDatabase, $AreaRowsTable> {
  $$AreaRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get icon => $composableBuilder(column: $table.icon, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get color => $composableBuilder(column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get module => $composableBuilder(column: $table.module, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$AreaRowsTableAnnotationComposer extends Composer<_$AppDatabase, $AreaRowsTable> {
  $$AreaRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon => $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get color => $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ModuleKey?, String> get module => $composableBuilder(column: $table.module, builder: (column) => column);

  GeneratedColumn<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$AreaRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AreaRowsTable,
          Area,
          $$AreaRowsTableFilterComposer,
          $$AreaRowsTableOrderingComposer,
          $$AreaRowsTableAnnotationComposer,
          $$AreaRowsTableCreateCompanionBuilder,
          $$AreaRowsTableUpdateCompanionBuilder,
          (Area, BaseReferences<_$AppDatabase, $AreaRowsTable, Area>),
          Area,
          PrefetchHooks Function()
        > {
  $$AreaRowsTableTableManager(_$AppDatabase db, $AreaRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AreaRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AreaRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AreaRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<ModuleKey?> module = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AreaRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                name: name,
                icon: icon,
                color: color,
                module: module,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String name,
                required String icon,
                required int color,
                Value<ModuleKey?> module = const Value.absent(),
                required double sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => AreaRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                name: name,
                icon: icon,
                color: color,
                module: module,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$AreaRowsTable, Area>(table), BaseReferences<_$AppDatabase, $AreaRowsTable, Area>(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AreaRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AreaRowsTable,
      Area,
      $$AreaRowsTableFilterComposer,
      $$AreaRowsTableOrderingComposer,
      $$AreaRowsTableAnnotationComposer,
      $$AreaRowsTableCreateCompanionBuilder,
      $$AreaRowsTableUpdateCompanionBuilder,
      (Area, BaseReferences<_$AppDatabase, $AreaRowsTable, Area>),
      Area,
      PrefetchHooks Function()
    >;
typedef $$GoalRowsTableCreateCompanionBuilder = GoalRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  Value<String?> areaId,
  required String title,
  required String why,
  required String unit,
  required GoalMode mode,
  required double startValue,
  required double targetValue,
  required double currentValue,
  required String startDay,
  Value<String?> deadline,
  required GoalStatus status,
  Value<int?> completedAt,
  required double sortOrder,
  Value<int> rowid,
});
typedef $$GoalRowsTableUpdateCompanionBuilder = GoalRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String?> areaId,
  Value<String> title,
  Value<String> why,
  Value<String> unit,
  Value<GoalMode> mode,
  Value<double> startValue,
  Value<double> targetValue,
  Value<double> currentValue,
  Value<String> startDay,
  Value<String?> deadline,
  Value<GoalStatus> status,
  Value<int?> completedAt,
  Value<double> sortOrder,
  Value<int> rowid,
});

class $$GoalRowsTableFilterComposer extends Composer<_$AppDatabase, $GoalRowsTable> {
  $$GoalRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get areaId => $composableBuilder(column: $table.areaId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get why => $composableBuilder(column: $table.why, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unit => $composableBuilder(column: $table.unit, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<GoalMode, GoalMode, String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<double> get startValue => $composableBuilder(column: $table.startValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get targetValue => $composableBuilder(column: $table.targetValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get currentValue => $composableBuilder(column: $table.currentValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDay => $composableBuilder(column: $table.startDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deadline => $composableBuilder(column: $table.deadline, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<GoalStatus, GoalStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get completedAt => $composableBuilder(column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$GoalRowsTableOrderingComposer extends Composer<_$AppDatabase, $GoalRowsTable> {
  $$GoalRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get areaId => $composableBuilder(column: $table.areaId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get why => $composableBuilder(column: $table.why, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unit => $composableBuilder(column: $table.unit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mode => $composableBuilder(column: $table.mode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get startValue => $composableBuilder(column: $table.startValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get targetValue => $composableBuilder(column: $table.targetValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get currentValue => $composableBuilder(column: $table.currentValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDay => $composableBuilder(column: $table.startDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deadline => $composableBuilder(column: $table.deadline, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get completedAt => $composableBuilder(column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$GoalRowsTableAnnotationComposer extends Composer<_$AppDatabase, $GoalRowsTable> {
  $$GoalRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get areaId => $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get why => $composableBuilder(column: $table.why, builder: (column) => column);

  GeneratedColumn<String> get unit => $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GoalMode, String> get mode => $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<double> get startValue => $composableBuilder(column: $table.startValue, builder: (column) => column);

  GeneratedColumn<double> get targetValue => $composableBuilder(column: $table.targetValue, builder: (column) => column);

  GeneratedColumn<double> get currentValue => $composableBuilder(column: $table.currentValue, builder: (column) => column);

  GeneratedColumn<String> get startDay => $composableBuilder(column: $table.startDay, builder: (column) => column);

  GeneratedColumn<String> get deadline => $composableBuilder(column: $table.deadline, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GoalStatus, String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get completedAt => $composableBuilder(column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$GoalRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalRowsTable,
          Goal,
          $$GoalRowsTableFilterComposer,
          $$GoalRowsTableOrderingComposer,
          $$GoalRowsTableAnnotationComposer,
          $$GoalRowsTableCreateCompanionBuilder,
          $$GoalRowsTableUpdateCompanionBuilder,
          (Goal, BaseReferences<_$AppDatabase, $GoalRowsTable, Goal>),
          Goal,
          PrefetchHooks Function()
        > {
  $$GoalRowsTableTableManager(_$AppDatabase db, $GoalRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$GoalRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$GoalRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$GoalRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> why = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<GoalMode> mode = const Value.absent(),
                Value<double> startValue = const Value.absent(),
                Value<double> targetValue = const Value.absent(),
                Value<double> currentValue = const Value.absent(),
                Value<String> startDay = const Value.absent(),
                Value<String?> deadline = const Value.absent(),
                Value<GoalStatus> status = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                areaId: areaId,
                title: title,
                why: why,
                unit: unit,
                mode: mode,
                startValue: startValue,
                targetValue: targetValue,
                currentValue: currentValue,
                startDay: startDay,
                deadline: deadline,
                status: status,
                completedAt: completedAt,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                required String title,
                required String why,
                required String unit,
                required GoalMode mode,
                required double startValue,
                required double targetValue,
                required double currentValue,
                required String startDay,
                Value<String?> deadline = const Value.absent(),
                required GoalStatus status,
                Value<int?> completedAt = const Value.absent(),
                required double sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => GoalRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                areaId: areaId,
                title: title,
                why: why,
                unit: unit,
                mode: mode,
                startValue: startValue,
                targetValue: targetValue,
                currentValue: currentValue,
                startDay: startDay,
                deadline: deadline,
                status: status,
                completedAt: completedAt,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$GoalRowsTable, Goal>(table), BaseReferences<_$AppDatabase, $GoalRowsTable, Goal>(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GoalRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalRowsTable,
      Goal,
      $$GoalRowsTableFilterComposer,
      $$GoalRowsTableOrderingComposer,
      $$GoalRowsTableAnnotationComposer,
      $$GoalRowsTableCreateCompanionBuilder,
      $$GoalRowsTableUpdateCompanionBuilder,
      (Goal, BaseReferences<_$AppDatabase, $GoalRowsTable, Goal>),
      Goal,
      PrefetchHooks Function()
    >;
typedef $$MilestoneRowsTableCreateCompanionBuilder = MilestoneRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String goalId,
  required String title,
  Value<String?> dueDay,
  Value<int?> doneAt,
  required List<String> dependsOn,
  required double sortOrder,
  Value<int> rowid,
});
typedef $$MilestoneRowsTableUpdateCompanionBuilder = MilestoneRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> goalId,
  Value<String> title,
  Value<String?> dueDay,
  Value<int?> doneAt,
  Value<List<String>> dependsOn,
  Value<double> sortOrder,
  Value<int> rowid,
});

class $$MilestoneRowsTableFilterComposer extends Composer<_$AppDatabase, $MilestoneRowsTable> {
  $$MilestoneRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goalId => $composableBuilder(column: $table.goalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dueDay => $composableBuilder(column: $table.dueDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get doneAt => $composableBuilder(column: $table.doneAt, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get dependsOn =>
      $composableBuilder(column: $table.dependsOn, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$MilestoneRowsTableOrderingComposer extends Composer<_$AppDatabase, $MilestoneRowsTable> {
  $$MilestoneRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goalId => $composableBuilder(column: $table.goalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dueDay => $composableBuilder(column: $table.dueDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get doneAt => $composableBuilder(column: $table.doneAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dependsOn => $composableBuilder(column: $table.dependsOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$MilestoneRowsTableAnnotationComposer extends Composer<_$AppDatabase, $MilestoneRowsTable> {
  $$MilestoneRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get goalId => $composableBuilder(column: $table.goalId, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get dueDay => $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<int> get doneAt => $composableBuilder(column: $table.doneAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get dependsOn =>
      $composableBuilder(column: $table.dependsOn, builder: (column) => column);

  GeneratedColumn<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$MilestoneRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MilestoneRowsTable,
          Milestone,
          $$MilestoneRowsTableFilterComposer,
          $$MilestoneRowsTableOrderingComposer,
          $$MilestoneRowsTableAnnotationComposer,
          $$MilestoneRowsTableCreateCompanionBuilder,
          $$MilestoneRowsTableUpdateCompanionBuilder,
          (Milestone, BaseReferences<_$AppDatabase, $MilestoneRowsTable, Milestone>),
          Milestone,
          PrefetchHooks Function()
        > {
  $$MilestoneRowsTableTableManager(_$AppDatabase db, $MilestoneRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$MilestoneRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$MilestoneRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$MilestoneRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> goalId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> dueDay = const Value.absent(),
                Value<int?> doneAt = const Value.absent(),
                Value<List<String>> dependsOn = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MilestoneRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                goalId: goalId,
                title: title,
                dueDay: dueDay,
                doneAt: doneAt,
                dependsOn: dependsOn,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String goalId,
                required String title,
                Value<String?> dueDay = const Value.absent(),
                Value<int?> doneAt = const Value.absent(),
                required List<String> dependsOn,
                required double sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => MilestoneRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                goalId: goalId,
                title: title,
                dueDay: dueDay,
                doneAt: doneAt,
                dependsOn: dependsOn,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MilestoneRowsTable, Milestone>(table),
                  BaseReferences<_$AppDatabase, $MilestoneRowsTable, Milestone>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MilestoneRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MilestoneRowsTable,
      Milestone,
      $$MilestoneRowsTableFilterComposer,
      $$MilestoneRowsTableOrderingComposer,
      $$MilestoneRowsTableAnnotationComposer,
      $$MilestoneRowsTableCreateCompanionBuilder,
      $$MilestoneRowsTableUpdateCompanionBuilder,
      (Milestone, BaseReferences<_$AppDatabase, $MilestoneRowsTable, Milestone>),
      Milestone,
      PrefetchHooks Function()
    >;
typedef $$ProjectRowsTableCreateCompanionBuilder = ProjectRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  Value<String?> areaId,
  Value<String?> goalId,
  required String title,
  required String notes,
  required int color,
  required ProjectStatus status,
  required double sortOrder,
  Value<int> rowid,
});
typedef $$ProjectRowsTableUpdateCompanionBuilder = ProjectRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String?> areaId,
  Value<String?> goalId,
  Value<String> title,
  Value<String> notes,
  Value<int> color,
  Value<ProjectStatus> status,
  Value<double> sortOrder,
  Value<int> rowid,
});

class $$ProjectRowsTableFilterComposer extends Composer<_$AppDatabase, $ProjectRowsTable> {
  $$ProjectRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get areaId => $composableBuilder(column: $table.areaId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goalId => $composableBuilder(column: $table.goalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get color => $composableBuilder(column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<ProjectStatus, ProjectStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$ProjectRowsTableOrderingComposer extends Composer<_$AppDatabase, $ProjectRowsTable> {
  $$ProjectRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get areaId => $composableBuilder(column: $table.areaId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goalId => $composableBuilder(column: $table.goalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get color => $composableBuilder(column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$ProjectRowsTableAnnotationComposer extends Composer<_$AppDatabase, $ProjectRowsTable> {
  $$ProjectRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get areaId => $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get goalId => $composableBuilder(column: $table.goalId, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get color => $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ProjectStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$ProjectRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectRowsTable,
          Project,
          $$ProjectRowsTableFilterComposer,
          $$ProjectRowsTableOrderingComposer,
          $$ProjectRowsTableAnnotationComposer,
          $$ProjectRowsTableCreateCompanionBuilder,
          $$ProjectRowsTableUpdateCompanionBuilder,
          (Project, BaseReferences<_$AppDatabase, $ProjectRowsTable, Project>),
          Project,
          PrefetchHooks Function()
        > {
  $$ProjectRowsTableTableManager(_$AppDatabase db, $ProjectRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ProjectRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ProjectRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ProjectRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> goalId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<ProjectStatus> status = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                areaId: areaId,
                goalId: goalId,
                title: title,
                notes: notes,
                color: color,
                status: status,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> goalId = const Value.absent(),
                required String title,
                required String notes,
                required int color,
                required ProjectStatus status,
                required double sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => ProjectRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                areaId: areaId,
                goalId: goalId,
                title: title,
                notes: notes,
                color: color,
                status: status,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectRowsTable, Project>(table),
                  BaseReferences<_$AppDatabase, $ProjectRowsTable, Project>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProjectRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectRowsTable,
      Project,
      $$ProjectRowsTableFilterComposer,
      $$ProjectRowsTableOrderingComposer,
      $$ProjectRowsTableAnnotationComposer,
      $$ProjectRowsTableCreateCompanionBuilder,
      $$ProjectRowsTableUpdateCompanionBuilder,
      (Project, BaseReferences<_$AppDatabase, $ProjectRowsTable, Project>),
      Project,
      PrefetchHooks Function()
    >;
typedef $$TaskRowsTableCreateCompanionBuilder = TaskRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String title,
  required String notes,
  Value<String?> areaId,
  Value<String?> projectId,
  Value<String?> goalId,
  required TaskStatus status,
  required int priority,
  Value<int?> estimateMin,
  required int actualMin,
  Value<Energy?> energy,
  Value<String?> dueDay,
  Value<String?> scheduledDay,
  Value<int?> scheduledMin,
  required bool locked,
  Value<Map<String, Object?>?> recurrence,
  Value<String?> seriesId,
  required List<String> tags,
  required List<String> blockedBy,
  Value<String?> focusDay,
  required int postponeCount,
  required int stuckHandledAt,
  Value<int?> completedAt,
  Value<String?> completedDay,
  required double sortOrder,
  Value<int> rowid,
});
typedef $$TaskRowsTableUpdateCompanionBuilder = TaskRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> title,
  Value<String> notes,
  Value<String?> areaId,
  Value<String?> projectId,
  Value<String?> goalId,
  Value<TaskStatus> status,
  Value<int> priority,
  Value<int?> estimateMin,
  Value<int> actualMin,
  Value<Energy?> energy,
  Value<String?> dueDay,
  Value<String?> scheduledDay,
  Value<int?> scheduledMin,
  Value<bool> locked,
  Value<Map<String, Object?>?> recurrence,
  Value<String?> seriesId,
  Value<List<String>> tags,
  Value<List<String>> blockedBy,
  Value<String?> focusDay,
  Value<int> postponeCount,
  Value<int> stuckHandledAt,
  Value<int?> completedAt,
  Value<String?> completedDay,
  Value<double> sortOrder,
  Value<int> rowid,
});

class $$TaskRowsTableFilterComposer extends Composer<_$AppDatabase, $TaskRowsTable> {
  $$TaskRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get areaId => $composableBuilder(column: $table.areaId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get projectId => $composableBuilder(column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goalId => $composableBuilder(column: $table.goalId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<TaskStatus, TaskStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get priority => $composableBuilder(column: $table.priority, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get estimateMin => $composableBuilder(column: $table.estimateMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualMin => $composableBuilder(column: $table.actualMin, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Energy?, Energy, String> get energy =>
      $composableBuilder(column: $table.energy, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get dueDay => $composableBuilder(column: $table.dueDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get scheduledDay => $composableBuilder(column: $table.scheduledDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get scheduledMin => $composableBuilder(column: $table.scheduledMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get locked => $composableBuilder(column: $table.locked, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Map<String, Object?>?, Map<String, Object>?, String> get recurrence =>
      $composableBuilder(column: $table.recurrence, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get seriesId => $composableBuilder(column: $table.seriesId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get blockedBy =>
      $composableBuilder(column: $table.blockedBy, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get focusDay => $composableBuilder(column: $table.focusDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get postponeCount => $composableBuilder(column: $table.postponeCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stuckHandledAt => $composableBuilder(column: $table.stuckHandledAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get completedAt => $composableBuilder(column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get completedDay => $composableBuilder(column: $table.completedDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$TaskRowsTableOrderingComposer extends Composer<_$AppDatabase, $TaskRowsTable> {
  $$TaskRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get areaId => $composableBuilder(column: $table.areaId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get projectId => $composableBuilder(column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goalId => $composableBuilder(column: $table.goalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get priority => $composableBuilder(column: $table.priority, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get estimateMin => $composableBuilder(column: $table.estimateMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualMin => $composableBuilder(column: $table.actualMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get energy => $composableBuilder(column: $table.energy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dueDay => $composableBuilder(column: $table.dueDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scheduledDay => $composableBuilder(column: $table.scheduledDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get scheduledMin => $composableBuilder(column: $table.scheduledMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get locked => $composableBuilder(column: $table.locked, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recurrence => $composableBuilder(column: $table.recurrence, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get seriesId => $composableBuilder(column: $table.seriesId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tags => $composableBuilder(column: $table.tags, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get blockedBy => $composableBuilder(column: $table.blockedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get focusDay => $composableBuilder(column: $table.focusDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get postponeCount => $composableBuilder(column: $table.postponeCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stuckHandledAt =>
      $composableBuilder(column: $table.stuckHandledAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get completedAt => $composableBuilder(column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get completedDay => $composableBuilder(column: $table.completedDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$TaskRowsTableAnnotationComposer extends Composer<_$AppDatabase, $TaskRowsTable> {
  $$TaskRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get areaId => $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get projectId => $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get goalId => $composableBuilder(column: $table.goalId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TaskStatus, String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get priority => $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get estimateMin => $composableBuilder(column: $table.estimateMin, builder: (column) => column);

  GeneratedColumn<int> get actualMin => $composableBuilder(column: $table.actualMin, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Energy?, String> get energy => $composableBuilder(column: $table.energy, builder: (column) => column);

  GeneratedColumn<String> get dueDay => $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<String> get scheduledDay => $composableBuilder(column: $table.scheduledDay, builder: (column) => column);

  GeneratedColumn<int> get scheduledMin => $composableBuilder(column: $table.scheduledMin, builder: (column) => column);

  GeneratedColumn<bool> get locked => $composableBuilder(column: $table.locked, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>?, String> get recurrence =>
      $composableBuilder(column: $table.recurrence, builder: (column) => column);

  GeneratedColumn<String> get seriesId => $composableBuilder(column: $table.seriesId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get tags => $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get blockedBy =>
      $composableBuilder(column: $table.blockedBy, builder: (column) => column);

  GeneratedColumn<String> get focusDay => $composableBuilder(column: $table.focusDay, builder: (column) => column);

  GeneratedColumn<int> get postponeCount => $composableBuilder(column: $table.postponeCount, builder: (column) => column);

  GeneratedColumn<int> get stuckHandledAt => $composableBuilder(column: $table.stuckHandledAt, builder: (column) => column);

  GeneratedColumn<int> get completedAt => $composableBuilder(column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<String> get completedDay => $composableBuilder(column: $table.completedDay, builder: (column) => column);

  GeneratedColumn<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$TaskRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TaskRowsTable,
          Task,
          $$TaskRowsTableFilterComposer,
          $$TaskRowsTableOrderingComposer,
          $$TaskRowsTableAnnotationComposer,
          $$TaskRowsTableCreateCompanionBuilder,
          $$TaskRowsTableUpdateCompanionBuilder,
          (Task, BaseReferences<_$AppDatabase, $TaskRowsTable, Task>),
          Task,
          PrefetchHooks Function()
        > {
  $$TaskRowsTableTableManager(_$AppDatabase db, $TaskRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$TaskRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$TaskRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$TaskRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> projectId = const Value.absent(),
                Value<String?> goalId = const Value.absent(),
                Value<TaskStatus> status = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<int?> estimateMin = const Value.absent(),
                Value<int> actualMin = const Value.absent(),
                Value<Energy?> energy = const Value.absent(),
                Value<String?> dueDay = const Value.absent(),
                Value<String?> scheduledDay = const Value.absent(),
                Value<int?> scheduledMin = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                Value<Map<String, Object?>?> recurrence = const Value.absent(),
                Value<String?> seriesId = const Value.absent(),
                Value<List<String>> tags = const Value.absent(),
                Value<List<String>> blockedBy = const Value.absent(),
                Value<String?> focusDay = const Value.absent(),
                Value<int> postponeCount = const Value.absent(),
                Value<int> stuckHandledAt = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<String?> completedDay = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                title: title,
                notes: notes,
                areaId: areaId,
                projectId: projectId,
                goalId: goalId,
                status: status,
                priority: priority,
                estimateMin: estimateMin,
                actualMin: actualMin,
                energy: energy,
                dueDay: dueDay,
                scheduledDay: scheduledDay,
                scheduledMin: scheduledMin,
                locked: locked,
                recurrence: recurrence,
                seriesId: seriesId,
                tags: tags,
                blockedBy: blockedBy,
                focusDay: focusDay,
                postponeCount: postponeCount,
                stuckHandledAt: stuckHandledAt,
                completedAt: completedAt,
                completedDay: completedDay,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String title,
                required String notes,
                Value<String?> areaId = const Value.absent(),
                Value<String?> projectId = const Value.absent(),
                Value<String?> goalId = const Value.absent(),
                required TaskStatus status,
                required int priority,
                Value<int?> estimateMin = const Value.absent(),
                required int actualMin,
                Value<Energy?> energy = const Value.absent(),
                Value<String?> dueDay = const Value.absent(),
                Value<String?> scheduledDay = const Value.absent(),
                Value<int?> scheduledMin = const Value.absent(),
                required bool locked,
                Value<Map<String, Object?>?> recurrence = const Value.absent(),
                Value<String?> seriesId = const Value.absent(),
                required List<String> tags,
                required List<String> blockedBy,
                Value<String?> focusDay = const Value.absent(),
                required int postponeCount,
                required int stuckHandledAt,
                Value<int?> completedAt = const Value.absent(),
                Value<String?> completedDay = const Value.absent(),
                required double sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => TaskRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                title: title,
                notes: notes,
                areaId: areaId,
                projectId: projectId,
                goalId: goalId,
                status: status,
                priority: priority,
                estimateMin: estimateMin,
                actualMin: actualMin,
                energy: energy,
                dueDay: dueDay,
                scheduledDay: scheduledDay,
                scheduledMin: scheduledMin,
                locked: locked,
                recurrence: recurrence,
                seriesId: seriesId,
                tags: tags,
                blockedBy: blockedBy,
                focusDay: focusDay,
                postponeCount: postponeCount,
                stuckHandledAt: stuckHandledAt,
                completedAt: completedAt,
                completedDay: completedDay,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$TaskRowsTable, Task>(table), BaseReferences<_$AppDatabase, $TaskRowsTable, Task>(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TaskRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TaskRowsTable,
      Task,
      $$TaskRowsTableFilterComposer,
      $$TaskRowsTableOrderingComposer,
      $$TaskRowsTableAnnotationComposer,
      $$TaskRowsTableCreateCompanionBuilder,
      $$TaskRowsTableUpdateCompanionBuilder,
      (Task, BaseReferences<_$AppDatabase, $TaskRowsTable, Task>),
      Task,
      PrefetchHooks Function()
    >;
typedef $$SubtaskRowsTableCreateCompanionBuilder = SubtaskRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String taskId,
  required String title,
  required bool done,
  required double sortOrder,
  Value<int> rowid,
});
typedef $$SubtaskRowsTableUpdateCompanionBuilder = SubtaskRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> taskId,
  Value<String> title,
  Value<bool> done,
  Value<double> sortOrder,
  Value<int> rowid,
});

class $$SubtaskRowsTableFilterComposer extends Composer<_$AppDatabase, $SubtaskRowsTable> {
  $$SubtaskRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taskId => $composableBuilder(column: $table.taskId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get done => $composableBuilder(column: $table.done, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$SubtaskRowsTableOrderingComposer extends Composer<_$AppDatabase, $SubtaskRowsTable> {
  $$SubtaskRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taskId => $composableBuilder(column: $table.taskId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get done => $composableBuilder(column: $table.done, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$SubtaskRowsTableAnnotationComposer extends Composer<_$AppDatabase, $SubtaskRowsTable> {
  $$SubtaskRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get taskId => $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get done => $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$SubtaskRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubtaskRowsTable,
          Subtask,
          $$SubtaskRowsTableFilterComposer,
          $$SubtaskRowsTableOrderingComposer,
          $$SubtaskRowsTableAnnotationComposer,
          $$SubtaskRowsTableCreateCompanionBuilder,
          $$SubtaskRowsTableUpdateCompanionBuilder,
          (Subtask, BaseReferences<_$AppDatabase, $SubtaskRowsTable, Subtask>),
          Subtask,
          PrefetchHooks Function()
        > {
  $$SubtaskRowsTableTableManager(_$AppDatabase db, $SubtaskRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SubtaskRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SubtaskRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SubtaskRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubtaskRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                taskId: taskId,
                title: title,
                done: done,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String taskId,
                required String title,
                required bool done,
                required double sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => SubtaskRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                taskId: taskId,
                title: title,
                done: done,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubtaskRowsTable, Subtask>(table),
                  BaseReferences<_$AppDatabase, $SubtaskRowsTable, Subtask>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SubtaskRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubtaskRowsTable,
      Subtask,
      $$SubtaskRowsTableFilterComposer,
      $$SubtaskRowsTableOrderingComposer,
      $$SubtaskRowsTableAnnotationComposer,
      $$SubtaskRowsTableCreateCompanionBuilder,
      $$SubtaskRowsTableUpdateCompanionBuilder,
      (Subtask, BaseReferences<_$AppDatabase, $SubtaskRowsTable, Subtask>),
      Subtask,
      PrefetchHooks Function()
    >;
typedef $$TimeBlockRowsTableCreateCompanionBuilder = TimeBlockRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String day,
  required int startMin,
  required int endMin,
  required String title,
  required BlockKind kind,
  Value<String?> taskId,
  required bool locked,
  Value<String?> externalId,
  Value<int?> color,
  Value<int> rowid,
});
typedef $$TimeBlockRowsTableUpdateCompanionBuilder = TimeBlockRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> day,
  Value<int> startMin,
  Value<int> endMin,
  Value<String> title,
  Value<BlockKind> kind,
  Value<String?> taskId,
  Value<bool> locked,
  Value<String?> externalId,
  Value<int?> color,
  Value<int> rowid,
});

class $$TimeBlockRowsTableFilterComposer extends Composer<_$AppDatabase, $TimeBlockRowsTable> {
  $$TimeBlockRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get startMin => $composableBuilder(column: $table.startMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get endMin => $composableBuilder(column: $table.endMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<BlockKind, BlockKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get taskId => $composableBuilder(column: $table.taskId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get locked => $composableBuilder(column: $table.locked, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get externalId => $composableBuilder(column: $table.externalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get color => $composableBuilder(column: $table.color, builder: (column) => ColumnFilters(column));
}

class $$TimeBlockRowsTableOrderingComposer extends Composer<_$AppDatabase, $TimeBlockRowsTable> {
  $$TimeBlockRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startMin => $composableBuilder(column: $table.startMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get endMin => $composableBuilder(column: $table.endMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taskId => $composableBuilder(column: $table.taskId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get locked => $composableBuilder(column: $table.locked, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get externalId => $composableBuilder(column: $table.externalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get color => $composableBuilder(column: $table.color, builder: (column) => ColumnOrderings(column));
}

class $$TimeBlockRowsTableAnnotationComposer extends Composer<_$AppDatabase, $TimeBlockRowsTable> {
  $$TimeBlockRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get startMin => $composableBuilder(column: $table.startMin, builder: (column) => column);

  GeneratedColumn<int> get endMin => $composableBuilder(column: $table.endMin, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BlockKind, String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get taskId => $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<bool> get locked => $composableBuilder(column: $table.locked, builder: (column) => column);

  GeneratedColumn<String> get externalId => $composableBuilder(column: $table.externalId, builder: (column) => column);

  GeneratedColumn<int> get color => $composableBuilder(column: $table.color, builder: (column) => column);
}

class $$TimeBlockRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TimeBlockRowsTable,
          TimeBlock,
          $$TimeBlockRowsTableFilterComposer,
          $$TimeBlockRowsTableOrderingComposer,
          $$TimeBlockRowsTableAnnotationComposer,
          $$TimeBlockRowsTableCreateCompanionBuilder,
          $$TimeBlockRowsTableUpdateCompanionBuilder,
          (TimeBlock, BaseReferences<_$AppDatabase, $TimeBlockRowsTable, TimeBlock>),
          TimeBlock,
          PrefetchHooks Function()
        > {
  $$TimeBlockRowsTableTableManager(_$AppDatabase db, $TimeBlockRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$TimeBlockRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$TimeBlockRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$TimeBlockRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> startMin = const Value.absent(),
                Value<int> endMin = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<BlockKind> kind = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                Value<String?> externalId = const Value.absent(),
                Value<int?> color = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TimeBlockRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                day: day,
                startMin: startMin,
                endMin: endMin,
                title: title,
                kind: kind,
                taskId: taskId,
                locked: locked,
                externalId: externalId,
                color: color,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String day,
                required int startMin,
                required int endMin,
                required String title,
                required BlockKind kind,
                Value<String?> taskId = const Value.absent(),
                required bool locked,
                Value<String?> externalId = const Value.absent(),
                Value<int?> color = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TimeBlockRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                day: day,
                startMin: startMin,
                endMin: endMin,
                title: title,
                kind: kind,
                taskId: taskId,
                locked: locked,
                externalId: externalId,
                color: color,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimeBlockRowsTable, TimeBlock>(table),
                  BaseReferences<_$AppDatabase, $TimeBlockRowsTable, TimeBlock>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TimeBlockRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TimeBlockRowsTable,
      TimeBlock,
      $$TimeBlockRowsTableFilterComposer,
      $$TimeBlockRowsTableOrderingComposer,
      $$TimeBlockRowsTableAnnotationComposer,
      $$TimeBlockRowsTableCreateCompanionBuilder,
      $$TimeBlockRowsTableUpdateCompanionBuilder,
      (TimeBlock, BaseReferences<_$AppDatabase, $TimeBlockRowsTable, TimeBlock>),
      TimeBlock,
      PrefetchHooks Function()
    >;
typedef $$HabitRowsTableCreateCompanionBuilder = HabitRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  Value<String?> areaId,
  Value<String?> goalId,
  required String title,
  required String icon,
  required int color,
  required HabitType type,
  required HabitSchedule schedule,
  required List<int> days,
  required int perWeek,
  required String cue,
  required String unit,
  required double target,
  required double minTarget,
  required String minLabel,
  required HabitSource source,
  required double strength,
  Value<int?> reminderMin,
  required String startDay,
  Value<int?> archivedAt,
  required double sortOrder,
  Value<int> rowid,
});
typedef $$HabitRowsTableUpdateCompanionBuilder = HabitRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String?> areaId,
  Value<String?> goalId,
  Value<String> title,
  Value<String> icon,
  Value<int> color,
  Value<HabitType> type,
  Value<HabitSchedule> schedule,
  Value<List<int>> days,
  Value<int> perWeek,
  Value<String> cue,
  Value<String> unit,
  Value<double> target,
  Value<double> minTarget,
  Value<String> minLabel,
  Value<HabitSource> source,
  Value<double> strength,
  Value<int?> reminderMin,
  Value<String> startDay,
  Value<int?> archivedAt,
  Value<double> sortOrder,
  Value<int> rowid,
});

class $$HabitRowsTableFilterComposer extends Composer<_$AppDatabase, $HabitRowsTable> {
  $$HabitRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get areaId => $composableBuilder(column: $table.areaId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goalId => $composableBuilder(column: $table.goalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get icon => $composableBuilder(column: $table.icon, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get color => $composableBuilder(column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<HabitType, HabitType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<HabitSchedule, HabitSchedule, String> get schedule =>
      $composableBuilder(column: $table.schedule, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<List<int>, List<int>, String> get days =>
      $composableBuilder(column: $table.days, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get perWeek => $composableBuilder(column: $table.perWeek, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cue => $composableBuilder(column: $table.cue, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unit => $composableBuilder(column: $table.unit, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get target => $composableBuilder(column: $table.target, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get minTarget => $composableBuilder(column: $table.minTarget, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get minLabel => $composableBuilder(column: $table.minLabel, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<HabitSource, HabitSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<double> get strength => $composableBuilder(column: $table.strength, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderMin => $composableBuilder(column: $table.reminderMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDay => $composableBuilder(column: $table.startDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get archivedAt => $composableBuilder(column: $table.archivedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$HabitRowsTableOrderingComposer extends Composer<_$AppDatabase, $HabitRowsTable> {
  $$HabitRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get areaId => $composableBuilder(column: $table.areaId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goalId => $composableBuilder(column: $table.goalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get icon => $composableBuilder(column: $table.icon, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get color => $composableBuilder(column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get schedule => $composableBuilder(column: $table.schedule, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get days => $composableBuilder(column: $table.days, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get perWeek => $composableBuilder(column: $table.perWeek, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cue => $composableBuilder(column: $table.cue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unit => $composableBuilder(column: $table.unit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get target => $composableBuilder(column: $table.target, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get minTarget => $composableBuilder(column: $table.minTarget, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get minLabel => $composableBuilder(column: $table.minLabel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get strength => $composableBuilder(column: $table.strength, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderMin => $composableBuilder(column: $table.reminderMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDay => $composableBuilder(column: $table.startDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get archivedAt => $composableBuilder(column: $table.archivedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$HabitRowsTableAnnotationComposer extends Composer<_$AppDatabase, $HabitRowsTable> {
  $$HabitRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get areaId => $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get goalId => $composableBuilder(column: $table.goalId, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get icon => $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get color => $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumnWithTypeConverter<HabitType, String> get type => $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumnWithTypeConverter<HabitSchedule, String> get schedule =>
      $composableBuilder(column: $table.schedule, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get days => $composableBuilder(column: $table.days, builder: (column) => column);

  GeneratedColumn<int> get perWeek => $composableBuilder(column: $table.perWeek, builder: (column) => column);

  GeneratedColumn<String> get cue => $composableBuilder(column: $table.cue, builder: (column) => column);

  GeneratedColumn<String> get unit => $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get target => $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<double> get minTarget => $composableBuilder(column: $table.minTarget, builder: (column) => column);

  GeneratedColumn<String> get minLabel => $composableBuilder(column: $table.minLabel, builder: (column) => column);

  GeneratedColumnWithTypeConverter<HabitSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<double> get strength => $composableBuilder(column: $table.strength, builder: (column) => column);

  GeneratedColumn<int> get reminderMin => $composableBuilder(column: $table.reminderMin, builder: (column) => column);

  GeneratedColumn<String> get startDay => $composableBuilder(column: $table.startDay, builder: (column) => column);

  GeneratedColumn<int> get archivedAt => $composableBuilder(column: $table.archivedAt, builder: (column) => column);

  GeneratedColumn<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$HabitRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitRowsTable,
          Habit,
          $$HabitRowsTableFilterComposer,
          $$HabitRowsTableOrderingComposer,
          $$HabitRowsTableAnnotationComposer,
          $$HabitRowsTableCreateCompanionBuilder,
          $$HabitRowsTableUpdateCompanionBuilder,
          (Habit, BaseReferences<_$AppDatabase, $HabitRowsTable, Habit>),
          Habit,
          PrefetchHooks Function()
        > {
  $$HabitRowsTableTableManager(_$AppDatabase db, $HabitRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$HabitRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$HabitRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$HabitRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> goalId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<HabitType> type = const Value.absent(),
                Value<HabitSchedule> schedule = const Value.absent(),
                Value<List<int>> days = const Value.absent(),
                Value<int> perWeek = const Value.absent(),
                Value<String> cue = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<double> target = const Value.absent(),
                Value<double> minTarget = const Value.absent(),
                Value<String> minLabel = const Value.absent(),
                Value<HabitSource> source = const Value.absent(),
                Value<double> strength = const Value.absent(),
                Value<int?> reminderMin = const Value.absent(),
                Value<String> startDay = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                areaId: areaId,
                goalId: goalId,
                title: title,
                icon: icon,
                color: color,
                type: type,
                schedule: schedule,
                days: days,
                perWeek: perWeek,
                cue: cue,
                unit: unit,
                target: target,
                minTarget: minTarget,
                minLabel: minLabel,
                source: source,
                strength: strength,
                reminderMin: reminderMin,
                startDay: startDay,
                archivedAt: archivedAt,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<String?> goalId = const Value.absent(),
                required String title,
                required String icon,
                required int color,
                required HabitType type,
                required HabitSchedule schedule,
                required List<int> days,
                required int perWeek,
                required String cue,
                required String unit,
                required double target,
                required double minTarget,
                required String minLabel,
                required HabitSource source,
                required double strength,
                Value<int?> reminderMin = const Value.absent(),
                required String startDay,
                Value<int?> archivedAt = const Value.absent(),
                required double sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => HabitRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                areaId: areaId,
                goalId: goalId,
                title: title,
                icon: icon,
                color: color,
                type: type,
                schedule: schedule,
                days: days,
                perWeek: perWeek,
                cue: cue,
                unit: unit,
                target: target,
                minTarget: minTarget,
                minLabel: minLabel,
                source: source,
                strength: strength,
                reminderMin: reminderMin,
                startDay: startDay,
                archivedAt: archivedAt,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$HabitRowsTable, Habit>(table), BaseReferences<_$AppDatabase, $HabitRowsTable, Habit>(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HabitRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitRowsTable,
      Habit,
      $$HabitRowsTableFilterComposer,
      $$HabitRowsTableOrderingComposer,
      $$HabitRowsTableAnnotationComposer,
      $$HabitRowsTableCreateCompanionBuilder,
      $$HabitRowsTableUpdateCompanionBuilder,
      (Habit, BaseReferences<_$AppDatabase, $HabitRowsTable, Habit>),
      Habit,
      PrefetchHooks Function()
    >;
typedef $$HabitLogRowsTableCreateCompanionBuilder = HabitLogRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String habitId,
  required String logicalDay,
  required double value,
  required LogLevel level,
  required HabitSource source,
  Value<int> rowid,
});
typedef $$HabitLogRowsTableUpdateCompanionBuilder = HabitLogRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> habitId,
  Value<String> logicalDay,
  Value<double> value,
  Value<LogLevel> level,
  Value<HabitSource> source,
  Value<int> rowid,
});

class $$HabitLogRowsTableFilterComposer extends Composer<_$AppDatabase, $HabitLogRowsTable> {
  $$HabitLogRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get habitId => $composableBuilder(column: $table.habitId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get value => $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<LogLevel, LogLevel, String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<HabitSource, HabitSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnWithTypeConverterFilters(column));
}

class $$HabitLogRowsTableOrderingComposer extends Composer<_$AppDatabase, $HabitLogRowsTable> {
  $$HabitLogRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get habitId => $composableBuilder(column: $table.habitId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get value => $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get level => $composableBuilder(column: $table.level, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));
}

class $$HabitLogRowsTableAnnotationComposer extends Composer<_$AppDatabase, $HabitLogRowsTable> {
  $$HabitLogRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get habitId => $composableBuilder(column: $table.habitId, builder: (column) => column);

  GeneratedColumn<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => column);

  GeneratedColumn<double> get value => $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LogLevel, String> get level => $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumnWithTypeConverter<HabitSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$HabitLogRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitLogRowsTable,
          HabitLog,
          $$HabitLogRowsTableFilterComposer,
          $$HabitLogRowsTableOrderingComposer,
          $$HabitLogRowsTableAnnotationComposer,
          $$HabitLogRowsTableCreateCompanionBuilder,
          $$HabitLogRowsTableUpdateCompanionBuilder,
          (HabitLog, BaseReferences<_$AppDatabase, $HabitLogRowsTable, HabitLog>),
          HabitLog,
          PrefetchHooks Function()
        > {
  $$HabitLogRowsTableTableManager(_$AppDatabase db, $HabitLogRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$HabitLogRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$HabitLogRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$HabitLogRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> habitId = const Value.absent(),
                Value<String> logicalDay = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<LogLevel> level = const Value.absent(),
                Value<HabitSource> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitLogRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                habitId: habitId,
                logicalDay: logicalDay,
                value: value,
                level: level,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String habitId,
                required String logicalDay,
                required double value,
                required LogLevel level,
                required HabitSource source,
                Value<int> rowid = const Value.absent(),
              }) => HabitLogRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                habitId: habitId,
                logicalDay: logicalDay,
                value: value,
                level: level,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HabitLogRowsTable, HabitLog>(table),
                  BaseReferences<_$AppDatabase, $HabitLogRowsTable, HabitLog>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HabitLogRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitLogRowsTable,
      HabitLog,
      $$HabitLogRowsTableFilterComposer,
      $$HabitLogRowsTableOrderingComposer,
      $$HabitLogRowsTableAnnotationComposer,
      $$HabitLogRowsTableCreateCompanionBuilder,
      $$HabitLogRowsTableUpdateCompanionBuilder,
      (HabitLog, BaseReferences<_$AppDatabase, $HabitLogRowsTable, HabitLog>),
      HabitLog,
      PrefetchHooks Function()
    >;
typedef $$RoutineRowsTableCreateCompanionBuilder = RoutineRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String title,
  required RoutineKind kind,
  required RoutineTrigger trigger,
  required int triggerMin,
  required List<int> days,
  required bool enabled,
  required bool remind,
  required double sortOrder,
  Value<int> rowid,
});
typedef $$RoutineRowsTableUpdateCompanionBuilder = RoutineRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> title,
  Value<RoutineKind> kind,
  Value<RoutineTrigger> trigger,
  Value<int> triggerMin,
  Value<List<int>> days,
  Value<bool> enabled,
  Value<bool> remind,
  Value<double> sortOrder,
  Value<int> rowid,
});

class $$RoutineRowsTableFilterComposer extends Composer<_$AppDatabase, $RoutineRowsTable> {
  $$RoutineRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<RoutineKind, RoutineKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<RoutineTrigger, RoutineTrigger, String> get trigger =>
      $composableBuilder(column: $table.trigger, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get triggerMin => $composableBuilder(column: $table.triggerMin, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<int>, List<int>, String> get days =>
      $composableBuilder(column: $table.days, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get enabled => $composableBuilder(column: $table.enabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get remind => $composableBuilder(column: $table.remind, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$RoutineRowsTableOrderingComposer extends Composer<_$AppDatabase, $RoutineRowsTable> {
  $$RoutineRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get trigger => $composableBuilder(column: $table.trigger, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get triggerMin => $composableBuilder(column: $table.triggerMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get days => $composableBuilder(column: $table.days, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enabled => $composableBuilder(column: $table.enabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get remind => $composableBuilder(column: $table.remind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$RoutineRowsTableAnnotationComposer extends Composer<_$AppDatabase, $RoutineRowsTable> {
  $$RoutineRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RoutineKind, String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RoutineTrigger, String> get trigger =>
      $composableBuilder(column: $table.trigger, builder: (column) => column);

  GeneratedColumn<int> get triggerMin => $composableBuilder(column: $table.triggerMin, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get days => $composableBuilder(column: $table.days, builder: (column) => column);

  GeneratedColumn<bool> get enabled => $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<bool> get remind => $composableBuilder(column: $table.remind, builder: (column) => column);

  GeneratedColumn<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$RoutineRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineRowsTable,
          Routine,
          $$RoutineRowsTableFilterComposer,
          $$RoutineRowsTableOrderingComposer,
          $$RoutineRowsTableAnnotationComposer,
          $$RoutineRowsTableCreateCompanionBuilder,
          $$RoutineRowsTableUpdateCompanionBuilder,
          (Routine, BaseReferences<_$AppDatabase, $RoutineRowsTable, Routine>),
          Routine,
          PrefetchHooks Function()
        > {
  $$RoutineRowsTableTableManager(_$AppDatabase db, $RoutineRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RoutineRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RoutineRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RoutineRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<RoutineKind> kind = const Value.absent(),
                Value<RoutineTrigger> trigger = const Value.absent(),
                Value<int> triggerMin = const Value.absent(),
                Value<List<int>> days = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> remind = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                title: title,
                kind: kind,
                trigger: trigger,
                triggerMin: triggerMin,
                days: days,
                enabled: enabled,
                remind: remind,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String title,
                required RoutineKind kind,
                required RoutineTrigger trigger,
                required int triggerMin,
                required List<int> days,
                required bool enabled,
                required bool remind,
                required double sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => RoutineRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                title: title,
                kind: kind,
                trigger: trigger,
                triggerMin: triggerMin,
                days: days,
                enabled: enabled,
                remind: remind,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutineRowsTable, Routine>(table),
                  BaseReferences<_$AppDatabase, $RoutineRowsTable, Routine>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoutineRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineRowsTable,
      Routine,
      $$RoutineRowsTableFilterComposer,
      $$RoutineRowsTableOrderingComposer,
      $$RoutineRowsTableAnnotationComposer,
      $$RoutineRowsTableCreateCompanionBuilder,
      $$RoutineRowsTableUpdateCompanionBuilder,
      (Routine, BaseReferences<_$AppDatabase, $RoutineRowsTable, Routine>),
      Routine,
      PrefetchHooks Function()
    >;
typedef $$RoutineStepRowsTableCreateCompanionBuilder = RoutineStepRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String routineId,
  required String title,
  required int durationSec,
  Value<int?> shortSec,
  required bool hasTimer,
  required bool optional,
  Value<String?> habitId,
  required double sortOrder,
  Value<int> rowid,
});
typedef $$RoutineStepRowsTableUpdateCompanionBuilder = RoutineStepRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> routineId,
  Value<String> title,
  Value<int> durationSec,
  Value<int?> shortSec,
  Value<bool> hasTimer,
  Value<bool> optional,
  Value<String?> habitId,
  Value<double> sortOrder,
  Value<int> rowid,
});

class $$RoutineStepRowsTableFilterComposer extends Composer<_$AppDatabase, $RoutineStepRowsTable> {
  $$RoutineStepRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get routineId => $composableBuilder(column: $table.routineId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get durationSec => $composableBuilder(column: $table.durationSec, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get shortSec => $composableBuilder(column: $table.shortSec, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hasTimer => $composableBuilder(column: $table.hasTimer, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get optional => $composableBuilder(column: $table.optional, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get habitId => $composableBuilder(column: $table.habitId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$RoutineStepRowsTableOrderingComposer extends Composer<_$AppDatabase, $RoutineStepRowsTable> {
  $$RoutineStepRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get routineId => $composableBuilder(column: $table.routineId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get durationSec => $composableBuilder(column: $table.durationSec, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get shortSec => $composableBuilder(column: $table.shortSec, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hasTimer => $composableBuilder(column: $table.hasTimer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get optional => $composableBuilder(column: $table.optional, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get habitId => $composableBuilder(column: $table.habitId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$RoutineStepRowsTableAnnotationComposer extends Composer<_$AppDatabase, $RoutineStepRowsTable> {
  $$RoutineStepRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get routineId => $composableBuilder(column: $table.routineId, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get durationSec => $composableBuilder(column: $table.durationSec, builder: (column) => column);

  GeneratedColumn<int> get shortSec => $composableBuilder(column: $table.shortSec, builder: (column) => column);

  GeneratedColumn<bool> get hasTimer => $composableBuilder(column: $table.hasTimer, builder: (column) => column);

  GeneratedColumn<bool> get optional => $composableBuilder(column: $table.optional, builder: (column) => column);

  GeneratedColumn<String> get habitId => $composableBuilder(column: $table.habitId, builder: (column) => column);

  GeneratedColumn<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$RoutineStepRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineStepRowsTable,
          RoutineStep,
          $$RoutineStepRowsTableFilterComposer,
          $$RoutineStepRowsTableOrderingComposer,
          $$RoutineStepRowsTableAnnotationComposer,
          $$RoutineStepRowsTableCreateCompanionBuilder,
          $$RoutineStepRowsTableUpdateCompanionBuilder,
          (RoutineStep, BaseReferences<_$AppDatabase, $RoutineStepRowsTable, RoutineStep>),
          RoutineStep,
          PrefetchHooks Function()
        > {
  $$RoutineStepRowsTableTableManager(_$AppDatabase db, $RoutineStepRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RoutineStepRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RoutineStepRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RoutineStepRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> durationSec = const Value.absent(),
                Value<int?> shortSec = const Value.absent(),
                Value<bool> hasTimer = const Value.absent(),
                Value<bool> optional = const Value.absent(),
                Value<String?> habitId = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineStepRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                routineId: routineId,
                title: title,
                durationSec: durationSec,
                shortSec: shortSec,
                hasTimer: hasTimer,
                optional: optional,
                habitId: habitId,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String routineId,
                required String title,
                required int durationSec,
                Value<int?> shortSec = const Value.absent(),
                required bool hasTimer,
                required bool optional,
                Value<String?> habitId = const Value.absent(),
                required double sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => RoutineStepRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                routineId: routineId,
                title: title,
                durationSec: durationSec,
                shortSec: shortSec,
                hasTimer: hasTimer,
                optional: optional,
                habitId: habitId,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutineStepRowsTable, RoutineStep>(table),
                  BaseReferences<_$AppDatabase, $RoutineStepRowsTable, RoutineStep>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoutineStepRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineStepRowsTable,
      RoutineStep,
      $$RoutineStepRowsTableFilterComposer,
      $$RoutineStepRowsTableOrderingComposer,
      $$RoutineStepRowsTableAnnotationComposer,
      $$RoutineStepRowsTableCreateCompanionBuilder,
      $$RoutineStepRowsTableUpdateCompanionBuilder,
      (RoutineStep, BaseReferences<_$AppDatabase, $RoutineStepRowsTable, RoutineStep>),
      RoutineStep,
      PrefetchHooks Function()
    >;
typedef $$RoutineRunRowsTableCreateCompanionBuilder = RoutineRunRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String routineId,
  required String logicalDay,
  required RunVersion version,
  required RunStatus status,
  required int startedAt,
  Value<int?> endedAt,
  required int stepIndex,
  required int stepStartedAt,
  required int stepExtraSec,
  Value<int?> pausedAt,
  required int pausedMs,
  required List<String> doneSteps,
  required List<String> skippedSteps,
  Value<int> rowid,
});
typedef $$RoutineRunRowsTableUpdateCompanionBuilder = RoutineRunRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> routineId,
  Value<String> logicalDay,
  Value<RunVersion> version,
  Value<RunStatus> status,
  Value<int> startedAt,
  Value<int?> endedAt,
  Value<int> stepIndex,
  Value<int> stepStartedAt,
  Value<int> stepExtraSec,
  Value<int?> pausedAt,
  Value<int> pausedMs,
  Value<List<String>> doneSteps,
  Value<List<String>> skippedSteps,
  Value<int> rowid,
});

class $$RoutineRunRowsTableFilterComposer extends Composer<_$AppDatabase, $RoutineRunRowsTable> {
  $$RoutineRunRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get routineId => $composableBuilder(column: $table.routineId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<RunVersion, RunVersion, String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<RunStatus, RunStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stepIndex => $composableBuilder(column: $table.stepIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stepStartedAt => $composableBuilder(column: $table.stepStartedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stepExtraSec => $composableBuilder(column: $table.stepExtraSec, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pausedAt => $composableBuilder(column: $table.pausedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pausedMs => $composableBuilder(column: $table.pausedMs, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get doneSteps =>
      $composableBuilder(column: $table.doneSteps, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get skippedSteps =>
      $composableBuilder(column: $table.skippedSteps, builder: (column) => ColumnWithTypeConverterFilters(column));
}

class $$RoutineRunRowsTableOrderingComposer extends Composer<_$AppDatabase, $RoutineRunRowsTable> {
  $$RoutineRunRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get routineId => $composableBuilder(column: $table.routineId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get version => $composableBuilder(column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stepIndex => $composableBuilder(column: $table.stepIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stepStartedAt => $composableBuilder(column: $table.stepStartedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stepExtraSec => $composableBuilder(column: $table.stepExtraSec, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pausedAt => $composableBuilder(column: $table.pausedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pausedMs => $composableBuilder(column: $table.pausedMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get doneSteps => $composableBuilder(column: $table.doneSteps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get skippedSteps => $composableBuilder(column: $table.skippedSteps, builder: (column) => ColumnOrderings(column));
}

class $$RoutineRunRowsTableAnnotationComposer extends Composer<_$AppDatabase, $RoutineRunRowsTable> {
  $$RoutineRunRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get routineId => $composableBuilder(column: $table.routineId, builder: (column) => column);

  GeneratedColumn<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RunVersion, String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RunStatus, String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get stepIndex => $composableBuilder(column: $table.stepIndex, builder: (column) => column);

  GeneratedColumn<int> get stepStartedAt => $composableBuilder(column: $table.stepStartedAt, builder: (column) => column);

  GeneratedColumn<int> get stepExtraSec => $composableBuilder(column: $table.stepExtraSec, builder: (column) => column);

  GeneratedColumn<int> get pausedAt => $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  GeneratedColumn<int> get pausedMs => $composableBuilder(column: $table.pausedMs, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get doneSteps =>
      $composableBuilder(column: $table.doneSteps, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get skippedSteps =>
      $composableBuilder(column: $table.skippedSteps, builder: (column) => column);
}

class $$RoutineRunRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineRunRowsTable,
          RoutineRun,
          $$RoutineRunRowsTableFilterComposer,
          $$RoutineRunRowsTableOrderingComposer,
          $$RoutineRunRowsTableAnnotationComposer,
          $$RoutineRunRowsTableCreateCompanionBuilder,
          $$RoutineRunRowsTableUpdateCompanionBuilder,
          (RoutineRun, BaseReferences<_$AppDatabase, $RoutineRunRowsTable, RoutineRun>),
          RoutineRun,
          PrefetchHooks Function()
        > {
  $$RoutineRunRowsTableTableManager(_$AppDatabase db, $RoutineRunRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RoutineRunRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RoutineRunRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RoutineRunRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<String> logicalDay = const Value.absent(),
                Value<RunVersion> version = const Value.absent(),
                Value<RunStatus> status = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> endedAt = const Value.absent(),
                Value<int> stepIndex = const Value.absent(),
                Value<int> stepStartedAt = const Value.absent(),
                Value<int> stepExtraSec = const Value.absent(),
                Value<int?> pausedAt = const Value.absent(),
                Value<int> pausedMs = const Value.absent(),
                Value<List<String>> doneSteps = const Value.absent(),
                Value<List<String>> skippedSteps = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineRunRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                routineId: routineId,
                logicalDay: logicalDay,
                version: version,
                status: status,
                startedAt: startedAt,
                endedAt: endedAt,
                stepIndex: stepIndex,
                stepStartedAt: stepStartedAt,
                stepExtraSec: stepExtraSec,
                pausedAt: pausedAt,
                pausedMs: pausedMs,
                doneSteps: doneSteps,
                skippedSteps: skippedSteps,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String routineId,
                required String logicalDay,
                required RunVersion version,
                required RunStatus status,
                required int startedAt,
                Value<int?> endedAt = const Value.absent(),
                required int stepIndex,
                required int stepStartedAt,
                required int stepExtraSec,
                Value<int?> pausedAt = const Value.absent(),
                required int pausedMs,
                required List<String> doneSteps,
                required List<String> skippedSteps,
                Value<int> rowid = const Value.absent(),
              }) => RoutineRunRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                routineId: routineId,
                logicalDay: logicalDay,
                version: version,
                status: status,
                startedAt: startedAt,
                endedAt: endedAt,
                stepIndex: stepIndex,
                stepStartedAt: stepStartedAt,
                stepExtraSec: stepExtraSec,
                pausedAt: pausedAt,
                pausedMs: pausedMs,
                doneSteps: doneSteps,
                skippedSteps: skippedSteps,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutineRunRowsTable, RoutineRun>(table),
                  BaseReferences<_$AppDatabase, $RoutineRunRowsTable, RoutineRun>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoutineRunRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineRunRowsTable,
      RoutineRun,
      $$RoutineRunRowsTableFilterComposer,
      $$RoutineRunRowsTableOrderingComposer,
      $$RoutineRunRowsTableAnnotationComposer,
      $$RoutineRunRowsTableCreateCompanionBuilder,
      $$RoutineRunRowsTableUpdateCompanionBuilder,
      (RoutineRun, BaseReferences<_$AppDatabase, $RoutineRunRowsTable, RoutineRun>),
      RoutineRun,
      PrefetchHooks Function()
    >;
typedef $$SleepPlanRowsTableCreateCompanionBuilder = SleepPlanRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required int wakeMin,
  required int freeWakeMin,
  required List<int> freeDays,
  required int targetMin,
  required int windDownMin,
  required bool alarmOn,
  required WakeCheck wakeCheck,
  Value<int?> shiftFromMin,
  Value<int?> shiftToMin,
  Value<String?> shiftStartDay,
  required int shiftHeldDays,
  Value<int> rowid,
});
typedef $$SleepPlanRowsTableUpdateCompanionBuilder = SleepPlanRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<int> wakeMin,
  Value<int> freeWakeMin,
  Value<List<int>> freeDays,
  Value<int> targetMin,
  Value<int> windDownMin,
  Value<bool> alarmOn,
  Value<WakeCheck> wakeCheck,
  Value<int?> shiftFromMin,
  Value<int?> shiftToMin,
  Value<String?> shiftStartDay,
  Value<int> shiftHeldDays,
  Value<int> rowid,
});

class $$SleepPlanRowsTableFilterComposer extends Composer<_$AppDatabase, $SleepPlanRowsTable> {
  $$SleepPlanRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wakeMin => $composableBuilder(column: $table.wakeMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get freeWakeMin => $composableBuilder(column: $table.freeWakeMin, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<int>, List<int>, String> get freeDays =>
      $composableBuilder(column: $table.freeDays, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get targetMin => $composableBuilder(column: $table.targetMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get windDownMin => $composableBuilder(column: $table.windDownMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get alarmOn => $composableBuilder(column: $table.alarmOn, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<WakeCheck, WakeCheck, String> get wakeCheck =>
      $composableBuilder(column: $table.wakeCheck, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get shiftFromMin => $composableBuilder(column: $table.shiftFromMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get shiftToMin => $composableBuilder(column: $table.shiftToMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get shiftStartDay => $composableBuilder(column: $table.shiftStartDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get shiftHeldDays => $composableBuilder(column: $table.shiftHeldDays, builder: (column) => ColumnFilters(column));
}

class $$SleepPlanRowsTableOrderingComposer extends Composer<_$AppDatabase, $SleepPlanRowsTable> {
  $$SleepPlanRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wakeMin => $composableBuilder(column: $table.wakeMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get freeWakeMin => $composableBuilder(column: $table.freeWakeMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get freeDays => $composableBuilder(column: $table.freeDays, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get targetMin => $composableBuilder(column: $table.targetMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get windDownMin => $composableBuilder(column: $table.windDownMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get alarmOn => $composableBuilder(column: $table.alarmOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get wakeCheck => $composableBuilder(column: $table.wakeCheck, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get shiftFromMin => $composableBuilder(column: $table.shiftFromMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get shiftToMin => $composableBuilder(column: $table.shiftToMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get shiftStartDay =>
      $composableBuilder(column: $table.shiftStartDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get shiftHeldDays => $composableBuilder(column: $table.shiftHeldDays, builder: (column) => ColumnOrderings(column));
}

class $$SleepPlanRowsTableAnnotationComposer extends Composer<_$AppDatabase, $SleepPlanRowsTable> {
  $$SleepPlanRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get wakeMin => $composableBuilder(column: $table.wakeMin, builder: (column) => column);

  GeneratedColumn<int> get freeWakeMin => $composableBuilder(column: $table.freeWakeMin, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get freeDays =>
      $composableBuilder(column: $table.freeDays, builder: (column) => column);

  GeneratedColumn<int> get targetMin => $composableBuilder(column: $table.targetMin, builder: (column) => column);

  GeneratedColumn<int> get windDownMin => $composableBuilder(column: $table.windDownMin, builder: (column) => column);

  GeneratedColumn<bool> get alarmOn => $composableBuilder(column: $table.alarmOn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<WakeCheck, String> get wakeCheck =>
      $composableBuilder(column: $table.wakeCheck, builder: (column) => column);

  GeneratedColumn<int> get shiftFromMin => $composableBuilder(column: $table.shiftFromMin, builder: (column) => column);

  GeneratedColumn<int> get shiftToMin => $composableBuilder(column: $table.shiftToMin, builder: (column) => column);

  GeneratedColumn<String> get shiftStartDay => $composableBuilder(column: $table.shiftStartDay, builder: (column) => column);

  GeneratedColumn<int> get shiftHeldDays => $composableBuilder(column: $table.shiftHeldDays, builder: (column) => column);
}

class $$SleepPlanRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SleepPlanRowsTable,
          SleepPlan,
          $$SleepPlanRowsTableFilterComposer,
          $$SleepPlanRowsTableOrderingComposer,
          $$SleepPlanRowsTableAnnotationComposer,
          $$SleepPlanRowsTableCreateCompanionBuilder,
          $$SleepPlanRowsTableUpdateCompanionBuilder,
          (SleepPlan, BaseReferences<_$AppDatabase, $SleepPlanRowsTable, SleepPlan>),
          SleepPlan,
          PrefetchHooks Function()
        > {
  $$SleepPlanRowsTableTableManager(_$AppDatabase db, $SleepPlanRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SleepPlanRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SleepPlanRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SleepPlanRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> wakeMin = const Value.absent(),
                Value<int> freeWakeMin = const Value.absent(),
                Value<List<int>> freeDays = const Value.absent(),
                Value<int> targetMin = const Value.absent(),
                Value<int> windDownMin = const Value.absent(),
                Value<bool> alarmOn = const Value.absent(),
                Value<WakeCheck> wakeCheck = const Value.absent(),
                Value<int?> shiftFromMin = const Value.absent(),
                Value<int?> shiftToMin = const Value.absent(),
                Value<String?> shiftStartDay = const Value.absent(),
                Value<int> shiftHeldDays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SleepPlanRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                wakeMin: wakeMin,
                freeWakeMin: freeWakeMin,
                freeDays: freeDays,
                targetMin: targetMin,
                windDownMin: windDownMin,
                alarmOn: alarmOn,
                wakeCheck: wakeCheck,
                shiftFromMin: shiftFromMin,
                shiftToMin: shiftToMin,
                shiftStartDay: shiftStartDay,
                shiftHeldDays: shiftHeldDays,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required int wakeMin,
                required int freeWakeMin,
                required List<int> freeDays,
                required int targetMin,
                required int windDownMin,
                required bool alarmOn,
                required WakeCheck wakeCheck,
                Value<int?> shiftFromMin = const Value.absent(),
                Value<int?> shiftToMin = const Value.absent(),
                Value<String?> shiftStartDay = const Value.absent(),
                required int shiftHeldDays,
                Value<int> rowid = const Value.absent(),
              }) => SleepPlanRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                wakeMin: wakeMin,
                freeWakeMin: freeWakeMin,
                freeDays: freeDays,
                targetMin: targetMin,
                windDownMin: windDownMin,
                alarmOn: alarmOn,
                wakeCheck: wakeCheck,
                shiftFromMin: shiftFromMin,
                shiftToMin: shiftToMin,
                shiftStartDay: shiftStartDay,
                shiftHeldDays: shiftHeldDays,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SleepPlanRowsTable, SleepPlan>(table),
                  BaseReferences<_$AppDatabase, $SleepPlanRowsTable, SleepPlan>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SleepPlanRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SleepPlanRowsTable,
      SleepPlan,
      $$SleepPlanRowsTableFilterComposer,
      $$SleepPlanRowsTableOrderingComposer,
      $$SleepPlanRowsTableAnnotationComposer,
      $$SleepPlanRowsTableCreateCompanionBuilder,
      $$SleepPlanRowsTableUpdateCompanionBuilder,
      (SleepPlan, BaseReferences<_$AppDatabase, $SleepPlanRowsTable, SleepPlan>),
      SleepPlan,
      PrefetchHooks Function()
    >;
typedef $$SleepLogRowsTableCreateCompanionBuilder = SleepLogRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String logicalDay,
  required int bedAt,
  required int wakeAt,
  required int asleepMin,
  required DataSource source,
  Value<String?> externalId,
  Value<int?> quality,
  Value<int> rowid,
});
typedef $$SleepLogRowsTableUpdateCompanionBuilder = SleepLogRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> logicalDay,
  Value<int> bedAt,
  Value<int> wakeAt,
  Value<int> asleepMin,
  Value<DataSource> source,
  Value<String?> externalId,
  Value<int?> quality,
  Value<int> rowid,
});

class $$SleepLogRowsTableFilterComposer extends Composer<_$AppDatabase, $SleepLogRowsTable> {
  $$SleepLogRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get bedAt => $composableBuilder(column: $table.bedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wakeAt => $composableBuilder(column: $table.wakeAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get asleepMin => $composableBuilder(column: $table.asleepMin, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<DataSource, DataSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get externalId => $composableBuilder(column: $table.externalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quality => $composableBuilder(column: $table.quality, builder: (column) => ColumnFilters(column));
}

class $$SleepLogRowsTableOrderingComposer extends Composer<_$AppDatabase, $SleepLogRowsTable> {
  $$SleepLogRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get bedAt => $composableBuilder(column: $table.bedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wakeAt => $composableBuilder(column: $table.wakeAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get asleepMin => $composableBuilder(column: $table.asleepMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get externalId => $composableBuilder(column: $table.externalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quality => $composableBuilder(column: $table.quality, builder: (column) => ColumnOrderings(column));
}

class $$SleepLogRowsTableAnnotationComposer extends Composer<_$AppDatabase, $SleepLogRowsTable> {
  $$SleepLogRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => column);

  GeneratedColumn<int> get bedAt => $composableBuilder(column: $table.bedAt, builder: (column) => column);

  GeneratedColumn<int> get wakeAt => $composableBuilder(column: $table.wakeAt, builder: (column) => column);

  GeneratedColumn<int> get asleepMin => $composableBuilder(column: $table.asleepMin, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DataSource, String> get source => $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get externalId => $composableBuilder(column: $table.externalId, builder: (column) => column);

  GeneratedColumn<int> get quality => $composableBuilder(column: $table.quality, builder: (column) => column);
}

class $$SleepLogRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SleepLogRowsTable,
          SleepLog,
          $$SleepLogRowsTableFilterComposer,
          $$SleepLogRowsTableOrderingComposer,
          $$SleepLogRowsTableAnnotationComposer,
          $$SleepLogRowsTableCreateCompanionBuilder,
          $$SleepLogRowsTableUpdateCompanionBuilder,
          (SleepLog, BaseReferences<_$AppDatabase, $SleepLogRowsTable, SleepLog>),
          SleepLog,
          PrefetchHooks Function()
        > {
  $$SleepLogRowsTableTableManager(_$AppDatabase db, $SleepLogRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SleepLogRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SleepLogRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SleepLogRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> logicalDay = const Value.absent(),
                Value<int> bedAt = const Value.absent(),
                Value<int> wakeAt = const Value.absent(),
                Value<int> asleepMin = const Value.absent(),
                Value<DataSource> source = const Value.absent(),
                Value<String?> externalId = const Value.absent(),
                Value<int?> quality = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SleepLogRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                logicalDay: logicalDay,
                bedAt: bedAt,
                wakeAt: wakeAt,
                asleepMin: asleepMin,
                source: source,
                externalId: externalId,
                quality: quality,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String logicalDay,
                required int bedAt,
                required int wakeAt,
                required int asleepMin,
                required DataSource source,
                Value<String?> externalId = const Value.absent(),
                Value<int?> quality = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SleepLogRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                logicalDay: logicalDay,
                bedAt: bedAt,
                wakeAt: wakeAt,
                asleepMin: asleepMin,
                source: source,
                externalId: externalId,
                quality: quality,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SleepLogRowsTable, SleepLog>(table),
                  BaseReferences<_$AppDatabase, $SleepLogRowsTable, SleepLog>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SleepLogRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SleepLogRowsTable,
      SleepLog,
      $$SleepLogRowsTableFilterComposer,
      $$SleepLogRowsTableOrderingComposer,
      $$SleepLogRowsTableAnnotationComposer,
      $$SleepLogRowsTableCreateCompanionBuilder,
      $$SleepLogRowsTableUpdateCompanionBuilder,
      (SleepLog, BaseReferences<_$AppDatabase, $SleepLogRowsTable, SleepLog>),
      SleepLog,
      PrefetchHooks Function()
    >;
typedef $$FocusSessionRowsTableCreateCompanionBuilder = FocusSessionRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String logicalDay,
  Value<String?> taskId,
  Value<String?> bookId,
  Value<String?> projectId,
  required bool countUp,
  required int plannedMin,
  required int breakMin,
  required String intention,
  required bool deep,
  required RunStatus status,
  required int startedAt,
  Value<int?> endedAt,
  Value<int?> pausedAt,
  required int pausedMs,
  required int focusedMin,
  Value<FocusOutcome?> outcome,
  required int distractions,
  Value<int> rowid,
});
typedef $$FocusSessionRowsTableUpdateCompanionBuilder = FocusSessionRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> logicalDay,
  Value<String?> taskId,
  Value<String?> bookId,
  Value<String?> projectId,
  Value<bool> countUp,
  Value<int> plannedMin,
  Value<int> breakMin,
  Value<String> intention,
  Value<bool> deep,
  Value<RunStatus> status,
  Value<int> startedAt,
  Value<int?> endedAt,
  Value<int?> pausedAt,
  Value<int> pausedMs,
  Value<int> focusedMin,
  Value<FocusOutcome?> outcome,
  Value<int> distractions,
  Value<int> rowid,
});

class $$FocusSessionRowsTableFilterComposer extends Composer<_$AppDatabase, $FocusSessionRowsTable> {
  $$FocusSessionRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taskId => $composableBuilder(column: $table.taskId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bookId => $composableBuilder(column: $table.bookId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get projectId => $composableBuilder(column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get countUp => $composableBuilder(column: $table.countUp, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get plannedMin => $composableBuilder(column: $table.plannedMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get breakMin => $composableBuilder(column: $table.breakMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get intention => $composableBuilder(column: $table.intention, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deep => $composableBuilder(column: $table.deep, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<RunStatus, RunStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pausedAt => $composableBuilder(column: $table.pausedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pausedMs => $composableBuilder(column: $table.pausedMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get focusedMin => $composableBuilder(column: $table.focusedMin, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<FocusOutcome?, FocusOutcome, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get distractions => $composableBuilder(column: $table.distractions, builder: (column) => ColumnFilters(column));
}

class $$FocusSessionRowsTableOrderingComposer extends Composer<_$AppDatabase, $FocusSessionRowsTable> {
  $$FocusSessionRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taskId => $composableBuilder(column: $table.taskId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bookId => $composableBuilder(column: $table.bookId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get projectId => $composableBuilder(column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get countUp => $composableBuilder(column: $table.countUp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get plannedMin => $composableBuilder(column: $table.plannedMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get breakMin => $composableBuilder(column: $table.breakMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get intention => $composableBuilder(column: $table.intention, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deep => $composableBuilder(column: $table.deep, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pausedAt => $composableBuilder(column: $table.pausedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pausedMs => $composableBuilder(column: $table.pausedMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get focusedMin => $composableBuilder(column: $table.focusedMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get outcome => $composableBuilder(column: $table.outcome, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get distractions => $composableBuilder(column: $table.distractions, builder: (column) => ColumnOrderings(column));
}

class $$FocusSessionRowsTableAnnotationComposer extends Composer<_$AppDatabase, $FocusSessionRowsTable> {
  $$FocusSessionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => column);

  GeneratedColumn<String> get taskId => $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get bookId => $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get projectId => $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<bool> get countUp => $composableBuilder(column: $table.countUp, builder: (column) => column);

  GeneratedColumn<int> get plannedMin => $composableBuilder(column: $table.plannedMin, builder: (column) => column);

  GeneratedColumn<int> get breakMin => $composableBuilder(column: $table.breakMin, builder: (column) => column);

  GeneratedColumn<String> get intention => $composableBuilder(column: $table.intention, builder: (column) => column);

  GeneratedColumn<bool> get deep => $composableBuilder(column: $table.deep, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RunStatus, String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get pausedAt => $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  GeneratedColumn<int> get pausedMs => $composableBuilder(column: $table.pausedMs, builder: (column) => column);

  GeneratedColumn<int> get focusedMin => $composableBuilder(column: $table.focusedMin, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FocusOutcome?, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<int> get distractions => $composableBuilder(column: $table.distractions, builder: (column) => column);
}

class $$FocusSessionRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FocusSessionRowsTable,
          FocusSession,
          $$FocusSessionRowsTableFilterComposer,
          $$FocusSessionRowsTableOrderingComposer,
          $$FocusSessionRowsTableAnnotationComposer,
          $$FocusSessionRowsTableCreateCompanionBuilder,
          $$FocusSessionRowsTableUpdateCompanionBuilder,
          (FocusSession, BaseReferences<_$AppDatabase, $FocusSessionRowsTable, FocusSession>),
          FocusSession,
          PrefetchHooks Function()
        > {
  $$FocusSessionRowsTableTableManager(_$AppDatabase db, $FocusSessionRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$FocusSessionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$FocusSessionRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$FocusSessionRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> logicalDay = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<String?> bookId = const Value.absent(),
                Value<String?> projectId = const Value.absent(),
                Value<bool> countUp = const Value.absent(),
                Value<int> plannedMin = const Value.absent(),
                Value<int> breakMin = const Value.absent(),
                Value<String> intention = const Value.absent(),
                Value<bool> deep = const Value.absent(),
                Value<RunStatus> status = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> endedAt = const Value.absent(),
                Value<int?> pausedAt = const Value.absent(),
                Value<int> pausedMs = const Value.absent(),
                Value<int> focusedMin = const Value.absent(),
                Value<FocusOutcome?> outcome = const Value.absent(),
                Value<int> distractions = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FocusSessionRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                logicalDay: logicalDay,
                taskId: taskId,
                bookId: bookId,
                projectId: projectId,
                countUp: countUp,
                plannedMin: plannedMin,
                breakMin: breakMin,
                intention: intention,
                deep: deep,
                status: status,
                startedAt: startedAt,
                endedAt: endedAt,
                pausedAt: pausedAt,
                pausedMs: pausedMs,
                focusedMin: focusedMin,
                outcome: outcome,
                distractions: distractions,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String logicalDay,
                Value<String?> taskId = const Value.absent(),
                Value<String?> bookId = const Value.absent(),
                Value<String?> projectId = const Value.absent(),
                required bool countUp,
                required int plannedMin,
                required int breakMin,
                required String intention,
                required bool deep,
                required RunStatus status,
                required int startedAt,
                Value<int?> endedAt = const Value.absent(),
                Value<int?> pausedAt = const Value.absent(),
                required int pausedMs,
                required int focusedMin,
                Value<FocusOutcome?> outcome = const Value.absent(),
                required int distractions,
                Value<int> rowid = const Value.absent(),
              }) => FocusSessionRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                logicalDay: logicalDay,
                taskId: taskId,
                bookId: bookId,
                projectId: projectId,
                countUp: countUp,
                plannedMin: plannedMin,
                breakMin: breakMin,
                intention: intention,
                deep: deep,
                status: status,
                startedAt: startedAt,
                endedAt: endedAt,
                pausedAt: pausedAt,
                pausedMs: pausedMs,
                focusedMin: focusedMin,
                outcome: outcome,
                distractions: distractions,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FocusSessionRowsTable, FocusSession>(table),
                  BaseReferences<_$AppDatabase, $FocusSessionRowsTable, FocusSession>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FocusSessionRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FocusSessionRowsTable,
      FocusSession,
      $$FocusSessionRowsTableFilterComposer,
      $$FocusSessionRowsTableOrderingComposer,
      $$FocusSessionRowsTableAnnotationComposer,
      $$FocusSessionRowsTableCreateCompanionBuilder,
      $$FocusSessionRowsTableUpdateCompanionBuilder,
      (FocusSession, BaseReferences<_$AppDatabase, $FocusSessionRowsTable, FocusSession>),
      FocusSession,
      PrefetchHooks Function()
    >;
typedef $$ScreenGroupRowsTableCreateCompanionBuilder = ScreenGroupRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String name,
  required int color,
  Value<int?> limitMin,
  required int goalMin,
  Value<double?> baselineMin,
  required String baselineStart,
  required bool shieldOn,
  required bool hasSelection,
  required double sortOrder,
  Value<int> rowid,
});
typedef $$ScreenGroupRowsTableUpdateCompanionBuilder = ScreenGroupRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> name,
  Value<int> color,
  Value<int?> limitMin,
  Value<int> goalMin,
  Value<double?> baselineMin,
  Value<String> baselineStart,
  Value<bool> shieldOn,
  Value<bool> hasSelection,
  Value<double> sortOrder,
  Value<int> rowid,
});

class $$ScreenGroupRowsTableFilterComposer extends Composer<_$AppDatabase, $ScreenGroupRowsTable> {
  $$ScreenGroupRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get color => $composableBuilder(column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get limitMin => $composableBuilder(column: $table.limitMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get goalMin => $composableBuilder(column: $table.goalMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get baselineMin => $composableBuilder(column: $table.baselineMin, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get baselineStart => $composableBuilder(column: $table.baselineStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get shieldOn => $composableBuilder(column: $table.shieldOn, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hasSelection => $composableBuilder(column: $table.hasSelection, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$ScreenGroupRowsTableOrderingComposer extends Composer<_$AppDatabase, $ScreenGroupRowsTable> {
  $$ScreenGroupRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get color => $composableBuilder(column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get limitMin => $composableBuilder(column: $table.limitMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get goalMin => $composableBuilder(column: $table.goalMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get baselineMin => $composableBuilder(column: $table.baselineMin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get baselineStart =>
      $composableBuilder(column: $table.baselineStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get shieldOn => $composableBuilder(column: $table.shieldOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hasSelection => $composableBuilder(column: $table.hasSelection, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$ScreenGroupRowsTableAnnotationComposer extends Composer<_$AppDatabase, $ScreenGroupRowsTable> {
  $$ScreenGroupRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get color => $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get limitMin => $composableBuilder(column: $table.limitMin, builder: (column) => column);

  GeneratedColumn<int> get goalMin => $composableBuilder(column: $table.goalMin, builder: (column) => column);

  GeneratedColumn<double> get baselineMin => $composableBuilder(column: $table.baselineMin, builder: (column) => column);

  GeneratedColumn<String> get baselineStart => $composableBuilder(column: $table.baselineStart, builder: (column) => column);

  GeneratedColumn<bool> get shieldOn => $composableBuilder(column: $table.shieldOn, builder: (column) => column);

  GeneratedColumn<bool> get hasSelection => $composableBuilder(column: $table.hasSelection, builder: (column) => column);

  GeneratedColumn<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$ScreenGroupRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScreenGroupRowsTable,
          ScreenGroup,
          $$ScreenGroupRowsTableFilterComposer,
          $$ScreenGroupRowsTableOrderingComposer,
          $$ScreenGroupRowsTableAnnotationComposer,
          $$ScreenGroupRowsTableCreateCompanionBuilder,
          $$ScreenGroupRowsTableUpdateCompanionBuilder,
          (ScreenGroup, BaseReferences<_$AppDatabase, $ScreenGroupRowsTable, ScreenGroup>),
          ScreenGroup,
          PrefetchHooks Function()
        > {
  $$ScreenGroupRowsTableTableManager(_$AppDatabase db, $ScreenGroupRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ScreenGroupRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ScreenGroupRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ScreenGroupRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<int?> limitMin = const Value.absent(),
                Value<int> goalMin = const Value.absent(),
                Value<double?> baselineMin = const Value.absent(),
                Value<String> baselineStart = const Value.absent(),
                Value<bool> shieldOn = const Value.absent(),
                Value<bool> hasSelection = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScreenGroupRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                name: name,
                color: color,
                limitMin: limitMin,
                goalMin: goalMin,
                baselineMin: baselineMin,
                baselineStart: baselineStart,
                shieldOn: shieldOn,
                hasSelection: hasSelection,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String name,
                required int color,
                Value<int?> limitMin = const Value.absent(),
                required int goalMin,
                Value<double?> baselineMin = const Value.absent(),
                required String baselineStart,
                required bool shieldOn,
                required bool hasSelection,
                required double sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => ScreenGroupRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                name: name,
                color: color,
                limitMin: limitMin,
                goalMin: goalMin,
                baselineMin: baselineMin,
                baselineStart: baselineStart,
                shieldOn: shieldOn,
                hasSelection: hasSelection,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScreenGroupRowsTable, ScreenGroup>(table),
                  BaseReferences<_$AppDatabase, $ScreenGroupRowsTable, ScreenGroup>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScreenGroupRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScreenGroupRowsTable,
      ScreenGroup,
      $$ScreenGroupRowsTableFilterComposer,
      $$ScreenGroupRowsTableOrderingComposer,
      $$ScreenGroupRowsTableAnnotationComposer,
      $$ScreenGroupRowsTableCreateCompanionBuilder,
      $$ScreenGroupRowsTableUpdateCompanionBuilder,
      (ScreenGroup, BaseReferences<_$AppDatabase, $ScreenGroupRowsTable, ScreenGroup>),
      ScreenGroup,
      PrefetchHooks Function()
    >;
typedef $$ScreenSampleRowsTableCreateCompanionBuilder = ScreenSampleRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String groupId,
  required String logicalDay,
  required int minutes,
  required int at,
  required DataSource source,
  required bool accepted,
  Value<int> rowid,
});
typedef $$ScreenSampleRowsTableUpdateCompanionBuilder = ScreenSampleRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> groupId,
  Value<String> logicalDay,
  Value<int> minutes,
  Value<int> at,
  Value<DataSource> source,
  Value<bool> accepted,
  Value<int> rowid,
});

class $$ScreenSampleRowsTableFilterComposer extends Composer<_$AppDatabase, $ScreenSampleRowsTable> {
  $$ScreenSampleRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupId => $composableBuilder(column: $table.groupId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minutes => $composableBuilder(column: $table.minutes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<DataSource, DataSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get accepted => $composableBuilder(column: $table.accepted, builder: (column) => ColumnFilters(column));
}

class $$ScreenSampleRowsTableOrderingComposer extends Composer<_$AppDatabase, $ScreenSampleRowsTable> {
  $$ScreenSampleRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupId => $composableBuilder(column: $table.groupId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minutes => $composableBuilder(column: $table.minutes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get accepted => $composableBuilder(column: $table.accepted, builder: (column) => ColumnOrderings(column));
}

class $$ScreenSampleRowsTableAnnotationComposer extends Composer<_$AppDatabase, $ScreenSampleRowsTable> {
  $$ScreenSampleRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get groupId => $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => column);

  GeneratedColumn<int> get minutes => $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<int> get at => $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DataSource, String> get source => $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get accepted => $composableBuilder(column: $table.accepted, builder: (column) => column);
}

class $$ScreenSampleRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScreenSampleRowsTable,
          ScreenSample,
          $$ScreenSampleRowsTableFilterComposer,
          $$ScreenSampleRowsTableOrderingComposer,
          $$ScreenSampleRowsTableAnnotationComposer,
          $$ScreenSampleRowsTableCreateCompanionBuilder,
          $$ScreenSampleRowsTableUpdateCompanionBuilder,
          (ScreenSample, BaseReferences<_$AppDatabase, $ScreenSampleRowsTable, ScreenSample>),
          ScreenSample,
          PrefetchHooks Function()
        > {
  $$ScreenSampleRowsTableTableManager(_$AppDatabase db, $ScreenSampleRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ScreenSampleRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ScreenSampleRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ScreenSampleRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> logicalDay = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<DataSource> source = const Value.absent(),
                Value<bool> accepted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScreenSampleRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                groupId: groupId,
                logicalDay: logicalDay,
                minutes: minutes,
                at: at,
                source: source,
                accepted: accepted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String groupId,
                required String logicalDay,
                required int minutes,
                required int at,
                required DataSource source,
                required bool accepted,
                Value<int> rowid = const Value.absent(),
              }) => ScreenSampleRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                groupId: groupId,
                logicalDay: logicalDay,
                minutes: minutes,
                at: at,
                source: source,
                accepted: accepted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScreenSampleRowsTable, ScreenSample>(table),
                  BaseReferences<_$AppDatabase, $ScreenSampleRowsTable, ScreenSample>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScreenSampleRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScreenSampleRowsTable,
      ScreenSample,
      $$ScreenSampleRowsTableFilterComposer,
      $$ScreenSampleRowsTableOrderingComposer,
      $$ScreenSampleRowsTableAnnotationComposer,
      $$ScreenSampleRowsTableCreateCompanionBuilder,
      $$ScreenSampleRowsTableUpdateCompanionBuilder,
      (ScreenSample, BaseReferences<_$AppDatabase, $ScreenSampleRowsTable, ScreenSample>),
      ScreenSample,
      PrefetchHooks Function()
    >;
typedef $$ScreenPassRowsTableCreateCompanionBuilder = ScreenPassRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String groupId,
  required String logicalDay,
  required int minutes,
  required String reason,
  required int grantedAt,
  Value<int> rowid,
});
typedef $$ScreenPassRowsTableUpdateCompanionBuilder = ScreenPassRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> groupId,
  Value<String> logicalDay,
  Value<int> minutes,
  Value<String> reason,
  Value<int> grantedAt,
  Value<int> rowid,
});

class $$ScreenPassRowsTableFilterComposer extends Composer<_$AppDatabase, $ScreenPassRowsTable> {
  $$ScreenPassRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupId => $composableBuilder(column: $table.groupId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minutes => $composableBuilder(column: $table.minutes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason => $composableBuilder(column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get grantedAt => $composableBuilder(column: $table.grantedAt, builder: (column) => ColumnFilters(column));
}

class $$ScreenPassRowsTableOrderingComposer extends Composer<_$AppDatabase, $ScreenPassRowsTable> {
  $$ScreenPassRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupId => $composableBuilder(column: $table.groupId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minutes => $composableBuilder(column: $table.minutes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason => $composableBuilder(column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get grantedAt => $composableBuilder(column: $table.grantedAt, builder: (column) => ColumnOrderings(column));
}

class $$ScreenPassRowsTableAnnotationComposer extends Composer<_$AppDatabase, $ScreenPassRowsTable> {
  $$ScreenPassRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get groupId => $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => column);

  GeneratedColumn<int> get minutes => $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<String> get reason => $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get grantedAt => $composableBuilder(column: $table.grantedAt, builder: (column) => column);
}

class $$ScreenPassRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScreenPassRowsTable,
          ScreenPass,
          $$ScreenPassRowsTableFilterComposer,
          $$ScreenPassRowsTableOrderingComposer,
          $$ScreenPassRowsTableAnnotationComposer,
          $$ScreenPassRowsTableCreateCompanionBuilder,
          $$ScreenPassRowsTableUpdateCompanionBuilder,
          (ScreenPass, BaseReferences<_$AppDatabase, $ScreenPassRowsTable, ScreenPass>),
          ScreenPass,
          PrefetchHooks Function()
        > {
  $$ScreenPassRowsTableTableManager(_$AppDatabase db, $ScreenPassRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ScreenPassRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ScreenPassRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ScreenPassRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> logicalDay = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<int> grantedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScreenPassRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                groupId: groupId,
                logicalDay: logicalDay,
                minutes: minutes,
                reason: reason,
                grantedAt: grantedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String groupId,
                required String logicalDay,
                required int minutes,
                required String reason,
                required int grantedAt,
                Value<int> rowid = const Value.absent(),
              }) => ScreenPassRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                groupId: groupId,
                logicalDay: logicalDay,
                minutes: minutes,
                reason: reason,
                grantedAt: grantedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScreenPassRowsTable, ScreenPass>(table),
                  BaseReferences<_$AppDatabase, $ScreenPassRowsTable, ScreenPass>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScreenPassRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScreenPassRowsTable,
      ScreenPass,
      $$ScreenPassRowsTableFilterComposer,
      $$ScreenPassRowsTableOrderingComposer,
      $$ScreenPassRowsTableAnnotationComposer,
      $$ScreenPassRowsTableCreateCompanionBuilder,
      $$ScreenPassRowsTableUpdateCompanionBuilder,
      (ScreenPass, BaseReferences<_$AppDatabase, $ScreenPassRowsTable, ScreenPass>),
      ScreenPass,
      PrefetchHooks Function()
    >;
typedef $$BookRowsTableCreateCompanionBuilder = BookRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String title,
  required String author,
  required BookStatus status,
  required BookMode mode,
  required int totalPages,
  required double position,
  required int color,
  Value<String?> startedDay,
  Value<String?> finishedDay,
  required double sortOrder,
  Value<int> rowid,
});
typedef $$BookRowsTableUpdateCompanionBuilder = BookRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> title,
  Value<String> author,
  Value<BookStatus> status,
  Value<BookMode> mode,
  Value<int> totalPages,
  Value<double> position,
  Value<int> color,
  Value<String?> startedDay,
  Value<String?> finishedDay,
  Value<double> sortOrder,
  Value<int> rowid,
});

class $$BookRowsTableFilterComposer extends Composer<_$AppDatabase, $BookRowsTable> {
  $$BookRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get author => $composableBuilder(column: $table.author, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<BookStatus, BookStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<BookMode, BookMode, String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get totalPages => $composableBuilder(column: $table.totalPages, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get position => $composableBuilder(column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get color => $composableBuilder(column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startedDay => $composableBuilder(column: $table.startedDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get finishedDay => $composableBuilder(column: $table.finishedDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$BookRowsTableOrderingComposer extends Composer<_$AppDatabase, $BookRowsTable> {
  $$BookRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get author => $composableBuilder(column: $table.author, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mode => $composableBuilder(column: $table.mode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalPages => $composableBuilder(column: $table.totalPages, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get position => $composableBuilder(column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get color => $composableBuilder(column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startedDay => $composableBuilder(column: $table.startedDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get finishedDay => $composableBuilder(column: $table.finishedDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$BookRowsTableAnnotationComposer extends Composer<_$AppDatabase, $BookRowsTable> {
  $$BookRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author => $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BookStatus, String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BookMode, String> get mode => $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get totalPages => $composableBuilder(column: $table.totalPages, builder: (column) => column);

  GeneratedColumn<double> get position => $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get color => $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get startedDay => $composableBuilder(column: $table.startedDay, builder: (column) => column);

  GeneratedColumn<String> get finishedDay => $composableBuilder(column: $table.finishedDay, builder: (column) => column);

  GeneratedColumn<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$BookRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookRowsTable,
          Book,
          $$BookRowsTableFilterComposer,
          $$BookRowsTableOrderingComposer,
          $$BookRowsTableAnnotationComposer,
          $$BookRowsTableCreateCompanionBuilder,
          $$BookRowsTableUpdateCompanionBuilder,
          (Book, BaseReferences<_$AppDatabase, $BookRowsTable, Book>),
          Book,
          PrefetchHooks Function()
        > {
  $$BookRowsTableTableManager(_$AppDatabase db, $BookRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$BookRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$BookRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$BookRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<BookStatus> status = const Value.absent(),
                Value<BookMode> mode = const Value.absent(),
                Value<int> totalPages = const Value.absent(),
                Value<double> position = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<String?> startedDay = const Value.absent(),
                Value<String?> finishedDay = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                title: title,
                author: author,
                status: status,
                mode: mode,
                totalPages: totalPages,
                position: position,
                color: color,
                startedDay: startedDay,
                finishedDay: finishedDay,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String title,
                required String author,
                required BookStatus status,
                required BookMode mode,
                required int totalPages,
                required double position,
                required int color,
                Value<String?> startedDay = const Value.absent(),
                Value<String?> finishedDay = const Value.absent(),
                required double sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => BookRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                title: title,
                author: author,
                status: status,
                mode: mode,
                totalPages: totalPages,
                position: position,
                color: color,
                startedDay: startedDay,
                finishedDay: finishedDay,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$BookRowsTable, Book>(table), BaseReferences<_$AppDatabase, $BookRowsTable, Book>(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookRowsTable,
      Book,
      $$BookRowsTableFilterComposer,
      $$BookRowsTableOrderingComposer,
      $$BookRowsTableAnnotationComposer,
      $$BookRowsTableCreateCompanionBuilder,
      $$BookRowsTableUpdateCompanionBuilder,
      (Book, BaseReferences<_$AppDatabase, $BookRowsTable, Book>),
      Book,
      PrefetchHooks Function()
    >;
typedef $$BookNoteRowsTableCreateCompanionBuilder = BookNoteRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String bookId,
  required BookNoteKind kind,
  required String body,
  Value<double?> position,
  Value<int> rowid,
});
typedef $$BookNoteRowsTableUpdateCompanionBuilder = BookNoteRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> bookId,
  Value<BookNoteKind> kind,
  Value<String> body,
  Value<double?> position,
  Value<int> rowid,
});

class $$BookNoteRowsTableFilterComposer extends Composer<_$AppDatabase, $BookNoteRowsTable> {
  $$BookNoteRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bookId => $composableBuilder(column: $table.bookId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<BookNoteKind, BookNoteKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get position => $composableBuilder(column: $table.position, builder: (column) => ColumnFilters(column));
}

class $$BookNoteRowsTableOrderingComposer extends Composer<_$AppDatabase, $BookNoteRowsTable> {
  $$BookNoteRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bookId => $composableBuilder(column: $table.bookId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get position => $composableBuilder(column: $table.position, builder: (column) => ColumnOrderings(column));
}

class $$BookNoteRowsTableAnnotationComposer extends Composer<_$AppDatabase, $BookNoteRowsTable> {
  $$BookNoteRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get bookId => $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BookNoteKind, String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get body => $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<double> get position => $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$BookNoteRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookNoteRowsTable,
          BookNote,
          $$BookNoteRowsTableFilterComposer,
          $$BookNoteRowsTableOrderingComposer,
          $$BookNoteRowsTableAnnotationComposer,
          $$BookNoteRowsTableCreateCompanionBuilder,
          $$BookNoteRowsTableUpdateCompanionBuilder,
          (BookNote, BaseReferences<_$AppDatabase, $BookNoteRowsTable, BookNote>),
          BookNote,
          PrefetchHooks Function()
        > {
  $$BookNoteRowsTableTableManager(_$AppDatabase db, $BookNoteRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$BookNoteRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$BookNoteRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$BookNoteRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> bookId = const Value.absent(),
                Value<BookNoteKind> kind = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<double?> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookNoteRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                bookId: bookId,
                kind: kind,
                body: body,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String bookId,
                required BookNoteKind kind,
                required String body,
                Value<double?> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookNoteRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                bookId: bookId,
                kind: kind,
                body: body,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookNoteRowsTable, BookNote>(table),
                  BaseReferences<_$AppDatabase, $BookNoteRowsTable, BookNote>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookNoteRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookNoteRowsTable,
      BookNote,
      $$BookNoteRowsTableFilterComposer,
      $$BookNoteRowsTableOrderingComposer,
      $$BookNoteRowsTableAnnotationComposer,
      $$BookNoteRowsTableCreateCompanionBuilder,
      $$BookNoteRowsTableUpdateCompanionBuilder,
      (BookNote, BaseReferences<_$AppDatabase, $BookNoteRowsTable, BookNote>),
      BookNote,
      PrefetchHooks Function()
    >;
typedef $$ReadingSessionRowsTableCreateCompanionBuilder = ReadingSessionRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String bookId,
  required String logicalDay,
  required int startedAt,
  Value<int?> endedAt,
  required int minutes,
  required double fromPosition,
  required double toPosition,
  Value<int> rowid,
});
typedef $$ReadingSessionRowsTableUpdateCompanionBuilder = ReadingSessionRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> bookId,
  Value<String> logicalDay,
  Value<int> startedAt,
  Value<int?> endedAt,
  Value<int> minutes,
  Value<double> fromPosition,
  Value<double> toPosition,
  Value<int> rowid,
});

class $$ReadingSessionRowsTableFilterComposer extends Composer<_$AppDatabase, $ReadingSessionRowsTable> {
  $$ReadingSessionRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bookId => $composableBuilder(column: $table.bookId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minutes => $composableBuilder(column: $table.minutes, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get fromPosition => $composableBuilder(column: $table.fromPosition, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get toPosition => $composableBuilder(column: $table.toPosition, builder: (column) => ColumnFilters(column));
}

class $$ReadingSessionRowsTableOrderingComposer extends Composer<_$AppDatabase, $ReadingSessionRowsTable> {
  $$ReadingSessionRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bookId => $composableBuilder(column: $table.bookId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minutes => $composableBuilder(column: $table.minutes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get fromPosition => $composableBuilder(column: $table.fromPosition, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get toPosition => $composableBuilder(column: $table.toPosition, builder: (column) => ColumnOrderings(column));
}

class $$ReadingSessionRowsTableAnnotationComposer extends Composer<_$AppDatabase, $ReadingSessionRowsTable> {
  $$ReadingSessionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get bookId => $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => column);

  GeneratedColumn<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get minutes => $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<double> get fromPosition => $composableBuilder(column: $table.fromPosition, builder: (column) => column);

  GeneratedColumn<double> get toPosition => $composableBuilder(column: $table.toPosition, builder: (column) => column);
}

class $$ReadingSessionRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingSessionRowsTable,
          ReadingSession,
          $$ReadingSessionRowsTableFilterComposer,
          $$ReadingSessionRowsTableOrderingComposer,
          $$ReadingSessionRowsTableAnnotationComposer,
          $$ReadingSessionRowsTableCreateCompanionBuilder,
          $$ReadingSessionRowsTableUpdateCompanionBuilder,
          (ReadingSession, BaseReferences<_$AppDatabase, $ReadingSessionRowsTable, ReadingSession>),
          ReadingSession,
          PrefetchHooks Function()
        > {
  $$ReadingSessionRowsTableTableManager(_$AppDatabase db, $ReadingSessionRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ReadingSessionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ReadingSessionRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ReadingSessionRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> bookId = const Value.absent(),
                Value<String> logicalDay = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> endedAt = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<double> fromPosition = const Value.absent(),
                Value<double> toPosition = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingSessionRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                bookId: bookId,
                logicalDay: logicalDay,
                startedAt: startedAt,
                endedAt: endedAt,
                minutes: minutes,
                fromPosition: fromPosition,
                toPosition: toPosition,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String bookId,
                required String logicalDay,
                required int startedAt,
                Value<int?> endedAt = const Value.absent(),
                required int minutes,
                required double fromPosition,
                required double toPosition,
                Value<int> rowid = const Value.absent(),
              }) => ReadingSessionRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                bookId: bookId,
                logicalDay: logicalDay,
                startedAt: startedAt,
                endedAt: endedAt,
                minutes: minutes,
                fromPosition: fromPosition,
                toPosition: toPosition,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingSessionRowsTable, ReadingSession>(table),
                  BaseReferences<_$AppDatabase, $ReadingSessionRowsTable, ReadingSession>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingSessionRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingSessionRowsTable,
      ReadingSession,
      $$ReadingSessionRowsTableFilterComposer,
      $$ReadingSessionRowsTableOrderingComposer,
      $$ReadingSessionRowsTableAnnotationComposer,
      $$ReadingSessionRowsTableCreateCompanionBuilder,
      $$ReadingSessionRowsTableUpdateCompanionBuilder,
      (ReadingSession, BaseReferences<_$AppDatabase, $ReadingSessionRowsTable, ReadingSession>),
      ReadingSession,
      PrefetchHooks Function()
    >;
typedef $$WorkoutRowsTableCreateCompanionBuilder = WorkoutRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String logicalDay,
  required String kind,
  required int startedAt,
  required int endedAt,
  required int minutes,
  Value<int?> effort,
  required String notes,
  required DataSource source,
  Value<String?> externalId,
  Value<int> rowid,
});
typedef $$WorkoutRowsTableUpdateCompanionBuilder = WorkoutRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> logicalDay,
  Value<String> kind,
  Value<int> startedAt,
  Value<int> endedAt,
  Value<int> minutes,
  Value<int?> effort,
  Value<String> notes,
  Value<DataSource> source,
  Value<String?> externalId,
  Value<int> rowid,
});

class $$WorkoutRowsTableFilterComposer extends Composer<_$AppDatabase, $WorkoutRowsTable> {
  $$WorkoutRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minutes => $composableBuilder(column: $table.minutes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get effort => $composableBuilder(column: $table.effort, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<DataSource, DataSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get externalId => $composableBuilder(column: $table.externalId, builder: (column) => ColumnFilters(column));
}

class $$WorkoutRowsTableOrderingComposer extends Composer<_$AppDatabase, $WorkoutRowsTable> {
  $$WorkoutRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minutes => $composableBuilder(column: $table.minutes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get effort => $composableBuilder(column: $table.effort, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get externalId => $composableBuilder(column: $table.externalId, builder: (column) => ColumnOrderings(column));
}

class $$WorkoutRowsTableAnnotationComposer extends Composer<_$AppDatabase, $WorkoutRowsTable> {
  $$WorkoutRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get minutes => $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<int> get effort => $composableBuilder(column: $table.effort, builder: (column) => column);

  GeneratedColumn<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DataSource, String> get source => $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get externalId => $composableBuilder(column: $table.externalId, builder: (column) => column);
}

class $$WorkoutRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutRowsTable,
          Workout,
          $$WorkoutRowsTableFilterComposer,
          $$WorkoutRowsTableOrderingComposer,
          $$WorkoutRowsTableAnnotationComposer,
          $$WorkoutRowsTableCreateCompanionBuilder,
          $$WorkoutRowsTableUpdateCompanionBuilder,
          (Workout, BaseReferences<_$AppDatabase, $WorkoutRowsTable, Workout>),
          Workout,
          PrefetchHooks Function()
        > {
  $$WorkoutRowsTableTableManager(_$AppDatabase db, $WorkoutRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$WorkoutRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$WorkoutRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$WorkoutRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> logicalDay = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int> endedAt = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<int?> effort = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<DataSource> source = const Value.absent(),
                Value<String?> externalId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                logicalDay: logicalDay,
                kind: kind,
                startedAt: startedAt,
                endedAt: endedAt,
                minutes: minutes,
                effort: effort,
                notes: notes,
                source: source,
                externalId: externalId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String logicalDay,
                required String kind,
                required int startedAt,
                required int endedAt,
                required int minutes,
                Value<int?> effort = const Value.absent(),
                required String notes,
                required DataSource source,
                Value<String?> externalId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                logicalDay: logicalDay,
                kind: kind,
                startedAt: startedAt,
                endedAt: endedAt,
                minutes: minutes,
                effort: effort,
                notes: notes,
                source: source,
                externalId: externalId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutRowsTable, Workout>(table),
                  BaseReferences<_$AppDatabase, $WorkoutRowsTable, Workout>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkoutRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutRowsTable,
      Workout,
      $$WorkoutRowsTableFilterComposer,
      $$WorkoutRowsTableOrderingComposer,
      $$WorkoutRowsTableAnnotationComposer,
      $$WorkoutRowsTableCreateCompanionBuilder,
      $$WorkoutRowsTableUpdateCompanionBuilder,
      (Workout, BaseReferences<_$AppDatabase, $WorkoutRowsTable, Workout>),
      Workout,
      PrefetchHooks Function()
    >;
typedef $$WorkSessionRowsTableCreateCompanionBuilder = WorkSessionRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String logicalDay,
  Value<String?> projectId,
  required WorkKind kind,
  required int startedAt,
  Value<int?> endedAt,
  required String notes,
  Value<int> rowid,
});
typedef $$WorkSessionRowsTableUpdateCompanionBuilder = WorkSessionRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> logicalDay,
  Value<String?> projectId,
  Value<WorkKind> kind,
  Value<int> startedAt,
  Value<int?> endedAt,
  Value<String> notes,
  Value<int> rowid,
});

class $$WorkSessionRowsTableFilterComposer extends Composer<_$AppDatabase, $WorkSessionRowsTable> {
  $$WorkSessionRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get projectId => $composableBuilder(column: $table.projectId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<WorkKind, WorkKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => ColumnFilters(column));
}

class $$WorkSessionRowsTableOrderingComposer extends Composer<_$AppDatabase, $WorkSessionRowsTable> {
  $$WorkSessionRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get projectId => $composableBuilder(column: $table.projectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => ColumnOrderings(column));
}

class $$WorkSessionRowsTableAnnotationComposer extends Composer<_$AppDatabase, $WorkSessionRowsTable> {
  $$WorkSessionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => column);

  GeneratedColumn<String> get projectId => $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<WorkKind, String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAt => $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$WorkSessionRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkSessionRowsTable,
          WorkSession,
          $$WorkSessionRowsTableFilterComposer,
          $$WorkSessionRowsTableOrderingComposer,
          $$WorkSessionRowsTableAnnotationComposer,
          $$WorkSessionRowsTableCreateCompanionBuilder,
          $$WorkSessionRowsTableUpdateCompanionBuilder,
          (WorkSession, BaseReferences<_$AppDatabase, $WorkSessionRowsTable, WorkSession>),
          WorkSession,
          PrefetchHooks Function()
        > {
  $$WorkSessionRowsTableTableManager(_$AppDatabase db, $WorkSessionRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$WorkSessionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$WorkSessionRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$WorkSessionRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> logicalDay = const Value.absent(),
                Value<String?> projectId = const Value.absent(),
                Value<WorkKind> kind = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> endedAt = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkSessionRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                logicalDay: logicalDay,
                projectId: projectId,
                kind: kind,
                startedAt: startedAt,
                endedAt: endedAt,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String logicalDay,
                Value<String?> projectId = const Value.absent(),
                required WorkKind kind,
                required int startedAt,
                Value<int?> endedAt = const Value.absent(),
                required String notes,
                Value<int> rowid = const Value.absent(),
              }) => WorkSessionRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                logicalDay: logicalDay,
                projectId: projectId,
                kind: kind,
                startedAt: startedAt,
                endedAt: endedAt,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkSessionRowsTable, WorkSession>(table),
                  BaseReferences<_$AppDatabase, $WorkSessionRowsTable, WorkSession>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkSessionRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkSessionRowsTable,
      WorkSession,
      $$WorkSessionRowsTableFilterComposer,
      $$WorkSessionRowsTableOrderingComposer,
      $$WorkSessionRowsTableAnnotationComposer,
      $$WorkSessionRowsTableCreateCompanionBuilder,
      $$WorkSessionRowsTableUpdateCompanionBuilder,
      (WorkSession, BaseReferences<_$AppDatabase, $WorkSessionRowsTable, WorkSession>),
      WorkSession,
      PrefetchHooks Function()
    >;
typedef $$CheckInRowsTableCreateCompanionBuilder = CheckInRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String logicalDay,
  required CheckInKind kind,
  Value<int?> energy,
  required String note,
  Value<String?> nextTaskId,
  Value<int> rowid,
});
typedef $$CheckInRowsTableUpdateCompanionBuilder = CheckInRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> logicalDay,
  Value<CheckInKind> kind,
  Value<int?> energy,
  Value<String> note,
  Value<String?> nextTaskId,
  Value<int> rowid,
});

class $$CheckInRowsTableFilterComposer extends Composer<_$AppDatabase, $CheckInRowsTable> {
  $$CheckInRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<CheckInKind, CheckInKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get energy => $composableBuilder(column: $table.energy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nextTaskId => $composableBuilder(column: $table.nextTaskId, builder: (column) => ColumnFilters(column));
}

class $$CheckInRowsTableOrderingComposer extends Composer<_$AppDatabase, $CheckInRowsTable> {
  $$CheckInRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get energy => $composableBuilder(column: $table.energy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nextTaskId => $composableBuilder(column: $table.nextTaskId, builder: (column) => ColumnOrderings(column));
}

class $$CheckInRowsTableAnnotationComposer extends Composer<_$AppDatabase, $CheckInRowsTable> {
  $$CheckInRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CheckInKind, String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get energy => $composableBuilder(column: $table.energy, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get nextTaskId => $composableBuilder(column: $table.nextTaskId, builder: (column) => column);
}

class $$CheckInRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CheckInRowsTable,
          CheckIn,
          $$CheckInRowsTableFilterComposer,
          $$CheckInRowsTableOrderingComposer,
          $$CheckInRowsTableAnnotationComposer,
          $$CheckInRowsTableCreateCompanionBuilder,
          $$CheckInRowsTableUpdateCompanionBuilder,
          (CheckIn, BaseReferences<_$AppDatabase, $CheckInRowsTable, CheckIn>),
          CheckIn,
          PrefetchHooks Function()
        > {
  $$CheckInRowsTableTableManager(_$AppDatabase db, $CheckInRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CheckInRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CheckInRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CheckInRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> logicalDay = const Value.absent(),
                Value<CheckInKind> kind = const Value.absent(),
                Value<int?> energy = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> nextTaskId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckInRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                logicalDay: logicalDay,
                kind: kind,
                energy: energy,
                note: note,
                nextTaskId: nextTaskId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String logicalDay,
                required CheckInKind kind,
                Value<int?> energy = const Value.absent(),
                required String note,
                Value<String?> nextTaskId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckInRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                logicalDay: logicalDay,
                kind: kind,
                energy: energy,
                note: note,
                nextTaskId: nextTaskId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CheckInRowsTable, CheckIn>(table),
                  BaseReferences<_$AppDatabase, $CheckInRowsTable, CheckIn>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CheckInRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CheckInRowsTable,
      CheckIn,
      $$CheckInRowsTableFilterComposer,
      $$CheckInRowsTableOrderingComposer,
      $$CheckInRowsTableAnnotationComposer,
      $$CheckInRowsTableCreateCompanionBuilder,
      $$CheckInRowsTableUpdateCompanionBuilder,
      (CheckIn, BaseReferences<_$AppDatabase, $CheckInRowsTable, CheckIn>),
      CheckIn,
      PrefetchHooks Function()
    >;
typedef $$ReviewRowsTableCreateCompanionBuilder = ReviewRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String weekStart,
  required String wins,
  required String misses,
  required String change,
  required String nextFocus,
  Value<int?> completedAt,
  Value<int> rowid,
});
typedef $$ReviewRowsTableUpdateCompanionBuilder = ReviewRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> weekStart,
  Value<String> wins,
  Value<String> misses,
  Value<String> change,
  Value<String> nextFocus,
  Value<int?> completedAt,
  Value<int> rowid,
});

class $$ReviewRowsTableFilterComposer extends Composer<_$AppDatabase, $ReviewRowsTable> {
  $$ReviewRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get weekStart => $composableBuilder(column: $table.weekStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get wins => $composableBuilder(column: $table.wins, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get misses => $composableBuilder(column: $table.misses, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get change => $composableBuilder(column: $table.change, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nextFocus => $composableBuilder(column: $table.nextFocus, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get completedAt => $composableBuilder(column: $table.completedAt, builder: (column) => ColumnFilters(column));
}

class $$ReviewRowsTableOrderingComposer extends Composer<_$AppDatabase, $ReviewRowsTable> {
  $$ReviewRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get weekStart => $composableBuilder(column: $table.weekStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get wins => $composableBuilder(column: $table.wins, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get misses => $composableBuilder(column: $table.misses, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get change => $composableBuilder(column: $table.change, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nextFocus => $composableBuilder(column: $table.nextFocus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get completedAt => $composableBuilder(column: $table.completedAt, builder: (column) => ColumnOrderings(column));
}

class $$ReviewRowsTableAnnotationComposer extends Composer<_$AppDatabase, $ReviewRowsTable> {
  $$ReviewRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get weekStart => $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<String> get wins => $composableBuilder(column: $table.wins, builder: (column) => column);

  GeneratedColumn<String> get misses => $composableBuilder(column: $table.misses, builder: (column) => column);

  GeneratedColumn<String> get change => $composableBuilder(column: $table.change, builder: (column) => column);

  GeneratedColumn<String> get nextFocus => $composableBuilder(column: $table.nextFocus, builder: (column) => column);

  GeneratedColumn<int> get completedAt => $composableBuilder(column: $table.completedAt, builder: (column) => column);
}

class $$ReviewRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewRowsTable,
          Review,
          $$ReviewRowsTableFilterComposer,
          $$ReviewRowsTableOrderingComposer,
          $$ReviewRowsTableAnnotationComposer,
          $$ReviewRowsTableCreateCompanionBuilder,
          $$ReviewRowsTableUpdateCompanionBuilder,
          (Review, BaseReferences<_$AppDatabase, $ReviewRowsTable, Review>),
          Review,
          PrefetchHooks Function()
        > {
  $$ReviewRowsTableTableManager(_$AppDatabase db, $ReviewRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ReviewRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ReviewRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ReviewRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> weekStart = const Value.absent(),
                Value<String> wins = const Value.absent(),
                Value<String> misses = const Value.absent(),
                Value<String> change = const Value.absent(),
                Value<String> nextFocus = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                weekStart: weekStart,
                wins: wins,
                misses: misses,
                change: change,
                nextFocus: nextFocus,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String weekStart,
                required String wins,
                required String misses,
                required String change,
                required String nextFocus,
                Value<int?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                weekStart: weekStart,
                wins: wins,
                misses: misses,
                change: change,
                nextFocus: nextFocus,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable<$ReviewRowsTable, Review>(table), BaseReferences<_$AppDatabase, $ReviewRowsTable, Review>(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewRowsTable,
      Review,
      $$ReviewRowsTableFilterComposer,
      $$ReviewRowsTableOrderingComposer,
      $$ReviewRowsTableAnnotationComposer,
      $$ReviewRowsTableCreateCompanionBuilder,
      $$ReviewRowsTableUpdateCompanionBuilder,
      (Review, BaseReferences<_$AppDatabase, $ReviewRowsTable, Review>),
      Review,
      PrefetchHooks Function()
    >;
typedef $$QuestRowsTableCreateCompanionBuilder = QuestRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required QuestKind kind,
  required String template,
  required String periodDay,
  required String endDay,
  required String title,
  Value<Map<String, Object?>?> args,
  required double target,
  required double progress,
  required QuestStatus status,
  required int xp,
  required int coins,
  Value<String?> refId,
  Value<int> rowid,
});
typedef $$QuestRowsTableUpdateCompanionBuilder = QuestRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<QuestKind> kind,
  Value<String> template,
  Value<String> periodDay,
  Value<String> endDay,
  Value<String> title,
  Value<Map<String, Object?>?> args,
  Value<double> target,
  Value<double> progress,
  Value<QuestStatus> status,
  Value<int> xp,
  Value<int> coins,
  Value<String?> refId,
  Value<int> rowid,
});

class $$QuestRowsTableFilterComposer extends Composer<_$AppDatabase, $QuestRowsTable> {
  $$QuestRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<QuestKind, QuestKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get template => $composableBuilder(column: $table.template, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get periodDay => $composableBuilder(column: $table.periodDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get endDay => $composableBuilder(column: $table.endDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Map<String, Object?>?, Map<String, Object>?, String> get args =>
      $composableBuilder(column: $table.args, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<double> get target => $composableBuilder(column: $table.target, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get progress => $composableBuilder(column: $table.progress, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<QuestStatus, QuestStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get xp => $composableBuilder(column: $table.xp, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get coins => $composableBuilder(column: $table.coins, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get refId => $composableBuilder(column: $table.refId, builder: (column) => ColumnFilters(column));
}

class $$QuestRowsTableOrderingComposer extends Composer<_$AppDatabase, $QuestRowsTable> {
  $$QuestRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get template => $composableBuilder(column: $table.template, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get periodDay => $composableBuilder(column: $table.periodDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get endDay => $composableBuilder(column: $table.endDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get args => $composableBuilder(column: $table.args, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get target => $composableBuilder(column: $table.target, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get progress => $composableBuilder(column: $table.progress, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get xp => $composableBuilder(column: $table.xp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get coins => $composableBuilder(column: $table.coins, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get refId => $composableBuilder(column: $table.refId, builder: (column) => ColumnOrderings(column));
}

class $$QuestRowsTableAnnotationComposer extends Composer<_$AppDatabase, $QuestRowsTable> {
  $$QuestRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<QuestKind, String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get template => $composableBuilder(column: $table.template, builder: (column) => column);

  GeneratedColumn<String> get periodDay => $composableBuilder(column: $table.periodDay, builder: (column) => column);

  GeneratedColumn<String> get endDay => $composableBuilder(column: $table.endDay, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>?, String> get args =>
      $composableBuilder(column: $table.args, builder: (column) => column);

  GeneratedColumn<double> get target => $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<double> get progress => $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumnWithTypeConverter<QuestStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get xp => $composableBuilder(column: $table.xp, builder: (column) => column);

  GeneratedColumn<int> get coins => $composableBuilder(column: $table.coins, builder: (column) => column);

  GeneratedColumn<String> get refId => $composableBuilder(column: $table.refId, builder: (column) => column);
}

class $$QuestRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestRowsTable,
          Quest,
          $$QuestRowsTableFilterComposer,
          $$QuestRowsTableOrderingComposer,
          $$QuestRowsTableAnnotationComposer,
          $$QuestRowsTableCreateCompanionBuilder,
          $$QuestRowsTableUpdateCompanionBuilder,
          (Quest, BaseReferences<_$AppDatabase, $QuestRowsTable, Quest>),
          Quest,
          PrefetchHooks Function()
        > {
  $$QuestRowsTableTableManager(_$AppDatabase db, $QuestRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$QuestRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$QuestRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$QuestRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<QuestKind> kind = const Value.absent(),
                Value<String> template = const Value.absent(),
                Value<String> periodDay = const Value.absent(),
                Value<String> endDay = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<Map<String, Object?>?> args = const Value.absent(),
                Value<double> target = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<QuestStatus> status = const Value.absent(),
                Value<int> xp = const Value.absent(),
                Value<int> coins = const Value.absent(),
                Value<String?> refId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                kind: kind,
                template: template,
                periodDay: periodDay,
                endDay: endDay,
                title: title,
                args: args,
                target: target,
                progress: progress,
                status: status,
                xp: xp,
                coins: coins,
                refId: refId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required QuestKind kind,
                required String template,
                required String periodDay,
                required String endDay,
                required String title,
                Value<Map<String, Object?>?> args = const Value.absent(),
                required double target,
                required double progress,
                required QuestStatus status,
                required int xp,
                required int coins,
                Value<String?> refId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                kind: kind,
                template: template,
                periodDay: periodDay,
                endDay: endDay,
                title: title,
                args: args,
                target: target,
                progress: progress,
                status: status,
                xp: xp,
                coins: coins,
                refId: refId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$QuestRowsTable, Quest>(table), BaseReferences<_$AppDatabase, $QuestRowsTable, Quest>(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuestRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestRowsTable,
      Quest,
      $$QuestRowsTableFilterComposer,
      $$QuestRowsTableOrderingComposer,
      $$QuestRowsTableAnnotationComposer,
      $$QuestRowsTableCreateCompanionBuilder,
      $$QuestRowsTableUpdateCompanionBuilder,
      (Quest, BaseReferences<_$AppDatabase, $QuestRowsTable, Quest>),
      Quest,
      PrefetchHooks Function()
    >;
typedef $$StationModuleRowsTableCreateCompanionBuilder = StationModuleRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required ModuleKey key,
  required double points,
  Value<String?> lastActiveDay,
  required int slot,
  required List<String> decorations,
  Value<int> rowid,
});
typedef $$StationModuleRowsTableUpdateCompanionBuilder = StationModuleRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<ModuleKey> key,
  Value<double> points,
  Value<String?> lastActiveDay,
  Value<int> slot,
  Value<List<String>> decorations,
  Value<int> rowid,
});

class $$StationModuleRowsTableFilterComposer extends Composer<_$AppDatabase, $StationModuleRowsTable> {
  $$StationModuleRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<ModuleKey, ModuleKey, String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<double> get points => $composableBuilder(column: $table.points, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastActiveDay => $composableBuilder(column: $table.lastActiveDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get slot => $composableBuilder(column: $table.slot, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get decorations =>
      $composableBuilder(column: $table.decorations, builder: (column) => ColumnWithTypeConverterFilters(column));
}

class $$StationModuleRowsTableOrderingComposer extends Composer<_$AppDatabase, $StationModuleRowsTable> {
  $$StationModuleRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get points => $composableBuilder(column: $table.points, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastActiveDay =>
      $composableBuilder(column: $table.lastActiveDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get slot => $composableBuilder(column: $table.slot, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get decorations => $composableBuilder(column: $table.decorations, builder: (column) => ColumnOrderings(column));
}

class $$StationModuleRowsTableAnnotationComposer extends Composer<_$AppDatabase, $StationModuleRowsTable> {
  $$StationModuleRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ModuleKey, String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<double> get points => $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<String> get lastActiveDay => $composableBuilder(column: $table.lastActiveDay, builder: (column) => column);

  GeneratedColumn<int> get slot => $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get decorations =>
      $composableBuilder(column: $table.decorations, builder: (column) => column);
}

class $$StationModuleRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StationModuleRowsTable,
          StationModule,
          $$StationModuleRowsTableFilterComposer,
          $$StationModuleRowsTableOrderingComposer,
          $$StationModuleRowsTableAnnotationComposer,
          $$StationModuleRowsTableCreateCompanionBuilder,
          $$StationModuleRowsTableUpdateCompanionBuilder,
          (StationModule, BaseReferences<_$AppDatabase, $StationModuleRowsTable, StationModule>),
          StationModule,
          PrefetchHooks Function()
        > {
  $$StationModuleRowsTableTableManager(_$AppDatabase db, $StationModuleRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StationModuleRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StationModuleRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$StationModuleRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<ModuleKey> key = const Value.absent(),
                Value<double> points = const Value.absent(),
                Value<String?> lastActiveDay = const Value.absent(),
                Value<int> slot = const Value.absent(),
                Value<List<String>> decorations = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StationModuleRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                key: key,
                points: points,
                lastActiveDay: lastActiveDay,
                slot: slot,
                decorations: decorations,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required ModuleKey key,
                required double points,
                Value<String?> lastActiveDay = const Value.absent(),
                required int slot,
                required List<String> decorations,
                Value<int> rowid = const Value.absent(),
              }) => StationModuleRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                key: key,
                points: points,
                lastActiveDay: lastActiveDay,
                slot: slot,
                decorations: decorations,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StationModuleRowsTable, StationModule>(table),
                  BaseReferences<_$AppDatabase, $StationModuleRowsTable, StationModule>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StationModuleRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StationModuleRowsTable,
      StationModule,
      $$StationModuleRowsTableFilterComposer,
      $$StationModuleRowsTableOrderingComposer,
      $$StationModuleRowsTableAnnotationComposer,
      $$StationModuleRowsTableCreateCompanionBuilder,
      $$StationModuleRowsTableUpdateCompanionBuilder,
      (StationModule, BaseReferences<_$AppDatabase, $StationModuleRowsTable, StationModule>),
      StationModule,
      PrefetchHooks Function()
    >;
typedef $$ShopItemRowsTableCreateCompanionBuilder = ShopItemRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String key,
  required ShopKind kind,
  required String title,
  required int price,
  required bool owned,
  required bool equipped,
  required bool custom,
  required int timesBought,
  Value<String?> lastBoughtDay,
  Value<int> rowid,
});
typedef $$ShopItemRowsTableUpdateCompanionBuilder = ShopItemRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> key,
  Value<ShopKind> kind,
  Value<String> title,
  Value<int> price,
  Value<bool> owned,
  Value<bool> equipped,
  Value<bool> custom,
  Value<int> timesBought,
  Value<String?> lastBoughtDay,
  Value<int> rowid,
});

class $$ShopItemRowsTableFilterComposer extends Composer<_$AppDatabase, $ShopItemRowsTable> {
  $$ShopItemRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<ShopKind, ShopKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get price => $composableBuilder(column: $table.price, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get owned => $composableBuilder(column: $table.owned, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get equipped => $composableBuilder(column: $table.equipped, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get custom => $composableBuilder(column: $table.custom, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get timesBought => $composableBuilder(column: $table.timesBought, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastBoughtDay => $composableBuilder(column: $table.lastBoughtDay, builder: (column) => ColumnFilters(column));
}

class $$ShopItemRowsTableOrderingComposer extends Composer<_$AppDatabase, $ShopItemRowsTable> {
  $$ShopItemRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get price => $composableBuilder(column: $table.price, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get owned => $composableBuilder(column: $table.owned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get equipped => $composableBuilder(column: $table.equipped, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get custom => $composableBuilder(column: $table.custom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get timesBought => $composableBuilder(column: $table.timesBought, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastBoughtDay =>
      $composableBuilder(column: $table.lastBoughtDay, builder: (column) => ColumnOrderings(column));
}

class $$ShopItemRowsTableAnnotationComposer extends Composer<_$AppDatabase, $ShopItemRowsTable> {
  $$ShopItemRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ShopKind, String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get price => $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<bool> get owned => $composableBuilder(column: $table.owned, builder: (column) => column);

  GeneratedColumn<bool> get equipped => $composableBuilder(column: $table.equipped, builder: (column) => column);

  GeneratedColumn<bool> get custom => $composableBuilder(column: $table.custom, builder: (column) => column);

  GeneratedColumn<int> get timesBought => $composableBuilder(column: $table.timesBought, builder: (column) => column);

  GeneratedColumn<String> get lastBoughtDay => $composableBuilder(column: $table.lastBoughtDay, builder: (column) => column);
}

class $$ShopItemRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShopItemRowsTable,
          ShopItem,
          $$ShopItemRowsTableFilterComposer,
          $$ShopItemRowsTableOrderingComposer,
          $$ShopItemRowsTableAnnotationComposer,
          $$ShopItemRowsTableCreateCompanionBuilder,
          $$ShopItemRowsTableUpdateCompanionBuilder,
          (ShopItem, BaseReferences<_$AppDatabase, $ShopItemRowsTable, ShopItem>),
          ShopItem,
          PrefetchHooks Function()
        > {
  $$ShopItemRowsTableTableManager(_$AppDatabase db, $ShopItemRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ShopItemRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ShopItemRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ShopItemRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<ShopKind> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<bool> owned = const Value.absent(),
                Value<bool> equipped = const Value.absent(),
                Value<bool> custom = const Value.absent(),
                Value<int> timesBought = const Value.absent(),
                Value<String?> lastBoughtDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShopItemRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                key: key,
                kind: kind,
                title: title,
                price: price,
                owned: owned,
                equipped: equipped,
                custom: custom,
                timesBought: timesBought,
                lastBoughtDay: lastBoughtDay,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String key,
                required ShopKind kind,
                required String title,
                required int price,
                required bool owned,
                required bool equipped,
                required bool custom,
                required int timesBought,
                Value<String?> lastBoughtDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShopItemRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                key: key,
                kind: kind,
                title: title,
                price: price,
                owned: owned,
                equipped: equipped,
                custom: custom,
                timesBought: timesBought,
                lastBoughtDay: lastBoughtDay,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShopItemRowsTable, ShopItem>(table),
                  BaseReferences<_$AppDatabase, $ShopItemRowsTable, ShopItem>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ShopItemRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShopItemRowsTable,
      ShopItem,
      $$ShopItemRowsTableFilterComposer,
      $$ShopItemRowsTableOrderingComposer,
      $$ShopItemRowsTableAnnotationComposer,
      $$ShopItemRowsTableCreateCompanionBuilder,
      $$ShopItemRowsTableUpdateCompanionBuilder,
      (ShopItem, BaseReferences<_$AppDatabase, $ShopItemRowsTable, ShopItem>),
      ShopItem,
      PrefetchHooks Function()
    >;
typedef $$AchievementRowsTableCreateCompanionBuilder = AchievementRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String key,
  required String unlockedDay,
  Value<int> rowid,
});
typedef $$AchievementRowsTableUpdateCompanionBuilder = AchievementRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> key,
  Value<String> unlockedDay,
  Value<int> rowid,
});

class $$AchievementRowsTableFilterComposer extends Composer<_$AppDatabase, $AchievementRowsTable> {
  $$AchievementRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unlockedDay => $composableBuilder(column: $table.unlockedDay, builder: (column) => ColumnFilters(column));
}

class $$AchievementRowsTableOrderingComposer extends Composer<_$AppDatabase, $AchievementRowsTable> {
  $$AchievementRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unlockedDay => $composableBuilder(column: $table.unlockedDay, builder: (column) => ColumnOrderings(column));
}

class $$AchievementRowsTableAnnotationComposer extends Composer<_$AppDatabase, $AchievementRowsTable> {
  $$AchievementRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get unlockedDay => $composableBuilder(column: $table.unlockedDay, builder: (column) => column);
}

class $$AchievementRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchievementRowsTable,
          Achievement,
          $$AchievementRowsTableFilterComposer,
          $$AchievementRowsTableOrderingComposer,
          $$AchievementRowsTableAnnotationComposer,
          $$AchievementRowsTableCreateCompanionBuilder,
          $$AchievementRowsTableUpdateCompanionBuilder,
          (Achievement, BaseReferences<_$AppDatabase, $AchievementRowsTable, Achievement>),
          Achievement,
          PrefetchHooks Function()
        > {
  $$AchievementRowsTableTableManager(_$AppDatabase db, $AchievementRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AchievementRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AchievementRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AchievementRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> unlockedDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                key: key,
                unlockedDay: unlockedDay,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String key,
                required String unlockedDay,
                Value<int> rowid = const Value.absent(),
              }) => AchievementRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                key: key,
                unlockedDay: unlockedDay,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AchievementRowsTable, Achievement>(table),
                  BaseReferences<_$AppDatabase, $AchievementRowsTable, Achievement>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AchievementRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchievementRowsTable,
      Achievement,
      $$AchievementRowsTableFilterComposer,
      $$AchievementRowsTableOrderingComposer,
      $$AchievementRowsTableAnnotationComposer,
      $$AchievementRowsTableCreateCompanionBuilder,
      $$AchievementRowsTableUpdateCompanionBuilder,
      (Achievement, BaseReferences<_$AppDatabase, $AchievementRowsTable, Achievement>),
      Achievement,
      PrefetchHooks Function()
    >;
typedef $$DaySummaryRowsTableCreateCompanionBuilder = DaySummaryRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String logicalDay,
  required bool closed,
  required bool qualified,
  required bool shieldUsed,
  required bool lowPower,
  required int commitments,
  required int kept,
  required int streakAfter,
  Value<int> rowid,
});
typedef $$DaySummaryRowsTableUpdateCompanionBuilder = DaySummaryRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> logicalDay,
  Value<bool> closed,
  Value<bool> qualified,
  Value<bool> shieldUsed,
  Value<bool> lowPower,
  Value<int> commitments,
  Value<int> kept,
  Value<int> streakAfter,
  Value<int> rowid,
});

class $$DaySummaryRowsTableFilterComposer extends Composer<_$AppDatabase, $DaySummaryRowsTable> {
  $$DaySummaryRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get closed => $composableBuilder(column: $table.closed, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get qualified => $composableBuilder(column: $table.qualified, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get shieldUsed => $composableBuilder(column: $table.shieldUsed, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get lowPower => $composableBuilder(column: $table.lowPower, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get commitments => $composableBuilder(column: $table.commitments, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get kept => $composableBuilder(column: $table.kept, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get streakAfter => $composableBuilder(column: $table.streakAfter, builder: (column) => ColumnFilters(column));
}

class $$DaySummaryRowsTableOrderingComposer extends Composer<_$AppDatabase, $DaySummaryRowsTable> {
  $$DaySummaryRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get closed => $composableBuilder(column: $table.closed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get qualified => $composableBuilder(column: $table.qualified, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get shieldUsed => $composableBuilder(column: $table.shieldUsed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get lowPower => $composableBuilder(column: $table.lowPower, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get commitments => $composableBuilder(column: $table.commitments, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get kept => $composableBuilder(column: $table.kept, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get streakAfter => $composableBuilder(column: $table.streakAfter, builder: (column) => ColumnOrderings(column));
}

class $$DaySummaryRowsTableAnnotationComposer extends Composer<_$AppDatabase, $DaySummaryRowsTable> {
  $$DaySummaryRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => column);

  GeneratedColumn<bool> get closed => $composableBuilder(column: $table.closed, builder: (column) => column);

  GeneratedColumn<bool> get qualified => $composableBuilder(column: $table.qualified, builder: (column) => column);

  GeneratedColumn<bool> get shieldUsed => $composableBuilder(column: $table.shieldUsed, builder: (column) => column);

  GeneratedColumn<bool> get lowPower => $composableBuilder(column: $table.lowPower, builder: (column) => column);

  GeneratedColumn<int> get commitments => $composableBuilder(column: $table.commitments, builder: (column) => column);

  GeneratedColumn<int> get kept => $composableBuilder(column: $table.kept, builder: (column) => column);

  GeneratedColumn<int> get streakAfter => $composableBuilder(column: $table.streakAfter, builder: (column) => column);
}

class $$DaySummaryRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DaySummaryRowsTable,
          DaySummary,
          $$DaySummaryRowsTableFilterComposer,
          $$DaySummaryRowsTableOrderingComposer,
          $$DaySummaryRowsTableAnnotationComposer,
          $$DaySummaryRowsTableCreateCompanionBuilder,
          $$DaySummaryRowsTableUpdateCompanionBuilder,
          (DaySummary, BaseReferences<_$AppDatabase, $DaySummaryRowsTable, DaySummary>),
          DaySummary,
          PrefetchHooks Function()
        > {
  $$DaySummaryRowsTableTableManager(_$AppDatabase db, $DaySummaryRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$DaySummaryRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$DaySummaryRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$DaySummaryRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> logicalDay = const Value.absent(),
                Value<bool> closed = const Value.absent(),
                Value<bool> qualified = const Value.absent(),
                Value<bool> shieldUsed = const Value.absent(),
                Value<bool> lowPower = const Value.absent(),
                Value<int> commitments = const Value.absent(),
                Value<int> kept = const Value.absent(),
                Value<int> streakAfter = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DaySummaryRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                logicalDay: logicalDay,
                closed: closed,
                qualified: qualified,
                shieldUsed: shieldUsed,
                lowPower: lowPower,
                commitments: commitments,
                kept: kept,
                streakAfter: streakAfter,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String logicalDay,
                required bool closed,
                required bool qualified,
                required bool shieldUsed,
                required bool lowPower,
                required int commitments,
                required int kept,
                required int streakAfter,
                Value<int> rowid = const Value.absent(),
              }) => DaySummaryRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                logicalDay: logicalDay,
                closed: closed,
                qualified: qualified,
                shieldUsed: shieldUsed,
                lowPower: lowPower,
                commitments: commitments,
                kept: kept,
                streakAfter: streakAfter,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DaySummaryRowsTable, DaySummary>(table),
                  BaseReferences<_$AppDatabase, $DaySummaryRowsTable, DaySummary>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DaySummaryRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DaySummaryRowsTable,
      DaySummary,
      $$DaySummaryRowsTableFilterComposer,
      $$DaySummaryRowsTableOrderingComposer,
      $$DaySummaryRowsTableAnnotationComposer,
      $$DaySummaryRowsTableCreateCompanionBuilder,
      $$DaySummaryRowsTableUpdateCompanionBuilder,
      (DaySummary, BaseReferences<_$AppDatabase, $DaySummaryRowsTable, DaySummary>),
      DaySummary,
      PrefetchHooks Function()
    >;
typedef $$SavedViewRowsTableCreateCompanionBuilder = SavedViewRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String name,
  Value<Map<String, Object?>?> config,
  required double sortOrder,
  Value<int> rowid,
});
typedef $$SavedViewRowsTableUpdateCompanionBuilder = SavedViewRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> name,
  Value<Map<String, Object?>?> config,
  Value<double> sortOrder,
  Value<int> rowid,
});

class $$SavedViewRowsTableFilterComposer extends Composer<_$AppDatabase, $SavedViewRowsTable> {
  $$SavedViewRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Map<String, Object?>?, Map<String, Object>?, String> get config =>
      $composableBuilder(column: $table.config, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$SavedViewRowsTableOrderingComposer extends Composer<_$AppDatabase, $SavedViewRowsTable> {
  $$SavedViewRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get config => $composableBuilder(column: $table.config, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$SavedViewRowsTableAnnotationComposer extends Composer<_$AppDatabase, $SavedViewRowsTable> {
  $$SavedViewRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>?, String> get config =>
      $composableBuilder(column: $table.config, builder: (column) => column);

  GeneratedColumn<double> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$SavedViewRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedViewRowsTable,
          SavedView,
          $$SavedViewRowsTableFilterComposer,
          $$SavedViewRowsTableOrderingComposer,
          $$SavedViewRowsTableAnnotationComposer,
          $$SavedViewRowsTableCreateCompanionBuilder,
          $$SavedViewRowsTableUpdateCompanionBuilder,
          (SavedView, BaseReferences<_$AppDatabase, $SavedViewRowsTable, SavedView>),
          SavedView,
          PrefetchHooks Function()
        > {
  $$SavedViewRowsTableTableManager(_$AppDatabase db, $SavedViewRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SavedViewRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SavedViewRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SavedViewRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Map<String, Object?>?> config = const Value.absent(),
                Value<double> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedViewRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                name: name,
                config: config,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String name,
                Value<Map<String, Object?>?> config = const Value.absent(),
                required double sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => SavedViewRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                name: name,
                config: config,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedViewRowsTable, SavedView>(table),
                  BaseReferences<_$AppDatabase, $SavedViewRowsTable, SavedView>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedViewRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedViewRowsTable,
      SavedView,
      $$SavedViewRowsTableFilterComposer,
      $$SavedViewRowsTableOrderingComposer,
      $$SavedViewRowsTableAnnotationComposer,
      $$SavedViewRowsTableCreateCompanionBuilder,
      $$SavedViewRowsTableUpdateCompanionBuilder,
      (SavedView, BaseReferences<_$AppDatabase, $SavedViewRowsTable, SavedView>),
      SavedView,
      PrefetchHooks Function()
    >;
typedef $$RuleRowsTableCreateCompanionBuilder = RuleRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String name,
  required bool enabled,
  required String trigger,
  Value<Map<String, Object?>?> triggerArgs,
  required String action,
  Value<Map<String, Object?>?> actionArgs,
  Value<int?> lastRunAt,
  Value<int> rowid,
});
typedef $$RuleRowsTableUpdateCompanionBuilder = RuleRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> name,
  Value<bool> enabled,
  Value<String> trigger,
  Value<Map<String, Object?>?> triggerArgs,
  Value<String> action,
  Value<Map<String, Object?>?> actionArgs,
  Value<int?> lastRunAt,
  Value<int> rowid,
});

class $$RuleRowsTableFilterComposer extends Composer<_$AppDatabase, $RuleRowsTable> {
  $$RuleRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enabled => $composableBuilder(column: $table.enabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get trigger => $composableBuilder(column: $table.trigger, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Map<String, Object?>?, Map<String, Object>?, String> get triggerArgs =>
      $composableBuilder(column: $table.triggerArgs, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get action => $composableBuilder(column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Map<String, Object?>?, Map<String, Object>?, String> get actionArgs =>
      $composableBuilder(column: $table.actionArgs, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get lastRunAt => $composableBuilder(column: $table.lastRunAt, builder: (column) => ColumnFilters(column));
}

class $$RuleRowsTableOrderingComposer extends Composer<_$AppDatabase, $RuleRowsTable> {
  $$RuleRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enabled => $composableBuilder(column: $table.enabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get trigger => $composableBuilder(column: $table.trigger, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get triggerArgs => $composableBuilder(column: $table.triggerArgs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action => $composableBuilder(column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actionArgs => $composableBuilder(column: $table.actionArgs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastRunAt => $composableBuilder(column: $table.lastRunAt, builder: (column) => ColumnOrderings(column));
}

class $$RuleRowsTableAnnotationComposer extends Composer<_$AppDatabase, $RuleRowsTable> {
  $$RuleRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get enabled => $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get trigger => $composableBuilder(column: $table.trigger, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>?, String> get triggerArgs =>
      $composableBuilder(column: $table.triggerArgs, builder: (column) => column);

  GeneratedColumn<String> get action => $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>?, String> get actionArgs =>
      $composableBuilder(column: $table.actionArgs, builder: (column) => column);

  GeneratedColumn<int> get lastRunAt => $composableBuilder(column: $table.lastRunAt, builder: (column) => column);
}

class $$RuleRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RuleRowsTable,
          Rule,
          $$RuleRowsTableFilterComposer,
          $$RuleRowsTableOrderingComposer,
          $$RuleRowsTableAnnotationComposer,
          $$RuleRowsTableCreateCompanionBuilder,
          $$RuleRowsTableUpdateCompanionBuilder,
          (Rule, BaseReferences<_$AppDatabase, $RuleRowsTable, Rule>),
          Rule,
          PrefetchHooks Function()
        > {
  $$RuleRowsTableTableManager(_$AppDatabase db, $RuleRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RuleRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RuleRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RuleRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> trigger = const Value.absent(),
                Value<Map<String, Object?>?> triggerArgs = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<Map<String, Object?>?> actionArgs = const Value.absent(),
                Value<int?> lastRunAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RuleRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                name: name,
                enabled: enabled,
                trigger: trigger,
                triggerArgs: triggerArgs,
                action: action,
                actionArgs: actionArgs,
                lastRunAt: lastRunAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String name,
                required bool enabled,
                required String trigger,
                Value<Map<String, Object?>?> triggerArgs = const Value.absent(),
                required String action,
                Value<Map<String, Object?>?> actionArgs = const Value.absent(),
                Value<int?> lastRunAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RuleRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                name: name,
                enabled: enabled,
                trigger: trigger,
                triggerArgs: triggerArgs,
                action: action,
                actionArgs: actionArgs,
                lastRunAt: lastRunAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$RuleRowsTable, Rule>(table), BaseReferences<_$AppDatabase, $RuleRowsTable, Rule>(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RuleRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RuleRowsTable,
      Rule,
      $$RuleRowsTableFilterComposer,
      $$RuleRowsTableOrderingComposer,
      $$RuleRowsTableAnnotationComposer,
      $$RuleRowsTableCreateCompanionBuilder,
      $$RuleRowsTableUpdateCompanionBuilder,
      (Rule, BaseReferences<_$AppDatabase, $RuleRowsTable, Rule>),
      Rule,
      PrefetchHooks Function()
    >;
typedef $$RuleRunRowsTableCreateCompanionBuilder = RuleRunRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String ruleId,
  required int at,
  required bool ok,
  required String message,
  Value<int> rowid,
});
typedef $$RuleRunRowsTableUpdateCompanionBuilder = RuleRunRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> ruleId,
  Value<int> at,
  Value<bool> ok,
  Value<String> message,
  Value<int> rowid,
});

class $$RuleRunRowsTableFilterComposer extends Composer<_$AppDatabase, $RuleRunRowsTable> {
  $$RuleRunRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ruleId => $composableBuilder(column: $table.ruleId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get ok => $composableBuilder(column: $table.ok, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get message => $composableBuilder(column: $table.message, builder: (column) => ColumnFilters(column));
}

class $$RuleRunRowsTableOrderingComposer extends Composer<_$AppDatabase, $RuleRunRowsTable> {
  $$RuleRunRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ruleId => $composableBuilder(column: $table.ruleId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get ok => $composableBuilder(column: $table.ok, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get message => $composableBuilder(column: $table.message, builder: (column) => ColumnOrderings(column));
}

class $$RuleRunRowsTableAnnotationComposer extends Composer<_$AppDatabase, $RuleRunRowsTable> {
  $$RuleRunRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get ruleId => $composableBuilder(column: $table.ruleId, builder: (column) => column);

  GeneratedColumn<int> get at => $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<bool> get ok => $composableBuilder(column: $table.ok, builder: (column) => column);

  GeneratedColumn<String> get message => $composableBuilder(column: $table.message, builder: (column) => column);
}

class $$RuleRunRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RuleRunRowsTable,
          RuleRun,
          $$RuleRunRowsTableFilterComposer,
          $$RuleRunRowsTableOrderingComposer,
          $$RuleRunRowsTableAnnotationComposer,
          $$RuleRunRowsTableCreateCompanionBuilder,
          $$RuleRunRowsTableUpdateCompanionBuilder,
          (RuleRun, BaseReferences<_$AppDatabase, $RuleRunRowsTable, RuleRun>),
          RuleRun,
          PrefetchHooks Function()
        > {
  $$RuleRunRowsTableTableManager(_$AppDatabase db, $RuleRunRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RuleRunRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RuleRunRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RuleRunRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> ruleId = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<bool> ok = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RuleRunRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                ruleId: ruleId,
                at: at,
                ok: ok,
                message: message,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String ruleId,
                required int at,
                required bool ok,
                required String message,
                Value<int> rowid = const Value.absent(),
              }) => RuleRunRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                ruleId: ruleId,
                at: at,
                ok: ok,
                message: message,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RuleRunRowsTable, RuleRun>(table),
                  BaseReferences<_$AppDatabase, $RuleRunRowsTable, RuleRun>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RuleRunRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RuleRunRowsTable,
      RuleRun,
      $$RuleRunRowsTableFilterComposer,
      $$RuleRunRowsTableOrderingComposer,
      $$RuleRunRowsTableAnnotationComposer,
      $$RuleRunRowsTableCreateCompanionBuilder,
      $$RuleRunRowsTableUpdateCompanionBuilder,
      (RuleRun, BaseReferences<_$AppDatabase, $RuleRunRowsTable, RuleRun>),
      RuleRun,
      PrefetchHooks Function()
    >;
typedef $$LedgerEntryRowsTableCreateCompanionBuilder = LedgerEntryRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String sourceKey,
  required String baseKey,
  required LedgerKind kind,
  required int amount,
  required String logicalDay,
  required int at,
  required String reason,
  Value<String?> refId,
  Value<String?> reverses,
  Value<int> rowid,
});
typedef $$LedgerEntryRowsTableUpdateCompanionBuilder = LedgerEntryRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> sourceKey,
  Value<String> baseKey,
  Value<LedgerKind> kind,
  Value<int> amount,
  Value<String> logicalDay,
  Value<int> at,
  Value<String> reason,
  Value<String?> refId,
  Value<String?> reverses,
  Value<int> rowid,
});

class $$LedgerEntryRowsTableFilterComposer extends Composer<_$AppDatabase, $LedgerEntryRowsTable> {
  $$LedgerEntryRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceKey => $composableBuilder(column: $table.sourceKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get baseKey => $composableBuilder(column: $table.baseKey, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<LedgerKind, LedgerKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get amount => $composableBuilder(column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason => $composableBuilder(column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get refId => $composableBuilder(column: $table.refId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reverses => $composableBuilder(column: $table.reverses, builder: (column) => ColumnFilters(column));
}

class $$LedgerEntryRowsTableOrderingComposer extends Composer<_$AppDatabase, $LedgerEntryRowsTable> {
  $$LedgerEntryRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceKey => $composableBuilder(column: $table.sourceKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get baseKey => $composableBuilder(column: $table.baseKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amount => $composableBuilder(column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason => $composableBuilder(column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get refId => $composableBuilder(column: $table.refId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reverses => $composableBuilder(column: $table.reverses, builder: (column) => ColumnOrderings(column));
}

class $$LedgerEntryRowsTableAnnotationComposer extends Composer<_$AppDatabase, $LedgerEntryRowsTable> {
  $$LedgerEntryRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get sourceKey => $composableBuilder(column: $table.sourceKey, builder: (column) => column);

  GeneratedColumn<String> get baseKey => $composableBuilder(column: $table.baseKey, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LedgerKind, String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amount => $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get logicalDay => $composableBuilder(column: $table.logicalDay, builder: (column) => column);

  GeneratedColumn<int> get at => $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get reason => $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get refId => $composableBuilder(column: $table.refId, builder: (column) => column);

  GeneratedColumn<String> get reverses => $composableBuilder(column: $table.reverses, builder: (column) => column);
}

class $$LedgerEntryRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LedgerEntryRowsTable,
          LedgerEntry,
          $$LedgerEntryRowsTableFilterComposer,
          $$LedgerEntryRowsTableOrderingComposer,
          $$LedgerEntryRowsTableAnnotationComposer,
          $$LedgerEntryRowsTableCreateCompanionBuilder,
          $$LedgerEntryRowsTableUpdateCompanionBuilder,
          (LedgerEntry, BaseReferences<_$AppDatabase, $LedgerEntryRowsTable, LedgerEntry>),
          LedgerEntry,
          PrefetchHooks Function()
        > {
  $$LedgerEntryRowsTableTableManager(_$AppDatabase db, $LedgerEntryRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$LedgerEntryRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$LedgerEntryRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$LedgerEntryRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> sourceKey = const Value.absent(),
                Value<String> baseKey = const Value.absent(),
                Value<LedgerKind> kind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> logicalDay = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String?> refId = const Value.absent(),
                Value<String?> reverses = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerEntryRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                sourceKey: sourceKey,
                baseKey: baseKey,
                kind: kind,
                amount: amount,
                logicalDay: logicalDay,
                at: at,
                reason: reason,
                refId: refId,
                reverses: reverses,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String sourceKey,
                required String baseKey,
                required LedgerKind kind,
                required int amount,
                required String logicalDay,
                required int at,
                required String reason,
                Value<String?> refId = const Value.absent(),
                Value<String?> reverses = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerEntryRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                sourceKey: sourceKey,
                baseKey: baseKey,
                kind: kind,
                amount: amount,
                logicalDay: logicalDay,
                at: at,
                reason: reason,
                refId: refId,
                reverses: reverses,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LedgerEntryRowsTable, LedgerEntry>(table),
                  BaseReferences<_$AppDatabase, $LedgerEntryRowsTable, LedgerEntry>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LedgerEntryRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LedgerEntryRowsTable,
      LedgerEntry,
      $$LedgerEntryRowsTableFilterComposer,
      $$LedgerEntryRowsTableOrderingComposer,
      $$LedgerEntryRowsTableAnnotationComposer,
      $$LedgerEntryRowsTableCreateCompanionBuilder,
      $$LedgerEntryRowsTableUpdateCompanionBuilder,
      (LedgerEntry, BaseReferences<_$AppDatabase, $LedgerEntryRowsTable, LedgerEntry>),
      LedgerEntry,
      PrefetchHooks Function()
    >;
typedef $$PairedBrowserRowsTableCreateCompanionBuilder = PairedBrowserRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String name,
  required String tokenHash,
  required bool trusted,
  required int lastSeenAt,
  Value<int?> revokedAt,
  Value<int> rowid,
});
typedef $$PairedBrowserRowsTableUpdateCompanionBuilder = PairedBrowserRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> name,
  Value<String> tokenHash,
  Value<bool> trusted,
  Value<int> lastSeenAt,
  Value<int?> revokedAt,
  Value<int> rowid,
});

class $$PairedBrowserRowsTableFilterComposer extends Composer<_$AppDatabase, $PairedBrowserRowsTable> {
  $$PairedBrowserRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tokenHash => $composableBuilder(column: $table.tokenHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get trusted => $composableBuilder(column: $table.trusted, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastSeenAt => $composableBuilder(column: $table.lastSeenAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revokedAt => $composableBuilder(column: $table.revokedAt, builder: (column) => ColumnFilters(column));
}

class $$PairedBrowserRowsTableOrderingComposer extends Composer<_$AppDatabase, $PairedBrowserRowsTable> {
  $$PairedBrowserRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tokenHash => $composableBuilder(column: $table.tokenHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get trusted => $composableBuilder(column: $table.trusted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastSeenAt => $composableBuilder(column: $table.lastSeenAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revokedAt => $composableBuilder(column: $table.revokedAt, builder: (column) => ColumnOrderings(column));
}

class $$PairedBrowserRowsTableAnnotationComposer extends Composer<_$AppDatabase, $PairedBrowserRowsTable> {
  $$PairedBrowserRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get tokenHash => $composableBuilder(column: $table.tokenHash, builder: (column) => column);

  GeneratedColumn<bool> get trusted => $composableBuilder(column: $table.trusted, builder: (column) => column);

  GeneratedColumn<int> get lastSeenAt => $composableBuilder(column: $table.lastSeenAt, builder: (column) => column);

  GeneratedColumn<int> get revokedAt => $composableBuilder(column: $table.revokedAt, builder: (column) => column);
}

class $$PairedBrowserRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PairedBrowserRowsTable,
          PairedBrowser,
          $$PairedBrowserRowsTableFilterComposer,
          $$PairedBrowserRowsTableOrderingComposer,
          $$PairedBrowserRowsTableAnnotationComposer,
          $$PairedBrowserRowsTableCreateCompanionBuilder,
          $$PairedBrowserRowsTableUpdateCompanionBuilder,
          (PairedBrowser, BaseReferences<_$AppDatabase, $PairedBrowserRowsTable, PairedBrowser>),
          PairedBrowser,
          PrefetchHooks Function()
        > {
  $$PairedBrowserRowsTableTableManager(_$AppDatabase db, $PairedBrowserRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PairedBrowserRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PairedBrowserRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$PairedBrowserRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> tokenHash = const Value.absent(),
                Value<bool> trusted = const Value.absent(),
                Value<int> lastSeenAt = const Value.absent(),
                Value<int?> revokedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PairedBrowserRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                name: name,
                tokenHash: tokenHash,
                trusted: trusted,
                lastSeenAt: lastSeenAt,
                revokedAt: revokedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String name,
                required String tokenHash,
                required bool trusted,
                required int lastSeenAt,
                Value<int?> revokedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PairedBrowserRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                name: name,
                tokenHash: tokenHash,
                trusted: trusted,
                lastSeenAt: lastSeenAt,
                revokedAt: revokedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PairedBrowserRowsTable, PairedBrowser>(table),
                  BaseReferences<_$AppDatabase, $PairedBrowserRowsTable, PairedBrowser>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PairedBrowserRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PairedBrowserRowsTable,
      PairedBrowser,
      $$PairedBrowserRowsTableFilterComposer,
      $$PairedBrowserRowsTableOrderingComposer,
      $$PairedBrowserRowsTableAnnotationComposer,
      $$PairedBrowserRowsTableCreateCompanionBuilder,
      $$PairedBrowserRowsTableUpdateCompanionBuilder,
      (PairedBrowser, BaseReferences<_$AppDatabase, $PairedBrowserRowsTable, PairedBrowser>),
      PairedBrowser,
      PrefetchHooks Function()
    >;
typedef $$AppliedOperationRowsTableCreateCompanionBuilder = AppliedOperationRowsCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  required int revision,
  Value<int?> deletedAt,
  required String command,
  required String label,
  required String origin,
  required int at,
  required bool undoable,
  Value<int?> undoneAt,
  required String changes,
  required String result,
  Value<int> rowid,
});
typedef $$AppliedOperationRowsTableUpdateCompanionBuilder = AppliedOperationRowsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> revision,
  Value<int?> deletedAt,
  Value<String> command,
  Value<String> label,
  Value<String> origin,
  Value<int> at,
  Value<bool> undoable,
  Value<int?> undoneAt,
  Value<String> changes,
  Value<String> result,
  Value<int> rowid,
});

class $$AppliedOperationRowsTableFilterComposer extends Composer<_$AppDatabase, $AppliedOperationRowsTable> {
  $$AppliedOperationRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get command => $composableBuilder(column: $table.command, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get label => $composableBuilder(column: $table.label, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get origin => $composableBuilder(column: $table.origin, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get undoable => $composableBuilder(column: $table.undoable, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get undoneAt => $composableBuilder(column: $table.undoneAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get changes => $composableBuilder(column: $table.changes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get result => $composableBuilder(column: $table.result, builder: (column) => ColumnFilters(column));
}

class $$AppliedOperationRowsTableOrderingComposer extends Composer<_$AppDatabase, $AppliedOperationRowsTable> {
  $$AppliedOperationRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get command => $composableBuilder(column: $table.command, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get label => $composableBuilder(column: $table.label, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get origin => $composableBuilder(column: $table.origin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get undoable => $composableBuilder(column: $table.undoable, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get undoneAt => $composableBuilder(column: $table.undoneAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get changes => $composableBuilder(column: $table.changes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get result => $composableBuilder(column: $table.result, builder: (column) => ColumnOrderings(column));
}

class $$AppliedOperationRowsTableAnnotationComposer extends Composer<_$AppDatabase, $AppliedOperationRowsTable> {
  $$AppliedOperationRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision => $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get command => $composableBuilder(column: $table.command, builder: (column) => column);

  GeneratedColumn<String> get label => $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get origin => $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<int> get at => $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<bool> get undoable => $composableBuilder(column: $table.undoable, builder: (column) => column);

  GeneratedColumn<int> get undoneAt => $composableBuilder(column: $table.undoneAt, builder: (column) => column);

  GeneratedColumn<String> get changes => $composableBuilder(column: $table.changes, builder: (column) => column);

  GeneratedColumn<String> get result => $composableBuilder(column: $table.result, builder: (column) => column);
}

class $$AppliedOperationRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppliedOperationRowsTable,
          AppliedOperation,
          $$AppliedOperationRowsTableFilterComposer,
          $$AppliedOperationRowsTableOrderingComposer,
          $$AppliedOperationRowsTableAnnotationComposer,
          $$AppliedOperationRowsTableCreateCompanionBuilder,
          $$AppliedOperationRowsTableUpdateCompanionBuilder,
          (AppliedOperation, BaseReferences<_$AppDatabase, $AppliedOperationRowsTable, AppliedOperation>),
          AppliedOperation,
          PrefetchHooks Function()
        > {
  $$AppliedOperationRowsTableTableManager(_$AppDatabase db, $AppliedOperationRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AppliedOperationRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AppliedOperationRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AppliedOperationRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> command = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<bool> undoable = const Value.absent(),
                Value<int?> undoneAt = const Value.absent(),
                Value<String> changes = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppliedOperationRowsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                command: command,
                label: label,
                origin: origin,
                at: at,
                undoable: undoable,
                undoneAt: undoneAt,
                changes: changes,
                result: result,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                required int revision,
                Value<int?> deletedAt = const Value.absent(),
                required String command,
                required String label,
                required String origin,
                required int at,
                required bool undoable,
                Value<int?> undoneAt = const Value.absent(),
                required String changes,
                required String result,
                Value<int> rowid = const Value.absent(),
              }) => AppliedOperationRowsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                deletedAt: deletedAt,
                command: command,
                label: label,
                origin: origin,
                at: at,
                undoable: undoable,
                undoneAt: undoneAt,
                changes: changes,
                result: result,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppliedOperationRowsTable, AppliedOperation>(table),
                  BaseReferences<_$AppDatabase, $AppliedOperationRowsTable, AppliedOperation>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppliedOperationRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppliedOperationRowsTable,
      AppliedOperation,
      $$AppliedOperationRowsTableFilterComposer,
      $$AppliedOperationRowsTableOrderingComposer,
      $$AppliedOperationRowsTableAnnotationComposer,
      $$AppliedOperationRowsTableCreateCompanionBuilder,
      $$AppliedOperationRowsTableUpdateCompanionBuilder,
      (AppliedOperation, BaseReferences<_$AppDatabase, $AppliedOperationRowsTable, AppliedOperation>),
      AppliedOperation,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SettingRowsTableTableManager get settingRows => $$SettingRowsTableTableManager(_db, _db.settingRows);
  $$AreaRowsTableTableManager get areaRows => $$AreaRowsTableTableManager(_db, _db.areaRows);
  $$GoalRowsTableTableManager get goalRows => $$GoalRowsTableTableManager(_db, _db.goalRows);
  $$MilestoneRowsTableTableManager get milestoneRows => $$MilestoneRowsTableTableManager(_db, _db.milestoneRows);
  $$ProjectRowsTableTableManager get projectRows => $$ProjectRowsTableTableManager(_db, _db.projectRows);
  $$TaskRowsTableTableManager get taskRows => $$TaskRowsTableTableManager(_db, _db.taskRows);
  $$SubtaskRowsTableTableManager get subtaskRows => $$SubtaskRowsTableTableManager(_db, _db.subtaskRows);
  $$TimeBlockRowsTableTableManager get timeBlockRows => $$TimeBlockRowsTableTableManager(_db, _db.timeBlockRows);
  $$HabitRowsTableTableManager get habitRows => $$HabitRowsTableTableManager(_db, _db.habitRows);
  $$HabitLogRowsTableTableManager get habitLogRows => $$HabitLogRowsTableTableManager(_db, _db.habitLogRows);
  $$RoutineRowsTableTableManager get routineRows => $$RoutineRowsTableTableManager(_db, _db.routineRows);
  $$RoutineStepRowsTableTableManager get routineStepRows => $$RoutineStepRowsTableTableManager(_db, _db.routineStepRows);
  $$RoutineRunRowsTableTableManager get routineRunRows => $$RoutineRunRowsTableTableManager(_db, _db.routineRunRows);
  $$SleepPlanRowsTableTableManager get sleepPlanRows => $$SleepPlanRowsTableTableManager(_db, _db.sleepPlanRows);
  $$SleepLogRowsTableTableManager get sleepLogRows => $$SleepLogRowsTableTableManager(_db, _db.sleepLogRows);
  $$FocusSessionRowsTableTableManager get focusSessionRows => $$FocusSessionRowsTableTableManager(_db, _db.focusSessionRows);
  $$ScreenGroupRowsTableTableManager get screenGroupRows => $$ScreenGroupRowsTableTableManager(_db, _db.screenGroupRows);
  $$ScreenSampleRowsTableTableManager get screenSampleRows => $$ScreenSampleRowsTableTableManager(_db, _db.screenSampleRows);
  $$ScreenPassRowsTableTableManager get screenPassRows => $$ScreenPassRowsTableTableManager(_db, _db.screenPassRows);
  $$BookRowsTableTableManager get bookRows => $$BookRowsTableTableManager(_db, _db.bookRows);
  $$BookNoteRowsTableTableManager get bookNoteRows => $$BookNoteRowsTableTableManager(_db, _db.bookNoteRows);
  $$ReadingSessionRowsTableTableManager get readingSessionRows => $$ReadingSessionRowsTableTableManager(_db, _db.readingSessionRows);
  $$WorkoutRowsTableTableManager get workoutRows => $$WorkoutRowsTableTableManager(_db, _db.workoutRows);
  $$WorkSessionRowsTableTableManager get workSessionRows => $$WorkSessionRowsTableTableManager(_db, _db.workSessionRows);
  $$CheckInRowsTableTableManager get checkInRows => $$CheckInRowsTableTableManager(_db, _db.checkInRows);
  $$ReviewRowsTableTableManager get reviewRows => $$ReviewRowsTableTableManager(_db, _db.reviewRows);
  $$QuestRowsTableTableManager get questRows => $$QuestRowsTableTableManager(_db, _db.questRows);
  $$StationModuleRowsTableTableManager get stationModuleRows => $$StationModuleRowsTableTableManager(_db, _db.stationModuleRows);
  $$ShopItemRowsTableTableManager get shopItemRows => $$ShopItemRowsTableTableManager(_db, _db.shopItemRows);
  $$AchievementRowsTableTableManager get achievementRows => $$AchievementRowsTableTableManager(_db, _db.achievementRows);
  $$DaySummaryRowsTableTableManager get daySummaryRows => $$DaySummaryRowsTableTableManager(_db, _db.daySummaryRows);
  $$SavedViewRowsTableTableManager get savedViewRows => $$SavedViewRowsTableTableManager(_db, _db.savedViewRows);
  $$RuleRowsTableTableManager get ruleRows => $$RuleRowsTableTableManager(_db, _db.ruleRows);
  $$RuleRunRowsTableTableManager get ruleRunRows => $$RuleRunRowsTableTableManager(_db, _db.ruleRunRows);
  $$LedgerEntryRowsTableTableManager get ledgerEntryRows => $$LedgerEntryRowsTableTableManager(_db, _db.ledgerEntryRows);
  $$PairedBrowserRowsTableTableManager get pairedBrowserRows => $$PairedBrowserRowsTableTableManager(_db, _db.pairedBrowserRows);
  $$AppliedOperationRowsTableTableManager get appliedOperationRows =>
      $$AppliedOperationRowsTableTableManager(_db, _db.appliedOperationRows);
}
