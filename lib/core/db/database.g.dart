// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $TagsTable extends Tags with TableInfo<$TagsTable, TagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<int> colour = GeneratedColumn<int>(
    'colour',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _monthlyLimitPaiseMeta = const VerificationMeta(
    'monthlyLimitPaise',
  );
  @override
  late final GeneratedColumn<int> monthlyLimitPaise = GeneratedColumn<int>(
    'monthly_limit_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    colour,
    icon,
    monthlyLimitPaise,
    archived,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    } else if (isInserting) {
      context.missing(_colourMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('monthly_limit_paise')) {
      context.handle(
        _monthlyLimitPaiseMeta,
        monthlyLimitPaise.isAcceptableOrUnknown(
          data['monthly_limit_paise']!,
          _monthlyLimitPaiseMeta,
        ),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}colour'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      monthlyLimitPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_limit_paise'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class TagRow extends DataClass implements Insertable<TagRow> {
  final int id;
  final String name;
  final int colour;
  final String icon;
  final int? monthlyLimitPaise;
  final bool archived;
  final int sortOrder;
  const TagRow({
    required this.id,
    required this.name,
    required this.colour,
    required this.icon,
    this.monthlyLimitPaise,
    required this.archived,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['colour'] = Variable<int>(colour);
    map['icon'] = Variable<String>(icon);
    if (!nullToAbsent || monthlyLimitPaise != null) {
      map['monthly_limit_paise'] = Variable<int>(monthlyLimitPaise);
    }
    map['archived'] = Variable<bool>(archived);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      name: Value(name),
      colour: Value(colour),
      icon: Value(icon),
      monthlyLimitPaise: monthlyLimitPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyLimitPaise),
      archived: Value(archived),
      sortOrder: Value(sortOrder),
    );
  }

  factory TagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colour: serializer.fromJson<int>(json['colour']),
      icon: serializer.fromJson<String>(json['icon']),
      monthlyLimitPaise: serializer.fromJson<int?>(json['monthlyLimitPaise']),
      archived: serializer.fromJson<bool>(json['archived']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'colour': serializer.toJson<int>(colour),
      'icon': serializer.toJson<String>(icon),
      'monthlyLimitPaise': serializer.toJson<int?>(monthlyLimitPaise),
      'archived': serializer.toJson<bool>(archived),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  TagRow copyWith({
    int? id,
    String? name,
    int? colour,
    String? icon,
    Value<int?> monthlyLimitPaise = const Value.absent(),
    bool? archived,
    int? sortOrder,
  }) => TagRow(
    id: id ?? this.id,
    name: name ?? this.name,
    colour: colour ?? this.colour,
    icon: icon ?? this.icon,
    monthlyLimitPaise: monthlyLimitPaise.present
        ? monthlyLimitPaise.value
        : this.monthlyLimitPaise,
    archived: archived ?? this.archived,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  TagRow copyWithCompanion(TagsCompanion data) {
    return TagRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colour: data.colour.present ? data.colour.value : this.colour,
      icon: data.icon.present ? data.icon.value : this.icon,
      monthlyLimitPaise: data.monthlyLimitPaise.present
          ? data.monthlyLimitPaise.value
          : this.monthlyLimitPaise,
      archived: data.archived.present ? data.archived.value : this.archived,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colour: $colour, ')
          ..write('icon: $icon, ')
          ..write('monthlyLimitPaise: $monthlyLimitPaise, ')
          ..write('archived: $archived, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    colour,
    icon,
    monthlyLimitPaise,
    archived,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.colour == this.colour &&
          other.icon == this.icon &&
          other.monthlyLimitPaise == this.monthlyLimitPaise &&
          other.archived == this.archived &&
          other.sortOrder == this.sortOrder);
}

class TagsCompanion extends UpdateCompanion<TagRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> colour;
  final Value<String> icon;
  final Value<int?> monthlyLimitPaise;
  final Value<bool> archived;
  final Value<int> sortOrder;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colour = const Value.absent(),
    this.icon = const Value.absent(),
    this.monthlyLimitPaise = const Value.absent(),
    this.archived = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  TagsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int colour,
    required String icon,
    this.monthlyLimitPaise = const Value.absent(),
    this.archived = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : name = Value(name),
       colour = Value(colour),
       icon = Value(icon);
  static Insertable<TagRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? colour,
    Expression<String>? icon,
    Expression<int>? monthlyLimitPaise,
    Expression<bool>? archived,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colour != null) 'colour': colour,
      if (icon != null) 'icon': icon,
      if (monthlyLimitPaise != null) 'monthly_limit_paise': monthlyLimitPaise,
      if (archived != null) 'archived': archived,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  TagsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? colour,
    Value<String>? icon,
    Value<int?>? monthlyLimitPaise,
    Value<bool>? archived,
    Value<int>? sortOrder,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      colour: colour ?? this.colour,
      icon: icon ?? this.icon,
      monthlyLimitPaise: monthlyLimitPaise ?? this.monthlyLimitPaise,
      archived: archived ?? this.archived,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colour.present) {
      map['colour'] = Variable<int>(colour.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (monthlyLimitPaise.present) {
      map['monthly_limit_paise'] = Variable<int>(monthlyLimitPaise.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colour: $colour, ')
          ..write('icon: $icon, ')
          ..write('monthlyLimitPaise: $monthlyLimitPaise, ')
          ..write('archived: $archived, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $PayeesTable extends Payees with TableInfo<$PayeesTable, PayeeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PayeesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _vpaMeta = const VerificationMeta('vpa');
  @override
  late final GeneratedColumn<String> vpa = GeneratedColumn<String>(
    'vpa',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _merchantCodeMeta = const VerificationMeta(
    'merchantCode',
  );
  @override
  late final GeneratedColumn<String> merchantCode = GeneratedColumn<String>(
    'merchant_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastTagIdMeta = const VerificationMeta(
    'lastTagId',
  );
  @override
  late final GeneratedColumn<int> lastTagId = GeneratedColumn<int>(
    'last_tag_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tags (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vpa,
    displayName,
    merchantCode,
    lastTagId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payees';
  @override
  VerificationContext validateIntegrity(
    Insertable<PayeeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vpa')) {
      context.handle(
        _vpaMeta,
        vpa.isAcceptableOrUnknown(data['vpa']!, _vpaMeta),
      );
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('merchant_code')) {
      context.handle(
        _merchantCodeMeta,
        merchantCode.isAcceptableOrUnknown(
          data['merchant_code']!,
          _merchantCodeMeta,
        ),
      );
    }
    if (data.containsKey('last_tag_id')) {
      context.handle(
        _lastTagIdMeta,
        lastTagId.isAcceptableOrUnknown(data['last_tag_id']!, _lastTagIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PayeeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PayeeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vpa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vpa'],
      ),
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      merchantCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merchant_code'],
      ),
      lastTagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_tag_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PayeesTable createAlias(String alias) {
    return $PayeesTable(attachedDatabase, alias);
  }
}

class PayeeRow extends DataClass implements Insertable<PayeeRow> {
  final int id;

  /// UPI ID, lower-cased. Null for cash payees typed by hand.
  final String? vpa;
  final String displayName;
  final String? merchantCode;
  final int? lastTagId;
  final DateTime createdAt;
  const PayeeRow({
    required this.id,
    this.vpa,
    required this.displayName,
    this.merchantCode,
    this.lastTagId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || vpa != null) {
      map['vpa'] = Variable<String>(vpa);
    }
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || merchantCode != null) {
      map['merchant_code'] = Variable<String>(merchantCode);
    }
    if (!nullToAbsent || lastTagId != null) {
      map['last_tag_id'] = Variable<int>(lastTagId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PayeesCompanion toCompanion(bool nullToAbsent) {
    return PayeesCompanion(
      id: Value(id),
      vpa: vpa == null && nullToAbsent ? const Value.absent() : Value(vpa),
      displayName: Value(displayName),
      merchantCode: merchantCode == null && nullToAbsent
          ? const Value.absent()
          : Value(merchantCode),
      lastTagId: lastTagId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastTagId),
      createdAt: Value(createdAt),
    );
  }

  factory PayeeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PayeeRow(
      id: serializer.fromJson<int>(json['id']),
      vpa: serializer.fromJson<String?>(json['vpa']),
      displayName: serializer.fromJson<String>(json['displayName']),
      merchantCode: serializer.fromJson<String?>(json['merchantCode']),
      lastTagId: serializer.fromJson<int?>(json['lastTagId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vpa': serializer.toJson<String?>(vpa),
      'displayName': serializer.toJson<String>(displayName),
      'merchantCode': serializer.toJson<String?>(merchantCode),
      'lastTagId': serializer.toJson<int?>(lastTagId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PayeeRow copyWith({
    int? id,
    Value<String?> vpa = const Value.absent(),
    String? displayName,
    Value<String?> merchantCode = const Value.absent(),
    Value<int?> lastTagId = const Value.absent(),
    DateTime? createdAt,
  }) => PayeeRow(
    id: id ?? this.id,
    vpa: vpa.present ? vpa.value : this.vpa,
    displayName: displayName ?? this.displayName,
    merchantCode: merchantCode.present ? merchantCode.value : this.merchantCode,
    lastTagId: lastTagId.present ? lastTagId.value : this.lastTagId,
    createdAt: createdAt ?? this.createdAt,
  );
  PayeeRow copyWithCompanion(PayeesCompanion data) {
    return PayeeRow(
      id: data.id.present ? data.id.value : this.id,
      vpa: data.vpa.present ? data.vpa.value : this.vpa,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      merchantCode: data.merchantCode.present
          ? data.merchantCode.value
          : this.merchantCode,
      lastTagId: data.lastTagId.present ? data.lastTagId.value : this.lastTagId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PayeeRow(')
          ..write('id: $id, ')
          ..write('vpa: $vpa, ')
          ..write('displayName: $displayName, ')
          ..write('merchantCode: $merchantCode, ')
          ..write('lastTagId: $lastTagId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, vpa, displayName, merchantCode, lastTagId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PayeeRow &&
          other.id == this.id &&
          other.vpa == this.vpa &&
          other.displayName == this.displayName &&
          other.merchantCode == this.merchantCode &&
          other.lastTagId == this.lastTagId &&
          other.createdAt == this.createdAt);
}

class PayeesCompanion extends UpdateCompanion<PayeeRow> {
  final Value<int> id;
  final Value<String?> vpa;
  final Value<String> displayName;
  final Value<String?> merchantCode;
  final Value<int?> lastTagId;
  final Value<DateTime> createdAt;
  const PayeesCompanion({
    this.id = const Value.absent(),
    this.vpa = const Value.absent(),
    this.displayName = const Value.absent(),
    this.merchantCode = const Value.absent(),
    this.lastTagId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PayeesCompanion.insert({
    this.id = const Value.absent(),
    this.vpa = const Value.absent(),
    required String displayName,
    this.merchantCode = const Value.absent(),
    this.lastTagId = const Value.absent(),
    required DateTime createdAt,
  }) : displayName = Value(displayName),
       createdAt = Value(createdAt);
  static Insertable<PayeeRow> custom({
    Expression<int>? id,
    Expression<String>? vpa,
    Expression<String>? displayName,
    Expression<String>? merchantCode,
    Expression<int>? lastTagId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vpa != null) 'vpa': vpa,
      if (displayName != null) 'display_name': displayName,
      if (merchantCode != null) 'merchant_code': merchantCode,
      if (lastTagId != null) 'last_tag_id': lastTagId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PayeesCompanion copyWith({
    Value<int>? id,
    Value<String?>? vpa,
    Value<String>? displayName,
    Value<String?>? merchantCode,
    Value<int?>? lastTagId,
    Value<DateTime>? createdAt,
  }) {
    return PayeesCompanion(
      id: id ?? this.id,
      vpa: vpa ?? this.vpa,
      displayName: displayName ?? this.displayName,
      merchantCode: merchantCode ?? this.merchantCode,
      lastTagId: lastTagId ?? this.lastTagId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vpa.present) {
      map['vpa'] = Variable<String>(vpa.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (merchantCode.present) {
      map['merchant_code'] = Variable<String>(merchantCode.value);
    }
    if (lastTagId.present) {
      map['last_tag_id'] = Variable<int>(lastTagId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PayeesCompanion(')
          ..write('id: $id, ')
          ..write('vpa: $vpa, ')
          ..write('displayName: $displayName, ')
          ..write('merchantCode: $merchantCode, ')
          ..write('lastTagId: $lastTagId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BillsTable extends Bills with TableInfo<$BillsTable, BillRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _paymentIdMeta = const VerificationMeta(
    'paymentId',
  );
  @override
  late final GeneratedColumn<int> paymentId = GeneratedColumn<int>(
    'payment_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES payments (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _payerMeta = const VerificationMeta('payer');
  @override
  late final GeneratedColumn<String> payer = GeneratedColumn<String>(
    'payer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('me'),
  );
  static const VerificationMeta _payerNameMeta = const VerificationMeta(
    'payerName',
  );
  @override
  late final GeneratedColumn<String> payerName = GeneratedColumn<String>(
    'payer_name',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ocrTextMeta = const VerificationMeta(
    'ocrText',
  );
  @override
  late final GeneratedColumn<String> ocrText = GeneratedColumn<String>(
    'ocr_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subtotalPaiseMeta = const VerificationMeta(
    'subtotalPaise',
  );
  @override
  late final GeneratedColumn<int> subtotalPaise = GeneratedColumn<int>(
    'subtotal_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _taxPaiseMeta = const VerificationMeta(
    'taxPaise',
  );
  @override
  late final GeneratedColumn<int> taxPaise = GeneratedColumn<int>(
    'tax_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _servicePaiseMeta = const VerificationMeta(
    'servicePaise',
  );
  @override
  late final GeneratedColumn<int> servicePaise = GeneratedColumn<int>(
    'service_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalPaiseMeta = const VerificationMeta(
    'totalPaise',
  );
  @override
  late final GeneratedColumn<int> totalPaise = GeneratedColumn<int>(
    'total_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instructionMeta = const VerificationMeta(
    'instruction',
  );
  @override
  late final GeneratedColumn<String> instruction = GeneratedColumn<String>(
    'instruction',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _headcountMeta = const VerificationMeta(
    'headcount',
  );
  @override
  late final GeneratedColumn<int> headcount = GeneratedColumn<int>(
    'headcount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _mismatchOpenMeta = const VerificationMeta(
    'mismatchOpen',
  );
  @override
  late final GeneratedColumn<bool> mismatchOpen = GeneratedColumn<bool>(
    'mismatch_open',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("mismatch_open" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    paymentId,
    payer,
    payerName,
    title,
    photoPath,
    ocrText,
    subtotalPaise,
    taxPaise,
    servicePaise,
    totalPaise,
    instruction,
    headcount,
    mismatchOpen,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bills';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('payment_id')) {
      context.handle(
        _paymentIdMeta,
        paymentId.isAcceptableOrUnknown(data['payment_id']!, _paymentIdMeta),
      );
    }
    if (data.containsKey('payer')) {
      context.handle(
        _payerMeta,
        payer.isAcceptableOrUnknown(data['payer']!, _payerMeta),
      );
    }
    if (data.containsKey('payer_name')) {
      context.handle(
        _payerNameMeta,
        payerName.isAcceptableOrUnknown(data['payer_name']!, _payerNameMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('ocr_text')) {
      context.handle(
        _ocrTextMeta,
        ocrText.isAcceptableOrUnknown(data['ocr_text']!, _ocrTextMeta),
      );
    }
    if (data.containsKey('subtotal_paise')) {
      context.handle(
        _subtotalPaiseMeta,
        subtotalPaise.isAcceptableOrUnknown(
          data['subtotal_paise']!,
          _subtotalPaiseMeta,
        ),
      );
    }
    if (data.containsKey('tax_paise')) {
      context.handle(
        _taxPaiseMeta,
        taxPaise.isAcceptableOrUnknown(data['tax_paise']!, _taxPaiseMeta),
      );
    }
    if (data.containsKey('service_paise')) {
      context.handle(
        _servicePaiseMeta,
        servicePaise.isAcceptableOrUnknown(
          data['service_paise']!,
          _servicePaiseMeta,
        ),
      );
    }
    if (data.containsKey('total_paise')) {
      context.handle(
        _totalPaiseMeta,
        totalPaise.isAcceptableOrUnknown(data['total_paise']!, _totalPaiseMeta),
      );
    } else if (isInserting) {
      context.missing(_totalPaiseMeta);
    }
    if (data.containsKey('instruction')) {
      context.handle(
        _instructionMeta,
        instruction.isAcceptableOrUnknown(
          data['instruction']!,
          _instructionMeta,
        ),
      );
    }
    if (data.containsKey('headcount')) {
      context.handle(
        _headcountMeta,
        headcount.isAcceptableOrUnknown(data['headcount']!, _headcountMeta),
      );
    }
    if (data.containsKey('mismatch_open')) {
      context.handle(
        _mismatchOpenMeta,
        mismatchOpen.isAcceptableOrUnknown(
          data['mismatch_open']!,
          _mismatchOpenMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BillRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      paymentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payment_id'],
      ),
      payer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payer'],
      )!,
      payerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payer_name'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      ocrText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ocr_text'],
      ),
      subtotalPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtotal_paise'],
      )!,
      taxPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tax_paise'],
      )!,
      servicePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}service_paise'],
      )!,
      totalPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_paise'],
      )!,
      instruction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instruction'],
      ),
      headcount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}headcount'],
      )!,
      mismatchOpen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}mismatch_open'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BillsTable createAlias(String alias) {
    return $BillsTable(attachedDatabase, alias);
  }
}

class BillRow extends DataClass implements Insertable<BillRow> {
  final int id;

  /// Null when someone else paid the bill.
  final int? paymentId;
  final String payer;
  final String? payerName;
  final String? title;
  final String? photoPath;
  final String? ocrText;
  final int subtotalPaise;
  final int taxPaise;
  final int servicePaise;
  final int totalPaise;
  final String? instruction;
  final int headcount;

  /// Items + charges didn't match the total and the person hasn't fixed or
  /// accepted it yet.
  final bool mismatchOpen;
  final DateTime createdAt;
  const BillRow({
    required this.id,
    this.paymentId,
    required this.payer,
    this.payerName,
    this.title,
    this.photoPath,
    this.ocrText,
    required this.subtotalPaise,
    required this.taxPaise,
    required this.servicePaise,
    required this.totalPaise,
    this.instruction,
    required this.headcount,
    required this.mismatchOpen,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || paymentId != null) {
      map['payment_id'] = Variable<int>(paymentId);
    }
    map['payer'] = Variable<String>(payer);
    if (!nullToAbsent || payerName != null) {
      map['payer_name'] = Variable<String>(payerName);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    if (!nullToAbsent || ocrText != null) {
      map['ocr_text'] = Variable<String>(ocrText);
    }
    map['subtotal_paise'] = Variable<int>(subtotalPaise);
    map['tax_paise'] = Variable<int>(taxPaise);
    map['service_paise'] = Variable<int>(servicePaise);
    map['total_paise'] = Variable<int>(totalPaise);
    if (!nullToAbsent || instruction != null) {
      map['instruction'] = Variable<String>(instruction);
    }
    map['headcount'] = Variable<int>(headcount);
    map['mismatch_open'] = Variable<bool>(mismatchOpen);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BillsCompanion toCompanion(bool nullToAbsent) {
    return BillsCompanion(
      id: Value(id),
      paymentId: paymentId == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentId),
      payer: Value(payer),
      payerName: payerName == null && nullToAbsent
          ? const Value.absent()
          : Value(payerName),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      ocrText: ocrText == null && nullToAbsent
          ? const Value.absent()
          : Value(ocrText),
      subtotalPaise: Value(subtotalPaise),
      taxPaise: Value(taxPaise),
      servicePaise: Value(servicePaise),
      totalPaise: Value(totalPaise),
      instruction: instruction == null && nullToAbsent
          ? const Value.absent()
          : Value(instruction),
      headcount: Value(headcount),
      mismatchOpen: Value(mismatchOpen),
      createdAt: Value(createdAt),
    );
  }

  factory BillRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillRow(
      id: serializer.fromJson<int>(json['id']),
      paymentId: serializer.fromJson<int?>(json['paymentId']),
      payer: serializer.fromJson<String>(json['payer']),
      payerName: serializer.fromJson<String?>(json['payerName']),
      title: serializer.fromJson<String?>(json['title']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      ocrText: serializer.fromJson<String?>(json['ocrText']),
      subtotalPaise: serializer.fromJson<int>(json['subtotalPaise']),
      taxPaise: serializer.fromJson<int>(json['taxPaise']),
      servicePaise: serializer.fromJson<int>(json['servicePaise']),
      totalPaise: serializer.fromJson<int>(json['totalPaise']),
      instruction: serializer.fromJson<String?>(json['instruction']),
      headcount: serializer.fromJson<int>(json['headcount']),
      mismatchOpen: serializer.fromJson<bool>(json['mismatchOpen']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'paymentId': serializer.toJson<int?>(paymentId),
      'payer': serializer.toJson<String>(payer),
      'payerName': serializer.toJson<String?>(payerName),
      'title': serializer.toJson<String?>(title),
      'photoPath': serializer.toJson<String?>(photoPath),
      'ocrText': serializer.toJson<String?>(ocrText),
      'subtotalPaise': serializer.toJson<int>(subtotalPaise),
      'taxPaise': serializer.toJson<int>(taxPaise),
      'servicePaise': serializer.toJson<int>(servicePaise),
      'totalPaise': serializer.toJson<int>(totalPaise),
      'instruction': serializer.toJson<String?>(instruction),
      'headcount': serializer.toJson<int>(headcount),
      'mismatchOpen': serializer.toJson<bool>(mismatchOpen),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BillRow copyWith({
    int? id,
    Value<int?> paymentId = const Value.absent(),
    String? payer,
    Value<String?> payerName = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    Value<String?> ocrText = const Value.absent(),
    int? subtotalPaise,
    int? taxPaise,
    int? servicePaise,
    int? totalPaise,
    Value<String?> instruction = const Value.absent(),
    int? headcount,
    bool? mismatchOpen,
    DateTime? createdAt,
  }) => BillRow(
    id: id ?? this.id,
    paymentId: paymentId.present ? paymentId.value : this.paymentId,
    payer: payer ?? this.payer,
    payerName: payerName.present ? payerName.value : this.payerName,
    title: title.present ? title.value : this.title,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    ocrText: ocrText.present ? ocrText.value : this.ocrText,
    subtotalPaise: subtotalPaise ?? this.subtotalPaise,
    taxPaise: taxPaise ?? this.taxPaise,
    servicePaise: servicePaise ?? this.servicePaise,
    totalPaise: totalPaise ?? this.totalPaise,
    instruction: instruction.present ? instruction.value : this.instruction,
    headcount: headcount ?? this.headcount,
    mismatchOpen: mismatchOpen ?? this.mismatchOpen,
    createdAt: createdAt ?? this.createdAt,
  );
  BillRow copyWithCompanion(BillsCompanion data) {
    return BillRow(
      id: data.id.present ? data.id.value : this.id,
      paymentId: data.paymentId.present ? data.paymentId.value : this.paymentId,
      payer: data.payer.present ? data.payer.value : this.payer,
      payerName: data.payerName.present ? data.payerName.value : this.payerName,
      title: data.title.present ? data.title.value : this.title,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      ocrText: data.ocrText.present ? data.ocrText.value : this.ocrText,
      subtotalPaise: data.subtotalPaise.present
          ? data.subtotalPaise.value
          : this.subtotalPaise,
      taxPaise: data.taxPaise.present ? data.taxPaise.value : this.taxPaise,
      servicePaise: data.servicePaise.present
          ? data.servicePaise.value
          : this.servicePaise,
      totalPaise: data.totalPaise.present
          ? data.totalPaise.value
          : this.totalPaise,
      instruction: data.instruction.present
          ? data.instruction.value
          : this.instruction,
      headcount: data.headcount.present ? data.headcount.value : this.headcount,
      mismatchOpen: data.mismatchOpen.present
          ? data.mismatchOpen.value
          : this.mismatchOpen,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillRow(')
          ..write('id: $id, ')
          ..write('paymentId: $paymentId, ')
          ..write('payer: $payer, ')
          ..write('payerName: $payerName, ')
          ..write('title: $title, ')
          ..write('photoPath: $photoPath, ')
          ..write('ocrText: $ocrText, ')
          ..write('subtotalPaise: $subtotalPaise, ')
          ..write('taxPaise: $taxPaise, ')
          ..write('servicePaise: $servicePaise, ')
          ..write('totalPaise: $totalPaise, ')
          ..write('instruction: $instruction, ')
          ..write('headcount: $headcount, ')
          ..write('mismatchOpen: $mismatchOpen, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    paymentId,
    payer,
    payerName,
    title,
    photoPath,
    ocrText,
    subtotalPaise,
    taxPaise,
    servicePaise,
    totalPaise,
    instruction,
    headcount,
    mismatchOpen,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillRow &&
          other.id == this.id &&
          other.paymentId == this.paymentId &&
          other.payer == this.payer &&
          other.payerName == this.payerName &&
          other.title == this.title &&
          other.photoPath == this.photoPath &&
          other.ocrText == this.ocrText &&
          other.subtotalPaise == this.subtotalPaise &&
          other.taxPaise == this.taxPaise &&
          other.servicePaise == this.servicePaise &&
          other.totalPaise == this.totalPaise &&
          other.instruction == this.instruction &&
          other.headcount == this.headcount &&
          other.mismatchOpen == this.mismatchOpen &&
          other.createdAt == this.createdAt);
}

class BillsCompanion extends UpdateCompanion<BillRow> {
  final Value<int> id;
  final Value<int?> paymentId;
  final Value<String> payer;
  final Value<String?> payerName;
  final Value<String?> title;
  final Value<String?> photoPath;
  final Value<String?> ocrText;
  final Value<int> subtotalPaise;
  final Value<int> taxPaise;
  final Value<int> servicePaise;
  final Value<int> totalPaise;
  final Value<String?> instruction;
  final Value<int> headcount;
  final Value<bool> mismatchOpen;
  final Value<DateTime> createdAt;
  const BillsCompanion({
    this.id = const Value.absent(),
    this.paymentId = const Value.absent(),
    this.payer = const Value.absent(),
    this.payerName = const Value.absent(),
    this.title = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.ocrText = const Value.absent(),
    this.subtotalPaise = const Value.absent(),
    this.taxPaise = const Value.absent(),
    this.servicePaise = const Value.absent(),
    this.totalPaise = const Value.absent(),
    this.instruction = const Value.absent(),
    this.headcount = const Value.absent(),
    this.mismatchOpen = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BillsCompanion.insert({
    this.id = const Value.absent(),
    this.paymentId = const Value.absent(),
    this.payer = const Value.absent(),
    this.payerName = const Value.absent(),
    this.title = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.ocrText = const Value.absent(),
    this.subtotalPaise = const Value.absent(),
    this.taxPaise = const Value.absent(),
    this.servicePaise = const Value.absent(),
    required int totalPaise,
    this.instruction = const Value.absent(),
    this.headcount = const Value.absent(),
    this.mismatchOpen = const Value.absent(),
    required DateTime createdAt,
  }) : totalPaise = Value(totalPaise),
       createdAt = Value(createdAt);
  static Insertable<BillRow> custom({
    Expression<int>? id,
    Expression<int>? paymentId,
    Expression<String>? payer,
    Expression<String>? payerName,
    Expression<String>? title,
    Expression<String>? photoPath,
    Expression<String>? ocrText,
    Expression<int>? subtotalPaise,
    Expression<int>? taxPaise,
    Expression<int>? servicePaise,
    Expression<int>? totalPaise,
    Expression<String>? instruction,
    Expression<int>? headcount,
    Expression<bool>? mismatchOpen,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (paymentId != null) 'payment_id': paymentId,
      if (payer != null) 'payer': payer,
      if (payerName != null) 'payer_name': payerName,
      if (title != null) 'title': title,
      if (photoPath != null) 'photo_path': photoPath,
      if (ocrText != null) 'ocr_text': ocrText,
      if (subtotalPaise != null) 'subtotal_paise': subtotalPaise,
      if (taxPaise != null) 'tax_paise': taxPaise,
      if (servicePaise != null) 'service_paise': servicePaise,
      if (totalPaise != null) 'total_paise': totalPaise,
      if (instruction != null) 'instruction': instruction,
      if (headcount != null) 'headcount': headcount,
      if (mismatchOpen != null) 'mismatch_open': mismatchOpen,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BillsCompanion copyWith({
    Value<int>? id,
    Value<int?>? paymentId,
    Value<String>? payer,
    Value<String?>? payerName,
    Value<String?>? title,
    Value<String?>? photoPath,
    Value<String?>? ocrText,
    Value<int>? subtotalPaise,
    Value<int>? taxPaise,
    Value<int>? servicePaise,
    Value<int>? totalPaise,
    Value<String?>? instruction,
    Value<int>? headcount,
    Value<bool>? mismatchOpen,
    Value<DateTime>? createdAt,
  }) {
    return BillsCompanion(
      id: id ?? this.id,
      paymentId: paymentId ?? this.paymentId,
      payer: payer ?? this.payer,
      payerName: payerName ?? this.payerName,
      title: title ?? this.title,
      photoPath: photoPath ?? this.photoPath,
      ocrText: ocrText ?? this.ocrText,
      subtotalPaise: subtotalPaise ?? this.subtotalPaise,
      taxPaise: taxPaise ?? this.taxPaise,
      servicePaise: servicePaise ?? this.servicePaise,
      totalPaise: totalPaise ?? this.totalPaise,
      instruction: instruction ?? this.instruction,
      headcount: headcount ?? this.headcount,
      mismatchOpen: mismatchOpen ?? this.mismatchOpen,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (paymentId.present) {
      map['payment_id'] = Variable<int>(paymentId.value);
    }
    if (payer.present) {
      map['payer'] = Variable<String>(payer.value);
    }
    if (payerName.present) {
      map['payer_name'] = Variable<String>(payerName.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (ocrText.present) {
      map['ocr_text'] = Variable<String>(ocrText.value);
    }
    if (subtotalPaise.present) {
      map['subtotal_paise'] = Variable<int>(subtotalPaise.value);
    }
    if (taxPaise.present) {
      map['tax_paise'] = Variable<int>(taxPaise.value);
    }
    if (servicePaise.present) {
      map['service_paise'] = Variable<int>(servicePaise.value);
    }
    if (totalPaise.present) {
      map['total_paise'] = Variable<int>(totalPaise.value);
    }
    if (instruction.present) {
      map['instruction'] = Variable<String>(instruction.value);
    }
    if (headcount.present) {
      map['headcount'] = Variable<int>(headcount.value);
    }
    if (mismatchOpen.present) {
      map['mismatch_open'] = Variable<bool>(mismatchOpen.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillsCompanion(')
          ..write('id: $id, ')
          ..write('paymentId: $paymentId, ')
          ..write('payer: $payer, ')
          ..write('payerName: $payerName, ')
          ..write('title: $title, ')
          ..write('photoPath: $photoPath, ')
          ..write('ocrText: $ocrText, ')
          ..write('subtotalPaise: $subtotalPaise, ')
          ..write('taxPaise: $taxPaise, ')
          ..write('servicePaise: $servicePaise, ')
          ..write('totalPaise: $totalPaise, ')
          ..write('instruction: $instruction, ')
          ..write('headcount: $headcount, ')
          ..write('mismatchOpen: $mismatchOpen, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SplitSharesTable extends SplitShares
    with TableInfo<$SplitSharesTable, SplitShareRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SplitSharesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _billIdMeta = const VerificationMeta('billId');
  @override
  late final GeneratedColumn<int> billId = GeneratedColumn<int>(
    'bill_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bills (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _amountEachPaiseMeta = const VerificationMeta(
    'amountEachPaise',
  );
  @override
  late final GeneratedColumn<int> amountEachPaise = GeneratedColumn<int>(
    'amount_each_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isMeMeta = const VerificationMeta('isMe');
  @override
  late final GeneratedColumn<bool> isMe = GeneratedColumn<bool>(
    'is_me',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_me" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _paidCountMeta = const VerificationMeta(
    'paidCount',
  );
  @override
  late final GeneratedColumn<int> paidCount = GeneratedColumn<int>(
    'paid_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _basisMeta = const VerificationMeta('basis');
  @override
  late final GeneratedColumn<String> basis = GeneratedColumn<String>(
    'basis',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    billId,
    label,
    count,
    amountEachPaise,
    isMe,
    paidCount,
    basis,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'split_shares';
  @override
  VerificationContext validateIntegrity(
    Insertable<SplitShareRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bill_id')) {
      context.handle(
        _billIdMeta,
        billId.isAcceptableOrUnknown(data['bill_id']!, _billIdMeta),
      );
    } else if (isInserting) {
      context.missing(_billIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    }
    if (data.containsKey('amount_each_paise')) {
      context.handle(
        _amountEachPaiseMeta,
        amountEachPaise.isAcceptableOrUnknown(
          data['amount_each_paise']!,
          _amountEachPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountEachPaiseMeta);
    }
    if (data.containsKey('is_me')) {
      context.handle(
        _isMeMeta,
        isMe.isAcceptableOrUnknown(data['is_me']!, _isMeMeta),
      );
    }
    if (data.containsKey('paid_count')) {
      context.handle(
        _paidCountMeta,
        paidCount.isAcceptableOrUnknown(data['paid_count']!, _paidCountMeta),
      );
    }
    if (data.containsKey('basis')) {
      context.handle(
        _basisMeta,
        basis.isAcceptableOrUnknown(data['basis']!, _basisMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SplitShareRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SplitShareRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      billId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bill_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
      amountEachPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_each_paise'],
      )!,
      isMe: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_me'],
      )!,
      paidCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paid_count'],
      )!,
      basis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}basis'],
      ),
    );
  }

  @override
  $SplitSharesTable createAlias(String alias) {
    return $SplitSharesTable(attachedDatabase, alias);
  }
}

class SplitShareRow extends DataClass implements Insertable<SplitShareRow> {
  final int id;
  final int billId;

  /// "Rahul", or "Everyone else".
  final String label;
  final int count;
  final int amountEachPaise;
  final bool isMe;
  final int paidCount;

  /// The items behind this share, for the share text.
  final String? basis;
  const SplitShareRow({
    required this.id,
    required this.billId,
    required this.label,
    required this.count,
    required this.amountEachPaise,
    required this.isMe,
    required this.paidCount,
    this.basis,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bill_id'] = Variable<int>(billId);
    map['label'] = Variable<String>(label);
    map['count'] = Variable<int>(count);
    map['amount_each_paise'] = Variable<int>(amountEachPaise);
    map['is_me'] = Variable<bool>(isMe);
    map['paid_count'] = Variable<int>(paidCount);
    if (!nullToAbsent || basis != null) {
      map['basis'] = Variable<String>(basis);
    }
    return map;
  }

  SplitSharesCompanion toCompanion(bool nullToAbsent) {
    return SplitSharesCompanion(
      id: Value(id),
      billId: Value(billId),
      label: Value(label),
      count: Value(count),
      amountEachPaise: Value(amountEachPaise),
      isMe: Value(isMe),
      paidCount: Value(paidCount),
      basis: basis == null && nullToAbsent
          ? const Value.absent()
          : Value(basis),
    );
  }

  factory SplitShareRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SplitShareRow(
      id: serializer.fromJson<int>(json['id']),
      billId: serializer.fromJson<int>(json['billId']),
      label: serializer.fromJson<String>(json['label']),
      count: serializer.fromJson<int>(json['count']),
      amountEachPaise: serializer.fromJson<int>(json['amountEachPaise']),
      isMe: serializer.fromJson<bool>(json['isMe']),
      paidCount: serializer.fromJson<int>(json['paidCount']),
      basis: serializer.fromJson<String?>(json['basis']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'billId': serializer.toJson<int>(billId),
      'label': serializer.toJson<String>(label),
      'count': serializer.toJson<int>(count),
      'amountEachPaise': serializer.toJson<int>(amountEachPaise),
      'isMe': serializer.toJson<bool>(isMe),
      'paidCount': serializer.toJson<int>(paidCount),
      'basis': serializer.toJson<String?>(basis),
    };
  }

  SplitShareRow copyWith({
    int? id,
    int? billId,
    String? label,
    int? count,
    int? amountEachPaise,
    bool? isMe,
    int? paidCount,
    Value<String?> basis = const Value.absent(),
  }) => SplitShareRow(
    id: id ?? this.id,
    billId: billId ?? this.billId,
    label: label ?? this.label,
    count: count ?? this.count,
    amountEachPaise: amountEachPaise ?? this.amountEachPaise,
    isMe: isMe ?? this.isMe,
    paidCount: paidCount ?? this.paidCount,
    basis: basis.present ? basis.value : this.basis,
  );
  SplitShareRow copyWithCompanion(SplitSharesCompanion data) {
    return SplitShareRow(
      id: data.id.present ? data.id.value : this.id,
      billId: data.billId.present ? data.billId.value : this.billId,
      label: data.label.present ? data.label.value : this.label,
      count: data.count.present ? data.count.value : this.count,
      amountEachPaise: data.amountEachPaise.present
          ? data.amountEachPaise.value
          : this.amountEachPaise,
      isMe: data.isMe.present ? data.isMe.value : this.isMe,
      paidCount: data.paidCount.present ? data.paidCount.value : this.paidCount,
      basis: data.basis.present ? data.basis.value : this.basis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SplitShareRow(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('label: $label, ')
          ..write('count: $count, ')
          ..write('amountEachPaise: $amountEachPaise, ')
          ..write('isMe: $isMe, ')
          ..write('paidCount: $paidCount, ')
          ..write('basis: $basis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    billId,
    label,
    count,
    amountEachPaise,
    isMe,
    paidCount,
    basis,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SplitShareRow &&
          other.id == this.id &&
          other.billId == this.billId &&
          other.label == this.label &&
          other.count == this.count &&
          other.amountEachPaise == this.amountEachPaise &&
          other.isMe == this.isMe &&
          other.paidCount == this.paidCount &&
          other.basis == this.basis);
}

class SplitSharesCompanion extends UpdateCompanion<SplitShareRow> {
  final Value<int> id;
  final Value<int> billId;
  final Value<String> label;
  final Value<int> count;
  final Value<int> amountEachPaise;
  final Value<bool> isMe;
  final Value<int> paidCount;
  final Value<String?> basis;
  const SplitSharesCompanion({
    this.id = const Value.absent(),
    this.billId = const Value.absent(),
    this.label = const Value.absent(),
    this.count = const Value.absent(),
    this.amountEachPaise = const Value.absent(),
    this.isMe = const Value.absent(),
    this.paidCount = const Value.absent(),
    this.basis = const Value.absent(),
  });
  SplitSharesCompanion.insert({
    this.id = const Value.absent(),
    required int billId,
    required String label,
    this.count = const Value.absent(),
    required int amountEachPaise,
    this.isMe = const Value.absent(),
    this.paidCount = const Value.absent(),
    this.basis = const Value.absent(),
  }) : billId = Value(billId),
       label = Value(label),
       amountEachPaise = Value(amountEachPaise);
  static Insertable<SplitShareRow> custom({
    Expression<int>? id,
    Expression<int>? billId,
    Expression<String>? label,
    Expression<int>? count,
    Expression<int>? amountEachPaise,
    Expression<bool>? isMe,
    Expression<int>? paidCount,
    Expression<String>? basis,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (billId != null) 'bill_id': billId,
      if (label != null) 'label': label,
      if (count != null) 'count': count,
      if (amountEachPaise != null) 'amount_each_paise': amountEachPaise,
      if (isMe != null) 'is_me': isMe,
      if (paidCount != null) 'paid_count': paidCount,
      if (basis != null) 'basis': basis,
    });
  }

  SplitSharesCompanion copyWith({
    Value<int>? id,
    Value<int>? billId,
    Value<String>? label,
    Value<int>? count,
    Value<int>? amountEachPaise,
    Value<bool>? isMe,
    Value<int>? paidCount,
    Value<String?>? basis,
  }) {
    return SplitSharesCompanion(
      id: id ?? this.id,
      billId: billId ?? this.billId,
      label: label ?? this.label,
      count: count ?? this.count,
      amountEachPaise: amountEachPaise ?? this.amountEachPaise,
      isMe: isMe ?? this.isMe,
      paidCount: paidCount ?? this.paidCount,
      basis: basis ?? this.basis,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (billId.present) {
      map['bill_id'] = Variable<int>(billId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (amountEachPaise.present) {
      map['amount_each_paise'] = Variable<int>(amountEachPaise.value);
    }
    if (isMe.present) {
      map['is_me'] = Variable<bool>(isMe.value);
    }
    if (paidCount.present) {
      map['paid_count'] = Variable<int>(paidCount.value);
    }
    if (basis.present) {
      map['basis'] = Variable<String>(basis.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SplitSharesCompanion(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('label: $label, ')
          ..write('count: $count, ')
          ..write('amountEachPaise: $amountEachPaise, ')
          ..write('isMe: $isMe, ')
          ..write('paidCount: $paidCount, ')
          ..write('basis: $basis')
          ..write(')'))
        .toString();
  }
}

class $PaymentsTable extends Payments
    with TableInfo<$PaymentsTable, PaymentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _payeeIdMeta = const VerificationMeta(
    'payeeId',
  );
  @override
  late final GeneratedColumn<int> payeeId = GeneratedColumn<int>(
    'payee_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES payees (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _payeeNameMeta = const VerificationMeta(
    'payeeName',
  );
  @override
  late final GeneratedColumn<String> payeeName = GeneratedColumn<String>(
    'payee_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mySharePaiseMeta = const VerificationMeta(
    'mySharePaise',
  );
  @override
  late final GeneratedColumn<int> mySharePaise = GeneratedColumn<int>(
    'my_share_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<DateTime> paidAt = GeneratedColumn<DateTime>(
    'paid_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeLabelMeta = const VerificationMeta(
    'placeLabel',
  );
  @override
  late final GeneratedColumn<String> placeLabel = GeneratedColumn<String>(
    'place_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawQrMeta = const VerificationMeta('rawQr');
  @override
  late final GeneratedColumn<String> rawQr = GeneratedColumn<String>(
    'raw_qr',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _upiAppMeta = const VerificationMeta('upiApp');
  @override
  late final GeneratedColumn<String> upiApp = GeneratedColumn<String>(
    'upi_app',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _handoffMethodMeta = const VerificationMeta(
    'handoffMethod',
  );
  @override
  late final GeneratedColumn<String> handoffMethod = GeneratedColumn<String>(
    'handoff_method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refundOfIdMeta = const VerificationMeta(
    'refundOfId',
  );
  @override
  late final GeneratedColumn<int> refundOfId = GeneratedColumn<int>(
    'refund_of_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES payments (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _settlesShareIdMeta = const VerificationMeta(
    'settlesShareId',
  );
  @override
  late final GeneratedColumn<int> settlesShareId = GeneratedColumn<int>(
    'settles_share_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES split_shares (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _importRefMeta = const VerificationMeta(
    'importRef',
  );
  @override
  late final GeneratedColumn<String> importRef = GeneratedColumn<String>(
    'import_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detailsDismissedMeta = const VerificationMeta(
    'detailsDismissed',
  );
  @override
  late final GeneratedColumn<bool> detailsDismissed = GeneratedColumn<bool>(
    'details_dismissed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("details_dismissed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    payeeId,
    payeeName,
    amountPaise,
    mySharePaise,
    method,
    status,
    paidAt,
    note,
    lat,
    lng,
    placeLabel,
    photoPath,
    rawQr,
    upiApp,
    handoffMethod,
    refundOfId,
    settlesShareId,
    importRef,
    detailsDismissed,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('payee_id')) {
      context.handle(
        _payeeIdMeta,
        payeeId.isAcceptableOrUnknown(data['payee_id']!, _payeeIdMeta),
      );
    }
    if (data.containsKey('payee_name')) {
      context.handle(
        _payeeNameMeta,
        payeeName.isAcceptableOrUnknown(data['payee_name']!, _payeeNameMeta),
      );
    } else if (isInserting) {
      context.missing(_payeeNameMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('my_share_paise')) {
      context.handle(
        _mySharePaiseMeta,
        mySharePaise.isAcceptableOrUnknown(
          data['my_share_paise']!,
          _mySharePaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mySharePaiseMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('paid_at')) {
      context.handle(
        _paidAtMeta,
        paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta),
      );
    } else if (isInserting) {
      context.missing(_paidAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    }
    if (data.containsKey('place_label')) {
      context.handle(
        _placeLabelMeta,
        placeLabel.isAcceptableOrUnknown(data['place_label']!, _placeLabelMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('raw_qr')) {
      context.handle(
        _rawQrMeta,
        rawQr.isAcceptableOrUnknown(data['raw_qr']!, _rawQrMeta),
      );
    }
    if (data.containsKey('upi_app')) {
      context.handle(
        _upiAppMeta,
        upiApp.isAcceptableOrUnknown(data['upi_app']!, _upiAppMeta),
      );
    }
    if (data.containsKey('handoff_method')) {
      context.handle(
        _handoffMethodMeta,
        handoffMethod.isAcceptableOrUnknown(
          data['handoff_method']!,
          _handoffMethodMeta,
        ),
      );
    }
    if (data.containsKey('refund_of_id')) {
      context.handle(
        _refundOfIdMeta,
        refundOfId.isAcceptableOrUnknown(
          data['refund_of_id']!,
          _refundOfIdMeta,
        ),
      );
    }
    if (data.containsKey('settles_share_id')) {
      context.handle(
        _settlesShareIdMeta,
        settlesShareId.isAcceptableOrUnknown(
          data['settles_share_id']!,
          _settlesShareIdMeta,
        ),
      );
    }
    if (data.containsKey('import_ref')) {
      context.handle(
        _importRefMeta,
        importRef.isAcceptableOrUnknown(data['import_ref']!, _importRefMeta),
      );
    }
    if (data.containsKey('details_dismissed')) {
      context.handle(
        _detailsDismissedMeta,
        detailsDismissed.isAcceptableOrUnknown(
          data['details_dismissed']!,
          _detailsDismissedMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      payeeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payee_id'],
      ),
      payeeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payee_name'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      mySharePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}my_share_paise'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paid_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      ),
      placeLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_label'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      rawQr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_qr'],
      ),
      upiApp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upi_app'],
      ),
      handoffMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}handoff_method'],
      ),
      refundOfId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}refund_of_id'],
      ),
      settlesShareId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}settles_share_id'],
      ),
      importRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}import_ref'],
      ),
      detailsDismissed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}details_dismissed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PaymentsTable createAlias(String alias) {
    return $PaymentsTable(attachedDatabase, alias);
  }
}

class PaymentRow extends DataClass implements Insertable<PaymentRow> {
  final int id;
  final int? payeeId;

  /// The payee's name when the payment was made, so history never changes
  /// if the payee is renamed.
  final String payeeName;
  final int amountPaise;
  final int mySharePaise;
  final String method;
  final String status;
  final DateTime paidAt;
  final String? note;
  final double? lat;
  final double? lng;
  final String? placeLabel;
  final String? photoPath;
  final String? rawQr;
  final String? upiApp;

  /// How the UPI app was opened (link, open_app, …), for later analysis of
  /// which handoff works.
  final String? handoffMethod;
  final int? refundOfId;
  final int? settlesShareId;

  /// Set on a payment that came from, or was matched to, a line of an
  /// imported statement: the line's UPI reference ("upi:…") or another key.
  /// A line whose key is already here is not imported again.
  final String? importRef;
  final bool detailsDismissed;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Set when deleted; the row is purged after the undo window.
  final DateTime? deletedAt;
  const PaymentRow({
    required this.id,
    this.payeeId,
    required this.payeeName,
    required this.amountPaise,
    required this.mySharePaise,
    required this.method,
    required this.status,
    required this.paidAt,
    this.note,
    this.lat,
    this.lng,
    this.placeLabel,
    this.photoPath,
    this.rawQr,
    this.upiApp,
    this.handoffMethod,
    this.refundOfId,
    this.settlesShareId,
    this.importRef,
    required this.detailsDismissed,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || payeeId != null) {
      map['payee_id'] = Variable<int>(payeeId);
    }
    map['payee_name'] = Variable<String>(payeeName);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['my_share_paise'] = Variable<int>(mySharePaise);
    map['method'] = Variable<String>(method);
    map['status'] = Variable<String>(status);
    map['paid_at'] = Variable<DateTime>(paidAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    if (!nullToAbsent || placeLabel != null) {
      map['place_label'] = Variable<String>(placeLabel);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    if (!nullToAbsent || rawQr != null) {
      map['raw_qr'] = Variable<String>(rawQr);
    }
    if (!nullToAbsent || upiApp != null) {
      map['upi_app'] = Variable<String>(upiApp);
    }
    if (!nullToAbsent || handoffMethod != null) {
      map['handoff_method'] = Variable<String>(handoffMethod);
    }
    if (!nullToAbsent || refundOfId != null) {
      map['refund_of_id'] = Variable<int>(refundOfId);
    }
    if (!nullToAbsent || settlesShareId != null) {
      map['settles_share_id'] = Variable<int>(settlesShareId);
    }
    if (!nullToAbsent || importRef != null) {
      map['import_ref'] = Variable<String>(importRef);
    }
    map['details_dismissed'] = Variable<bool>(detailsDismissed);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PaymentsCompanion toCompanion(bool nullToAbsent) {
    return PaymentsCompanion(
      id: Value(id),
      payeeId: payeeId == null && nullToAbsent
          ? const Value.absent()
          : Value(payeeId),
      payeeName: Value(payeeName),
      amountPaise: Value(amountPaise),
      mySharePaise: Value(mySharePaise),
      method: Value(method),
      status: Value(status),
      paidAt: Value(paidAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      placeLabel: placeLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(placeLabel),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      rawQr: rawQr == null && nullToAbsent
          ? const Value.absent()
          : Value(rawQr),
      upiApp: upiApp == null && nullToAbsent
          ? const Value.absent()
          : Value(upiApp),
      handoffMethod: handoffMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(handoffMethod),
      refundOfId: refundOfId == null && nullToAbsent
          ? const Value.absent()
          : Value(refundOfId),
      settlesShareId: settlesShareId == null && nullToAbsent
          ? const Value.absent()
          : Value(settlesShareId),
      importRef: importRef == null && nullToAbsent
          ? const Value.absent()
          : Value(importRef),
      detailsDismissed: Value(detailsDismissed),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PaymentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentRow(
      id: serializer.fromJson<int>(json['id']),
      payeeId: serializer.fromJson<int?>(json['payeeId']),
      payeeName: serializer.fromJson<String>(json['payeeName']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      mySharePaise: serializer.fromJson<int>(json['mySharePaise']),
      method: serializer.fromJson<String>(json['method']),
      status: serializer.fromJson<String>(json['status']),
      paidAt: serializer.fromJson<DateTime>(json['paidAt']),
      note: serializer.fromJson<String?>(json['note']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      placeLabel: serializer.fromJson<String?>(json['placeLabel']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      rawQr: serializer.fromJson<String?>(json['rawQr']),
      upiApp: serializer.fromJson<String?>(json['upiApp']),
      handoffMethod: serializer.fromJson<String?>(json['handoffMethod']),
      refundOfId: serializer.fromJson<int?>(json['refundOfId']),
      settlesShareId: serializer.fromJson<int?>(json['settlesShareId']),
      importRef: serializer.fromJson<String?>(json['importRef']),
      detailsDismissed: serializer.fromJson<bool>(json['detailsDismissed']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'payeeId': serializer.toJson<int?>(payeeId),
      'payeeName': serializer.toJson<String>(payeeName),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'mySharePaise': serializer.toJson<int>(mySharePaise),
      'method': serializer.toJson<String>(method),
      'status': serializer.toJson<String>(status),
      'paidAt': serializer.toJson<DateTime>(paidAt),
      'note': serializer.toJson<String?>(note),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'placeLabel': serializer.toJson<String?>(placeLabel),
      'photoPath': serializer.toJson<String?>(photoPath),
      'rawQr': serializer.toJson<String?>(rawQr),
      'upiApp': serializer.toJson<String?>(upiApp),
      'handoffMethod': serializer.toJson<String?>(handoffMethod),
      'refundOfId': serializer.toJson<int?>(refundOfId),
      'settlesShareId': serializer.toJson<int?>(settlesShareId),
      'importRef': serializer.toJson<String?>(importRef),
      'detailsDismissed': serializer.toJson<bool>(detailsDismissed),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  PaymentRow copyWith({
    int? id,
    Value<int?> payeeId = const Value.absent(),
    String? payeeName,
    int? amountPaise,
    int? mySharePaise,
    String? method,
    String? status,
    DateTime? paidAt,
    Value<String?> note = const Value.absent(),
    Value<double?> lat = const Value.absent(),
    Value<double?> lng = const Value.absent(),
    Value<String?> placeLabel = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    Value<String?> rawQr = const Value.absent(),
    Value<String?> upiApp = const Value.absent(),
    Value<String?> handoffMethod = const Value.absent(),
    Value<int?> refundOfId = const Value.absent(),
    Value<int?> settlesShareId = const Value.absent(),
    Value<String?> importRef = const Value.absent(),
    bool? detailsDismissed,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => PaymentRow(
    id: id ?? this.id,
    payeeId: payeeId.present ? payeeId.value : this.payeeId,
    payeeName: payeeName ?? this.payeeName,
    amountPaise: amountPaise ?? this.amountPaise,
    mySharePaise: mySharePaise ?? this.mySharePaise,
    method: method ?? this.method,
    status: status ?? this.status,
    paidAt: paidAt ?? this.paidAt,
    note: note.present ? note.value : this.note,
    lat: lat.present ? lat.value : this.lat,
    lng: lng.present ? lng.value : this.lng,
    placeLabel: placeLabel.present ? placeLabel.value : this.placeLabel,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    rawQr: rawQr.present ? rawQr.value : this.rawQr,
    upiApp: upiApp.present ? upiApp.value : this.upiApp,
    handoffMethod: handoffMethod.present
        ? handoffMethod.value
        : this.handoffMethod,
    refundOfId: refundOfId.present ? refundOfId.value : this.refundOfId,
    settlesShareId: settlesShareId.present
        ? settlesShareId.value
        : this.settlesShareId,
    importRef: importRef.present ? importRef.value : this.importRef,
    detailsDismissed: detailsDismissed ?? this.detailsDismissed,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PaymentRow copyWithCompanion(PaymentsCompanion data) {
    return PaymentRow(
      id: data.id.present ? data.id.value : this.id,
      payeeId: data.payeeId.present ? data.payeeId.value : this.payeeId,
      payeeName: data.payeeName.present ? data.payeeName.value : this.payeeName,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      mySharePaise: data.mySharePaise.present
          ? data.mySharePaise.value
          : this.mySharePaise,
      method: data.method.present ? data.method.value : this.method,
      status: data.status.present ? data.status.value : this.status,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      note: data.note.present ? data.note.value : this.note,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      placeLabel: data.placeLabel.present
          ? data.placeLabel.value
          : this.placeLabel,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      rawQr: data.rawQr.present ? data.rawQr.value : this.rawQr,
      upiApp: data.upiApp.present ? data.upiApp.value : this.upiApp,
      handoffMethod: data.handoffMethod.present
          ? data.handoffMethod.value
          : this.handoffMethod,
      refundOfId: data.refundOfId.present
          ? data.refundOfId.value
          : this.refundOfId,
      settlesShareId: data.settlesShareId.present
          ? data.settlesShareId.value
          : this.settlesShareId,
      importRef: data.importRef.present ? data.importRef.value : this.importRef,
      detailsDismissed: data.detailsDismissed.present
          ? data.detailsDismissed.value
          : this.detailsDismissed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentRow(')
          ..write('id: $id, ')
          ..write('payeeId: $payeeId, ')
          ..write('payeeName: $payeeName, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('mySharePaise: $mySharePaise, ')
          ..write('method: $method, ')
          ..write('status: $status, ')
          ..write('paidAt: $paidAt, ')
          ..write('note: $note, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('placeLabel: $placeLabel, ')
          ..write('photoPath: $photoPath, ')
          ..write('rawQr: $rawQr, ')
          ..write('upiApp: $upiApp, ')
          ..write('handoffMethod: $handoffMethod, ')
          ..write('refundOfId: $refundOfId, ')
          ..write('settlesShareId: $settlesShareId, ')
          ..write('importRef: $importRef, ')
          ..write('detailsDismissed: $detailsDismissed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    payeeId,
    payeeName,
    amountPaise,
    mySharePaise,
    method,
    status,
    paidAt,
    note,
    lat,
    lng,
    placeLabel,
    photoPath,
    rawQr,
    upiApp,
    handoffMethod,
    refundOfId,
    settlesShareId,
    importRef,
    detailsDismissed,
    createdAt,
    updatedAt,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentRow &&
          other.id == this.id &&
          other.payeeId == this.payeeId &&
          other.payeeName == this.payeeName &&
          other.amountPaise == this.amountPaise &&
          other.mySharePaise == this.mySharePaise &&
          other.method == this.method &&
          other.status == this.status &&
          other.paidAt == this.paidAt &&
          other.note == this.note &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.placeLabel == this.placeLabel &&
          other.photoPath == this.photoPath &&
          other.rawQr == this.rawQr &&
          other.upiApp == this.upiApp &&
          other.handoffMethod == this.handoffMethod &&
          other.refundOfId == this.refundOfId &&
          other.settlesShareId == this.settlesShareId &&
          other.importRef == this.importRef &&
          other.detailsDismissed == this.detailsDismissed &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PaymentsCompanion extends UpdateCompanion<PaymentRow> {
  final Value<int> id;
  final Value<int?> payeeId;
  final Value<String> payeeName;
  final Value<int> amountPaise;
  final Value<int> mySharePaise;
  final Value<String> method;
  final Value<String> status;
  final Value<DateTime> paidAt;
  final Value<String?> note;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<String?> placeLabel;
  final Value<String?> photoPath;
  final Value<String?> rawQr;
  final Value<String?> upiApp;
  final Value<String?> handoffMethod;
  final Value<int?> refundOfId;
  final Value<int?> settlesShareId;
  final Value<String?> importRef;
  final Value<bool> detailsDismissed;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  const PaymentsCompanion({
    this.id = const Value.absent(),
    this.payeeId = const Value.absent(),
    this.payeeName = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.mySharePaise = const Value.absent(),
    this.method = const Value.absent(),
    this.status = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.note = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.placeLabel = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.rawQr = const Value.absent(),
    this.upiApp = const Value.absent(),
    this.handoffMethod = const Value.absent(),
    this.refundOfId = const Value.absent(),
    this.settlesShareId = const Value.absent(),
    this.importRef = const Value.absent(),
    this.detailsDismissed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  });
  PaymentsCompanion.insert({
    this.id = const Value.absent(),
    this.payeeId = const Value.absent(),
    required String payeeName,
    required int amountPaise,
    required int mySharePaise,
    required String method,
    required String status,
    required DateTime paidAt,
    this.note = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.placeLabel = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.rawQr = const Value.absent(),
    this.upiApp = const Value.absent(),
    this.handoffMethod = const Value.absent(),
    this.refundOfId = const Value.absent(),
    this.settlesShareId = const Value.absent(),
    this.importRef = const Value.absent(),
    this.detailsDismissed = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
  }) : payeeName = Value(payeeName),
       amountPaise = Value(amountPaise),
       mySharePaise = Value(mySharePaise),
       method = Value(method),
       status = Value(status),
       paidAt = Value(paidAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PaymentRow> custom({
    Expression<int>? id,
    Expression<int>? payeeId,
    Expression<String>? payeeName,
    Expression<int>? amountPaise,
    Expression<int>? mySharePaise,
    Expression<String>? method,
    Expression<String>? status,
    Expression<DateTime>? paidAt,
    Expression<String>? note,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<String>? placeLabel,
    Expression<String>? photoPath,
    Expression<String>? rawQr,
    Expression<String>? upiApp,
    Expression<String>? handoffMethod,
    Expression<int>? refundOfId,
    Expression<int>? settlesShareId,
    Expression<String>? importRef,
    Expression<bool>? detailsDismissed,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payeeId != null) 'payee_id': payeeId,
      if (payeeName != null) 'payee_name': payeeName,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (mySharePaise != null) 'my_share_paise': mySharePaise,
      if (method != null) 'method': method,
      if (status != null) 'status': status,
      if (paidAt != null) 'paid_at': paidAt,
      if (note != null) 'note': note,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (placeLabel != null) 'place_label': placeLabel,
      if (photoPath != null) 'photo_path': photoPath,
      if (rawQr != null) 'raw_qr': rawQr,
      if (upiApp != null) 'upi_app': upiApp,
      if (handoffMethod != null) 'handoff_method': handoffMethod,
      if (refundOfId != null) 'refund_of_id': refundOfId,
      if (settlesShareId != null) 'settles_share_id': settlesShareId,
      if (importRef != null) 'import_ref': importRef,
      if (detailsDismissed != null) 'details_dismissed': detailsDismissed,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
    });
  }

  PaymentsCompanion copyWith({
    Value<int>? id,
    Value<int?>? payeeId,
    Value<String>? payeeName,
    Value<int>? amountPaise,
    Value<int>? mySharePaise,
    Value<String>? method,
    Value<String>? status,
    Value<DateTime>? paidAt,
    Value<String?>? note,
    Value<double?>? lat,
    Value<double?>? lng,
    Value<String?>? placeLabel,
    Value<String?>? photoPath,
    Value<String?>? rawQr,
    Value<String?>? upiApp,
    Value<String?>? handoffMethod,
    Value<int?>? refundOfId,
    Value<int?>? settlesShareId,
    Value<String?>? importRef,
    Value<bool>? detailsDismissed,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
  }) {
    return PaymentsCompanion(
      id: id ?? this.id,
      payeeId: payeeId ?? this.payeeId,
      payeeName: payeeName ?? this.payeeName,
      amountPaise: amountPaise ?? this.amountPaise,
      mySharePaise: mySharePaise ?? this.mySharePaise,
      method: method ?? this.method,
      status: status ?? this.status,
      paidAt: paidAt ?? this.paidAt,
      note: note ?? this.note,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      placeLabel: placeLabel ?? this.placeLabel,
      photoPath: photoPath ?? this.photoPath,
      rawQr: rawQr ?? this.rawQr,
      upiApp: upiApp ?? this.upiApp,
      handoffMethod: handoffMethod ?? this.handoffMethod,
      refundOfId: refundOfId ?? this.refundOfId,
      settlesShareId: settlesShareId ?? this.settlesShareId,
      importRef: importRef ?? this.importRef,
      detailsDismissed: detailsDismissed ?? this.detailsDismissed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (payeeId.present) {
      map['payee_id'] = Variable<int>(payeeId.value);
    }
    if (payeeName.present) {
      map['payee_name'] = Variable<String>(payeeName.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (mySharePaise.present) {
      map['my_share_paise'] = Variable<int>(mySharePaise.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<DateTime>(paidAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (placeLabel.present) {
      map['place_label'] = Variable<String>(placeLabel.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (rawQr.present) {
      map['raw_qr'] = Variable<String>(rawQr.value);
    }
    if (upiApp.present) {
      map['upi_app'] = Variable<String>(upiApp.value);
    }
    if (handoffMethod.present) {
      map['handoff_method'] = Variable<String>(handoffMethod.value);
    }
    if (refundOfId.present) {
      map['refund_of_id'] = Variable<int>(refundOfId.value);
    }
    if (settlesShareId.present) {
      map['settles_share_id'] = Variable<int>(settlesShareId.value);
    }
    if (importRef.present) {
      map['import_ref'] = Variable<String>(importRef.value);
    }
    if (detailsDismissed.present) {
      map['details_dismissed'] = Variable<bool>(detailsDismissed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentsCompanion(')
          ..write('id: $id, ')
          ..write('payeeId: $payeeId, ')
          ..write('payeeName: $payeeName, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('mySharePaise: $mySharePaise, ')
          ..write('method: $method, ')
          ..write('status: $status, ')
          ..write('paidAt: $paidAt, ')
          ..write('note: $note, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('placeLabel: $placeLabel, ')
          ..write('photoPath: $photoPath, ')
          ..write('rawQr: $rawQr, ')
          ..write('upiApp: $upiApp, ')
          ..write('handoffMethod: $handoffMethod, ')
          ..write('refundOfId: $refundOfId, ')
          ..write('settlesShareId: $settlesShareId, ')
          ..write('importRef: $importRef, ')
          ..write('detailsDismissed: $detailsDismissed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }
}

class $PaymentTagsTable extends PaymentTags
    with TableInfo<$PaymentTagsTable, PaymentTagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _paymentIdMeta = const VerificationMeta(
    'paymentId',
  );
  @override
  late final GeneratedColumn<int> paymentId = GeneratedColumn<int>(
    'payment_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES payments (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tags (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [paymentId, tagId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payment_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentTagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('payment_id')) {
      context.handle(
        _paymentIdMeta,
        paymentId.isAcceptableOrUnknown(data['payment_id']!, _paymentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_paymentIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {paymentId, tagId};
  @override
  PaymentTagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentTagRow(
      paymentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payment_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tag_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $PaymentTagsTable createAlias(String alias) {
    return $PaymentTagsTable(attachedDatabase, alias);
  }
}

class PaymentTagRow extends DataClass implements Insertable<PaymentTagRow> {
  final int paymentId;
  final int tagId;

  /// 0 is the primary tag, used for budgets.
  final int position;
  const PaymentTagRow({
    required this.paymentId,
    required this.tagId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['payment_id'] = Variable<int>(paymentId);
    map['tag_id'] = Variable<int>(tagId);
    map['position'] = Variable<int>(position);
    return map;
  }

  PaymentTagsCompanion toCompanion(bool nullToAbsent) {
    return PaymentTagsCompanion(
      paymentId: Value(paymentId),
      tagId: Value(tagId),
      position: Value(position),
    );
  }

  factory PaymentTagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentTagRow(
      paymentId: serializer.fromJson<int>(json['paymentId']),
      tagId: serializer.fromJson<int>(json['tagId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'paymentId': serializer.toJson<int>(paymentId),
      'tagId': serializer.toJson<int>(tagId),
      'position': serializer.toJson<int>(position),
    };
  }

  PaymentTagRow copyWith({int? paymentId, int? tagId, int? position}) =>
      PaymentTagRow(
        paymentId: paymentId ?? this.paymentId,
        tagId: tagId ?? this.tagId,
        position: position ?? this.position,
      );
  PaymentTagRow copyWithCompanion(PaymentTagsCompanion data) {
    return PaymentTagRow(
      paymentId: data.paymentId.present ? data.paymentId.value : this.paymentId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentTagRow(')
          ..write('paymentId: $paymentId, ')
          ..write('tagId: $tagId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(paymentId, tagId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentTagRow &&
          other.paymentId == this.paymentId &&
          other.tagId == this.tagId &&
          other.position == this.position);
}

class PaymentTagsCompanion extends UpdateCompanion<PaymentTagRow> {
  final Value<int> paymentId;
  final Value<int> tagId;
  final Value<int> position;
  final Value<int> rowid;
  const PaymentTagsCompanion({
    this.paymentId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentTagsCompanion.insert({
    required int paymentId,
    required int tagId,
    required int position,
    this.rowid = const Value.absent(),
  }) : paymentId = Value(paymentId),
       tagId = Value(tagId),
       position = Value(position);
  static Insertable<PaymentTagRow> custom({
    Expression<int>? paymentId,
    Expression<int>? tagId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (paymentId != null) 'payment_id': paymentId,
      if (tagId != null) 'tag_id': tagId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentTagsCompanion copyWith({
    Value<int>? paymentId,
    Value<int>? tagId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return PaymentTagsCompanion(
      paymentId: paymentId ?? this.paymentId,
      tagId: tagId ?? this.tagId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (paymentId.present) {
      map['payment_id'] = Variable<int>(paymentId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentTagsCompanion(')
          ..write('paymentId: $paymentId, ')
          ..write('tagId: $tagId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BillItemsTable extends BillItems
    with TableInfo<$BillItemsTable, BillItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _billIdMeta = const VerificationMeta('billId');
  @override
  late final GeneratedColumn<int> billId = GeneratedColumn<int>(
    'bill_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bills (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<int> qty = GeneratedColumn<int>(
    'qty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _pricePaiseMeta = const VerificationMeta(
    'pricePaise',
  );
  @override
  late final GeneratedColumn<int> pricePaise = GeneratedColumn<int>(
    'price_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, billId, name, qty, pricePaise];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bill_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bill_id')) {
      context.handle(
        _billIdMeta,
        billId.isAcceptableOrUnknown(data['bill_id']!, _billIdMeta),
      );
    } else if (isInserting) {
      context.missing(_billIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('qty')) {
      context.handle(
        _qtyMeta,
        qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta),
      );
    }
    if (data.containsKey('price_paise')) {
      context.handle(
        _pricePaiseMeta,
        pricePaise.isAcceptableOrUnknown(data['price_paise']!, _pricePaiseMeta),
      );
    } else if (isInserting) {
      context.missing(_pricePaiseMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BillItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      billId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bill_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qty'],
      )!,
      pricePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_paise'],
      )!,
    );
  }

  @override
  $BillItemsTable createAlias(String alias) {
    return $BillItemsTable(attachedDatabase, alias);
  }
}

class BillItemRow extends DataClass implements Insertable<BillItemRow> {
  final int id;
  final int billId;
  final String name;
  final int qty;
  final int pricePaise;
  const BillItemRow({
    required this.id,
    required this.billId,
    required this.name,
    required this.qty,
    required this.pricePaise,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bill_id'] = Variable<int>(billId);
    map['name'] = Variable<String>(name);
    map['qty'] = Variable<int>(qty);
    map['price_paise'] = Variable<int>(pricePaise);
    return map;
  }

  BillItemsCompanion toCompanion(bool nullToAbsent) {
    return BillItemsCompanion(
      id: Value(id),
      billId: Value(billId),
      name: Value(name),
      qty: Value(qty),
      pricePaise: Value(pricePaise),
    );
  }

  factory BillItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillItemRow(
      id: serializer.fromJson<int>(json['id']),
      billId: serializer.fromJson<int>(json['billId']),
      name: serializer.fromJson<String>(json['name']),
      qty: serializer.fromJson<int>(json['qty']),
      pricePaise: serializer.fromJson<int>(json['pricePaise']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'billId': serializer.toJson<int>(billId),
      'name': serializer.toJson<String>(name),
      'qty': serializer.toJson<int>(qty),
      'pricePaise': serializer.toJson<int>(pricePaise),
    };
  }

  BillItemRow copyWith({
    int? id,
    int? billId,
    String? name,
    int? qty,
    int? pricePaise,
  }) => BillItemRow(
    id: id ?? this.id,
    billId: billId ?? this.billId,
    name: name ?? this.name,
    qty: qty ?? this.qty,
    pricePaise: pricePaise ?? this.pricePaise,
  );
  BillItemRow copyWithCompanion(BillItemsCompanion data) {
    return BillItemRow(
      id: data.id.present ? data.id.value : this.id,
      billId: data.billId.present ? data.billId.value : this.billId,
      name: data.name.present ? data.name.value : this.name,
      qty: data.qty.present ? data.qty.value : this.qty,
      pricePaise: data.pricePaise.present
          ? data.pricePaise.value
          : this.pricePaise,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillItemRow(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('name: $name, ')
          ..write('qty: $qty, ')
          ..write('pricePaise: $pricePaise')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, billId, name, qty, pricePaise);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillItemRow &&
          other.id == this.id &&
          other.billId == this.billId &&
          other.name == this.name &&
          other.qty == this.qty &&
          other.pricePaise == this.pricePaise);
}

class BillItemsCompanion extends UpdateCompanion<BillItemRow> {
  final Value<int> id;
  final Value<int> billId;
  final Value<String> name;
  final Value<int> qty;
  final Value<int> pricePaise;
  const BillItemsCompanion({
    this.id = const Value.absent(),
    this.billId = const Value.absent(),
    this.name = const Value.absent(),
    this.qty = const Value.absent(),
    this.pricePaise = const Value.absent(),
  });
  BillItemsCompanion.insert({
    this.id = const Value.absent(),
    required int billId,
    required String name,
    this.qty = const Value.absent(),
    required int pricePaise,
  }) : billId = Value(billId),
       name = Value(name),
       pricePaise = Value(pricePaise);
  static Insertable<BillItemRow> custom({
    Expression<int>? id,
    Expression<int>? billId,
    Expression<String>? name,
    Expression<int>? qty,
    Expression<int>? pricePaise,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (billId != null) 'bill_id': billId,
      if (name != null) 'name': name,
      if (qty != null) 'qty': qty,
      if (pricePaise != null) 'price_paise': pricePaise,
    });
  }

  BillItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? billId,
    Value<String>? name,
    Value<int>? qty,
    Value<int>? pricePaise,
  }) {
    return BillItemsCompanion(
      id: id ?? this.id,
      billId: billId ?? this.billId,
      name: name ?? this.name,
      qty: qty ?? this.qty,
      pricePaise: pricePaise ?? this.pricePaise,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (billId.present) {
      map['bill_id'] = Variable<int>(billId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (qty.present) {
      map['qty'] = Variable<int>(qty.value);
    }
    if (pricePaise.present) {
      map['price_paise'] = Variable<int>(pricePaise.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillItemsCompanion(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('name: $name, ')
          ..write('qty: $qty, ')
          ..write('pricePaise: $pricePaise')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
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
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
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

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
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
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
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
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $PayeesTable payees = $PayeesTable(this);
  late final $BillsTable bills = $BillsTable(this);
  late final $SplitSharesTable splitShares = $SplitSharesTable(this);
  late final $PaymentsTable payments = $PaymentsTable(this);
  late final $PaymentTagsTable paymentTags = $PaymentTagsTable(this);
  late final $BillItemsTable billItems = $BillItemsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final Index paymentsPaidAt = Index(
    'payments_paid_at',
    'CREATE INDEX payments_paid_at ON payments (paid_at)',
  );
  late final Index paymentsStatus = Index(
    'payments_status',
    'CREATE INDEX payments_status ON payments (status)',
  );
  late final Index paymentsRefundOf = Index(
    'payments_refund_of',
    'CREATE INDEX payments_refund_of ON payments (refund_of_id)',
  );
  late final Index paymentsImportRef = Index(
    'payments_import_ref',
    'CREATE INDEX payments_import_ref ON payments (import_ref)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    tags,
    payees,
    bills,
    splitShares,
    payments,
    paymentTags,
    billItems,
    settings,
    paymentsPaidAt,
    paymentsStatus,
    paymentsRefundOf,
    paymentsImportRef,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('payees', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'payments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bills', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bills',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('split_shares', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'payees',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('payments', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'payments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('payments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'split_shares',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('payments', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'payments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('payment_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('payment_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bills',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bill_items', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$TagsTableCreateCompanionBuilder = TagsCompanion Function({
  Value<int> id,
  required String name,
  required int colour,
  required String icon,
  Value<int?> monthlyLimitPaise,
  Value<bool> archived,
  Value<int> sortOrder,
});
typedef $$TagsTableUpdateCompanionBuilder = TagsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> colour,
  Value<String> icon,
  Value<int?> monthlyLimitPaise,
  Value<bool> archived,
  Value<int> sortOrder,
});

final class $$TagsTableReferences
    extends BaseReferences<_$AppDatabase, $TagsTable, TagRow> {
  $$TagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PayeesTable, List<PayeeRow>> _payeesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.payees,
    aliasName: 'tags__id__payees__last_tag_id',
  );

  $$PayeesTableProcessedTableManager get payeesRefs {
    final manager = $$PayeesTableTableManager(
      $_db,
      $_db.payees,
    ).filter((f) => f.lastTagId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_payeesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PaymentTagsTable, List<PaymentTagRow>>
  _paymentTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.paymentTags,
    aliasName: 'tags__id__payment_tags__tag_id',
  );

  $$PaymentTagsTableProcessedTableManager get paymentTagsRefs {
    final manager = $$PaymentTagsTableTableManager(
      $_db,
      $_db.paymentTags,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyLimitPaise => $composableBuilder(
    column: $table.monthlyLimitPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> payeesRefs(
    Expression<bool> Function($$PayeesTableFilterComposer f) f,
  ) {
    final $$PayeesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payees,
      getReferencedColumn: (t) => t.lastTagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PayeesTableFilterComposer(
            $db: $db,
            $table: $db.payees,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> paymentTagsRefs(
    Expression<bool> Function($$PaymentTagsTableFilterComposer f) f,
  ) {
    final $$PaymentTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paymentTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentTagsTableFilterComposer(
            $db: $db,
            $table: $db.paymentTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyLimitPaise => $composableBuilder(
    column: $table.monthlyLimitPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get monthlyLimitPaise => $composableBuilder(
    column: $table.monthlyLimitPaise,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> payeesRefs<T extends Object>(
    Expression<T> Function($$PayeesTableAnnotationComposer a) f,
  ) {
    final $$PayeesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payees,
      getReferencedColumn: (t) => t.lastTagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PayeesTableAnnotationComposer(
            $db: $db,
            $table: $db.payees,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> paymentTagsRefs<T extends Object>(
    Expression<T> Function($$PaymentTagsTableAnnotationComposer a) f,
  ) {
    final $$PaymentTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paymentTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.paymentTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTable,
          TagRow,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (TagRow, $$TagsTableReferences),
          TagRow,
          PrefetchHooks Function({bool payeesRefs, bool paymentTagsRefs})
        > {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> colour = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int?> monthlyLimitPaise = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => TagsCompanion(
                id: id,
                name: name,
                colour: colour,
                icon: icon,
                monthlyLimitPaise: monthlyLimitPaise,
                archived: archived,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int colour,
                required String icon,
                Value<int?> monthlyLimitPaise = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => TagsCompanion.insert(
                id: id,
                name: name,
                colour: colour,
                icon: icon,
                monthlyLimitPaise: monthlyLimitPaise,
                archived: archived,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagsTable, TagRow>(table),
                  $$TagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({payeesRefs = false, paymentTagsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (payeesRefs) db.payees,
                    if (paymentTagsRefs) db.paymentTags,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (payeesRefs)
                        await $_getPrefetchedDataByColumns<
                          TagRow,
                          $TagsTable,
                          PayeeRow,
                          $PayeesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TagsTableReferences
                              ._payeesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TagsTableReferences(db, table, p0).payeesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'last_tag_id',
                          typedResults: items,
                        ),
                      if (paymentTagsRefs)
                        await $_getPrefetchedDataByColumns<
                          TagRow,
                          $TagsTable,
                          PaymentTagRow,
                          $PaymentTagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TagsTableReferences
                              ._paymentTagsRefsTable(db),
                          managerFromTypedResult: (p0) => $$TagsTableReferences(
                            db,
                            table,
                            p0,
                          ).paymentTagsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'tag_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTable,
      TagRow,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (TagRow, $$TagsTableReferences),
      TagRow,
      PrefetchHooks Function({bool payeesRefs, bool paymentTagsRefs})
    >;
typedef $$PayeesTableCreateCompanionBuilder = PayeesCompanion Function({
  Value<int> id,
  Value<String?> vpa,
  required String displayName,
  Value<String?> merchantCode,
  Value<int?> lastTagId,
  required DateTime createdAt,
});
typedef $$PayeesTableUpdateCompanionBuilder = PayeesCompanion Function({
  Value<int> id,
  Value<String?> vpa,
  Value<String> displayName,
  Value<String?> merchantCode,
  Value<int?> lastTagId,
  Value<DateTime> createdAt,
});

final class $$PayeesTableReferences
    extends BaseReferences<_$AppDatabase, $PayeesTable, PayeeRow> {
  $$PayeesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TagsTable _lastTagIdTable(_$AppDatabase db) =>
      db.tags.createAlias('payees__last_tag_id__tags__id');

  $$TagsTableProcessedTableManager? get lastTagId {
    final $_column = $_itemColumn<int>('last_tag_id');
    if ($_column == null) return null;
    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lastTagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PaymentsTable, List<PaymentRow>>
  _paymentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.payments,
    aliasName: 'payees__id__payments__payee_id',
  );

  $$PaymentsTableProcessedTableManager get paymentsRefs {
    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.payeeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PayeesTableFilterComposer
    extends Composer<_$AppDatabase, $PayeesTable> {
  $$PayeesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vpa => $composableBuilder(
    column: $table.vpa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get merchantCode => $composableBuilder(
    column: $table.merchantCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TagsTableFilterComposer get lastTagId {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lastTagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> paymentsRefs(
    Expression<bool> Function($$PaymentsTableFilterComposer f) f,
  ) {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.payeeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PayeesTableOrderingComposer
    extends Composer<_$AppDatabase, $PayeesTable> {
  $$PayeesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vpa => $composableBuilder(
    column: $table.vpa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get merchantCode => $composableBuilder(
    column: $table.merchantCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TagsTableOrderingComposer get lastTagId {
    final $$TagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lastTagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableOrderingComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PayeesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PayeesTable> {
  $$PayeesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vpa =>
      $composableBuilder(column: $table.vpa, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get merchantCode => $composableBuilder(
    column: $table.merchantCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$TagsTableAnnotationComposer get lastTagId {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lastTagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> paymentsRefs<T extends Object>(
    Expression<T> Function($$PaymentsTableAnnotationComposer a) f,
  ) {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.payeeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PayeesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PayeesTable,
          PayeeRow,
          $$PayeesTableFilterComposer,
          $$PayeesTableOrderingComposer,
          $$PayeesTableAnnotationComposer,
          $$PayeesTableCreateCompanionBuilder,
          $$PayeesTableUpdateCompanionBuilder,
          (PayeeRow, $$PayeesTableReferences),
          PayeeRow,
          PrefetchHooks Function({bool lastTagId, bool paymentsRefs})
        > {
  $$PayeesTableTableManager(_$AppDatabase db, $PayeesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PayeesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PayeesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PayeesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> vpa = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> merchantCode = const Value.absent(),
                Value<int?> lastTagId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PayeesCompanion(
                id: id,
                vpa: vpa,
                displayName: displayName,
                merchantCode: merchantCode,
                lastTagId: lastTagId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> vpa = const Value.absent(),
                required String displayName,
                Value<String?> merchantCode = const Value.absent(),
                Value<int?> lastTagId = const Value.absent(),
                required DateTime createdAt,
              }) => PayeesCompanion.insert(
                id: id,
                vpa: vpa,
                displayName: displayName,
                merchantCode: merchantCode,
                lastTagId: lastTagId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PayeesTable, PayeeRow>(table),
                  $$PayeesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lastTagId = false, paymentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (paymentsRefs) db.payments],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lastTagId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lastTagId,
                        referencedTable: $$PayeesTableReferences
                            ._lastTagIdTable(db),
                        referencedColumn: $$PayeesTableReferences
                            ._lastTagIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (paymentsRefs)
                    await $_getPrefetchedDataByColumns<
                      PayeeRow,
                      $PayeesTable,
                      PaymentRow,
                      $PaymentsTable
                    >(
                      currentTable: table,
                      referencedTable: $$PayeesTableReferences
                          ._paymentsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PayeesTableReferences(db, table, p0).paymentsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'payee_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PayeesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PayeesTable,
      PayeeRow,
      $$PayeesTableFilterComposer,
      $$PayeesTableOrderingComposer,
      $$PayeesTableAnnotationComposer,
      $$PayeesTableCreateCompanionBuilder,
      $$PayeesTableUpdateCompanionBuilder,
      (PayeeRow, $$PayeesTableReferences),
      PayeeRow,
      PrefetchHooks Function({bool lastTagId, bool paymentsRefs})
    >;
typedef $$BillsTableCreateCompanionBuilder = BillsCompanion Function({
  Value<int> id,
  Value<int?> paymentId,
  Value<String> payer,
  Value<String?> payerName,
  Value<String?> title,
  Value<String?> photoPath,
  Value<String?> ocrText,
  Value<int> subtotalPaise,
  Value<int> taxPaise,
  Value<int> servicePaise,
  required int totalPaise,
  Value<String?> instruction,
  Value<int> headcount,
  Value<bool> mismatchOpen,
  required DateTime createdAt,
});
typedef $$BillsTableUpdateCompanionBuilder = BillsCompanion Function({
  Value<int> id,
  Value<int?> paymentId,
  Value<String> payer,
  Value<String?> payerName,
  Value<String?> title,
  Value<String?> photoPath,
  Value<String?> ocrText,
  Value<int> subtotalPaise,
  Value<int> taxPaise,
  Value<int> servicePaise,
  Value<int> totalPaise,
  Value<String?> instruction,
  Value<int> headcount,
  Value<bool> mismatchOpen,
  Value<DateTime> createdAt,
});

final class $$BillsTableReferences
    extends BaseReferences<_$AppDatabase, $BillsTable, BillRow> {
  $$BillsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PaymentsTable _paymentIdTable(_$AppDatabase db) =>
      db.payments.createAlias('bills__payment_id__payments__id');

  $$PaymentsTableProcessedTableManager? get paymentId {
    final $_column = $_itemColumn<int>('payment_id');
    if ($_column == null) return null;
    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_paymentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SplitSharesTable, List<SplitShareRow>>
  _splitSharesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.splitShares,
    aliasName: 'bills__id__split_shares__bill_id',
  );

  $$SplitSharesTableProcessedTableManager get splitSharesRefs {
    final manager = $$SplitSharesTableTableManager(
      $_db,
      $_db.splitShares,
    ).filter((f) => f.billId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_splitSharesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BillItemsTable, List<BillItemRow>>
  _billItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.billItems,
    aliasName: 'bills__id__bill_items__bill_id',
  );

  $$BillItemsTableProcessedTableManager get billItemsRefs {
    final manager = $$BillItemsTableTableManager(
      $_db,
      $_db.billItems,
    ).filter((f) => f.billId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_billItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BillsTableFilterComposer extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payer => $composableBuilder(
    column: $table.payer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payerName => $composableBuilder(
    column: $table.payerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ocrText => $composableBuilder(
    column: $table.ocrText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subtotalPaise => $composableBuilder(
    column: $table.subtotalPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taxPaise => $composableBuilder(
    column: $table.taxPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get servicePaise => $composableBuilder(
    column: $table.servicePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPaise => $composableBuilder(
    column: $table.totalPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instruction => $composableBuilder(
    column: $table.instruction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get headcount => $composableBuilder(
    column: $table.headcount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get mismatchOpen => $composableBuilder(
    column: $table.mismatchOpen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PaymentsTableFilterComposer get paymentId {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> splitSharesRefs(
    Expression<bool> Function($$SplitSharesTableFilterComposer f) f,
  ) {
    final $$SplitSharesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.splitShares,
      getReferencedColumn: (t) => t.billId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitSharesTableFilterComposer(
            $db: $db,
            $table: $db.splitShares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> billItemsRefs(
    Expression<bool> Function($$BillItemsTableFilterComposer f) f,
  ) {
    final $$BillItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billItems,
      getReferencedColumn: (t) => t.billId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillItemsTableFilterComposer(
            $db: $db,
            $table: $db.billItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BillsTableOrderingComposer
    extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payer => $composableBuilder(
    column: $table.payer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payerName => $composableBuilder(
    column: $table.payerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ocrText => $composableBuilder(
    column: $table.ocrText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subtotalPaise => $composableBuilder(
    column: $table.subtotalPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxPaise => $composableBuilder(
    column: $table.taxPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get servicePaise => $composableBuilder(
    column: $table.servicePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPaise => $composableBuilder(
    column: $table.totalPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instruction => $composableBuilder(
    column: $table.instruction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get headcount => $composableBuilder(
    column: $table.headcount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get mismatchOpen => $composableBuilder(
    column: $table.mismatchOpen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PaymentsTableOrderingComposer get paymentId {
    final $$PaymentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableOrderingComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payer =>
      $composableBuilder(column: $table.payer, builder: (column) => column);

  GeneratedColumn<String> get payerName =>
      $composableBuilder(column: $table.payerName, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get ocrText =>
      $composableBuilder(column: $table.ocrText, builder: (column) => column);

  GeneratedColumn<int> get subtotalPaise => $composableBuilder(
    column: $table.subtotalPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get taxPaise =>
      $composableBuilder(column: $table.taxPaise, builder: (column) => column);

  GeneratedColumn<int> get servicePaise => $composableBuilder(
    column: $table.servicePaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalPaise => $composableBuilder(
    column: $table.totalPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get instruction => $composableBuilder(
    column: $table.instruction,
    builder: (column) => column,
  );

  GeneratedColumn<int> get headcount =>
      $composableBuilder(column: $table.headcount, builder: (column) => column);

  GeneratedColumn<bool> get mismatchOpen => $composableBuilder(
    column: $table.mismatchOpen,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PaymentsTableAnnotationComposer get paymentId {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> splitSharesRefs<T extends Object>(
    Expression<T> Function($$SplitSharesTableAnnotationComposer a) f,
  ) {
    final $$SplitSharesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.splitShares,
      getReferencedColumn: (t) => t.billId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitSharesTableAnnotationComposer(
            $db: $db,
            $table: $db.splitShares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> billItemsRefs<T extends Object>(
    Expression<T> Function($$BillItemsTableAnnotationComposer a) f,
  ) {
    final $$BillItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billItems,
      getReferencedColumn: (t) => t.billId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.billItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BillsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillsTable,
          BillRow,
          $$BillsTableFilterComposer,
          $$BillsTableOrderingComposer,
          $$BillsTableAnnotationComposer,
          $$BillsTableCreateCompanionBuilder,
          $$BillsTableUpdateCompanionBuilder,
          (BillRow, $$BillsTableReferences),
          BillRow,
          PrefetchHooks Function({
            bool paymentId,
            bool splitSharesRefs,
            bool billItemsRefs,
          })
        > {
  $$BillsTableTableManager(_$AppDatabase db, $BillsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> paymentId = const Value.absent(),
                Value<String> payer = const Value.absent(),
                Value<String?> payerName = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> ocrText = const Value.absent(),
                Value<int> subtotalPaise = const Value.absent(),
                Value<int> taxPaise = const Value.absent(),
                Value<int> servicePaise = const Value.absent(),
                Value<int> totalPaise = const Value.absent(),
                Value<String?> instruction = const Value.absent(),
                Value<int> headcount = const Value.absent(),
                Value<bool> mismatchOpen = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BillsCompanion(
                id: id,
                paymentId: paymentId,
                payer: payer,
                payerName: payerName,
                title: title,
                photoPath: photoPath,
                ocrText: ocrText,
                subtotalPaise: subtotalPaise,
                taxPaise: taxPaise,
                servicePaise: servicePaise,
                totalPaise: totalPaise,
                instruction: instruction,
                headcount: headcount,
                mismatchOpen: mismatchOpen,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> paymentId = const Value.absent(),
                Value<String> payer = const Value.absent(),
                Value<String?> payerName = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> ocrText = const Value.absent(),
                Value<int> subtotalPaise = const Value.absent(),
                Value<int> taxPaise = const Value.absent(),
                Value<int> servicePaise = const Value.absent(),
                required int totalPaise,
                Value<String?> instruction = const Value.absent(),
                Value<int> headcount = const Value.absent(),
                Value<bool> mismatchOpen = const Value.absent(),
                required DateTime createdAt,
              }) => BillsCompanion.insert(
                id: id,
                paymentId: paymentId,
                payer: payer,
                payerName: payerName,
                title: title,
                photoPath: photoPath,
                ocrText: ocrText,
                subtotalPaise: subtotalPaise,
                taxPaise: taxPaise,
                servicePaise: servicePaise,
                totalPaise: totalPaise,
                instruction: instruction,
                headcount: headcount,
                mismatchOpen: mismatchOpen,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillsTable, BillRow>(table),
                  $$BillsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                paymentId = false,
                splitSharesRefs = false,
                billItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (splitSharesRefs) db.splitShares,
                    if (billItemsRefs) db.billItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (paymentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.paymentId,
                            referencedTable: $$BillsTableReferences
                                ._paymentIdTable(db),
                            referencedColumn: $$BillsTableReferences
                                ._paymentIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (splitSharesRefs)
                        await $_getPrefetchedDataByColumns<
                          BillRow,
                          $BillsTable,
                          SplitShareRow,
                          $SplitSharesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BillsTableReferences
                              ._splitSharesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BillsTableReferences(
                                db,
                                table,
                                p0,
                              ).splitSharesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bill_id',
                          typedResults: items,
                        ),
                      if (billItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          BillRow,
                          $BillsTable,
                          BillItemRow,
                          $BillItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BillsTableReferences
                              ._billItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BillsTableReferences(
                                db,
                                table,
                                p0,
                              ).billItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bill_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BillsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillsTable,
      BillRow,
      $$BillsTableFilterComposer,
      $$BillsTableOrderingComposer,
      $$BillsTableAnnotationComposer,
      $$BillsTableCreateCompanionBuilder,
      $$BillsTableUpdateCompanionBuilder,
      (BillRow, $$BillsTableReferences),
      BillRow,
      PrefetchHooks Function({
        bool paymentId,
        bool splitSharesRefs,
        bool billItemsRefs,
      })
    >;
typedef $$SplitSharesTableCreateCompanionBuilder =
    SplitSharesCompanion Function({
      Value<int> id,
      required int billId,
      required String label,
      Value<int> count,
      required int amountEachPaise,
      Value<bool> isMe,
      Value<int> paidCount,
      Value<String?> basis,
    });
typedef $$SplitSharesTableUpdateCompanionBuilder =
    SplitSharesCompanion Function({
      Value<int> id,
      Value<int> billId,
      Value<String> label,
      Value<int> count,
      Value<int> amountEachPaise,
      Value<bool> isMe,
      Value<int> paidCount,
      Value<String?> basis,
    });

final class $$SplitSharesTableReferences
    extends BaseReferences<_$AppDatabase, $SplitSharesTable, SplitShareRow> {
  $$SplitSharesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BillsTable _billIdTable(_$AppDatabase db) =>
      db.bills.createAlias('split_shares__bill_id__bills__id');

  $$BillsTableProcessedTableManager get billId {
    final $_column = $_itemColumn<int>('bill_id')!;

    final manager = $$BillsTableTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_billIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PaymentsTable, List<PaymentRow>>
  _paymentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.payments,
    aliasName: 'split_shares__id__payments__settles_share_id',
  );

  $$PaymentsTableProcessedTableManager get paymentsRefs {
    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.settlesShareId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SplitSharesTableFilterComposer
    extends Composer<_$AppDatabase, $SplitSharesTable> {
  $$SplitSharesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountEachPaise => $composableBuilder(
    column: $table.amountEachPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMe => $composableBuilder(
    column: $table.isMe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paidCount => $composableBuilder(
    column: $table.paidCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get basis => $composableBuilder(
    column: $table.basis,
    builder: (column) => ColumnFilters(column),
  );

  $$BillsTableFilterComposer get billId {
    final $$BillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> paymentsRefs(
    Expression<bool> Function($$PaymentsTableFilterComposer f) f,
  ) {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.settlesShareId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SplitSharesTableOrderingComposer
    extends Composer<_$AppDatabase, $SplitSharesTable> {
  $$SplitSharesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountEachPaise => $composableBuilder(
    column: $table.amountEachPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMe => $composableBuilder(
    column: $table.isMe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidCount => $composableBuilder(
    column: $table.paidCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get basis => $composableBuilder(
    column: $table.basis,
    builder: (column) => ColumnOrderings(column),
  );

  $$BillsTableOrderingComposer get billId {
    final $$BillsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableOrderingComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SplitSharesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SplitSharesTable> {
  $$SplitSharesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<int> get amountEachPaise => $composableBuilder(
    column: $table.amountEachPaise,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMe =>
      $composableBuilder(column: $table.isMe, builder: (column) => column);

  GeneratedColumn<int> get paidCount =>
      $composableBuilder(column: $table.paidCount, builder: (column) => column);

  GeneratedColumn<String> get basis =>
      $composableBuilder(column: $table.basis, builder: (column) => column);

  $$BillsTableAnnotationComposer get billId {
    final $$BillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> paymentsRefs<T extends Object>(
    Expression<T> Function($$PaymentsTableAnnotationComposer a) f,
  ) {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.settlesShareId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SplitSharesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SplitSharesTable,
          SplitShareRow,
          $$SplitSharesTableFilterComposer,
          $$SplitSharesTableOrderingComposer,
          $$SplitSharesTableAnnotationComposer,
          $$SplitSharesTableCreateCompanionBuilder,
          $$SplitSharesTableUpdateCompanionBuilder,
          (SplitShareRow, $$SplitSharesTableReferences),
          SplitShareRow,
          PrefetchHooks Function({bool billId, bool paymentsRefs})
        > {
  $$SplitSharesTableTableManager(_$AppDatabase db, $SplitSharesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SplitSharesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SplitSharesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SplitSharesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> billId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> amountEachPaise = const Value.absent(),
                Value<bool> isMe = const Value.absent(),
                Value<int> paidCount = const Value.absent(),
                Value<String?> basis = const Value.absent(),
              }) => SplitSharesCompanion(
                id: id,
                billId: billId,
                label: label,
                count: count,
                amountEachPaise: amountEachPaise,
                isMe: isMe,
                paidCount: paidCount,
                basis: basis,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int billId,
                required String label,
                Value<int> count = const Value.absent(),
                required int amountEachPaise,
                Value<bool> isMe = const Value.absent(),
                Value<int> paidCount = const Value.absent(),
                Value<String?> basis = const Value.absent(),
              }) => SplitSharesCompanion.insert(
                id: id,
                billId: billId,
                label: label,
                count: count,
                amountEachPaise: amountEachPaise,
                isMe: isMe,
                paidCount: paidCount,
                basis: basis,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SplitSharesTable, SplitShareRow>(table),
                  $$SplitSharesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({billId = false, paymentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (paymentsRefs) db.payments],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (billId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.billId,
                        referencedTable: $$SplitSharesTableReferences
                            ._billIdTable(db),
                        referencedColumn: $$SplitSharesTableReferences
                            ._billIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (paymentsRefs)
                    await $_getPrefetchedDataByColumns<
                      SplitShareRow,
                      $SplitSharesTable,
                      PaymentRow,
                      $PaymentsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SplitSharesTableReferences
                          ._paymentsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SplitSharesTableReferences(
                            db,
                            table,
                            p0,
                          ).paymentsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'settles_share_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SplitSharesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SplitSharesTable,
      SplitShareRow,
      $$SplitSharesTableFilterComposer,
      $$SplitSharesTableOrderingComposer,
      $$SplitSharesTableAnnotationComposer,
      $$SplitSharesTableCreateCompanionBuilder,
      $$SplitSharesTableUpdateCompanionBuilder,
      (SplitShareRow, $$SplitSharesTableReferences),
      SplitShareRow,
      PrefetchHooks Function({bool billId, bool paymentsRefs})
    >;
typedef $$PaymentsTableCreateCompanionBuilder = PaymentsCompanion Function({
  Value<int> id,
  Value<int?> payeeId,
  required String payeeName,
  required int amountPaise,
  required int mySharePaise,
  required String method,
  required String status,
  required DateTime paidAt,
  Value<String?> note,
  Value<double?> lat,
  Value<double?> lng,
  Value<String?> placeLabel,
  Value<String?> photoPath,
  Value<String?> rawQr,
  Value<String?> upiApp,
  Value<String?> handoffMethod,
  Value<int?> refundOfId,
  Value<int?> settlesShareId,
  Value<String?> importRef,
  Value<bool> detailsDismissed,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
});
typedef $$PaymentsTableUpdateCompanionBuilder = PaymentsCompanion Function({
  Value<int> id,
  Value<int?> payeeId,
  Value<String> payeeName,
  Value<int> amountPaise,
  Value<int> mySharePaise,
  Value<String> method,
  Value<String> status,
  Value<DateTime> paidAt,
  Value<String?> note,
  Value<double?> lat,
  Value<double?> lng,
  Value<String?> placeLabel,
  Value<String?> photoPath,
  Value<String?> rawQr,
  Value<String?> upiApp,
  Value<String?> handoffMethod,
  Value<int?> refundOfId,
  Value<int?> settlesShareId,
  Value<String?> importRef,
  Value<bool> detailsDismissed,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
});

final class $$PaymentsTableReferences
    extends BaseReferences<_$AppDatabase, $PaymentsTable, PaymentRow> {
  $$PaymentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PayeesTable _payeeIdTable(_$AppDatabase db) =>
      db.payees.createAlias('payments__payee_id__payees__id');

  $$PayeesTableProcessedTableManager? get payeeId {
    final $_column = $_itemColumn<int>('payee_id');
    if ($_column == null) return null;
    final manager = $$PayeesTableTableManager(
      $_db,
      $_db.payees,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_payeeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PaymentsTable _refundOfIdTable(_$AppDatabase db) =>
      db.payments.createAlias('payments__refund_of_id__payments__id');

  $$PaymentsTableProcessedTableManager? get refundOfId {
    final $_column = $_itemColumn<int>('refund_of_id');
    if ($_column == null) return null;
    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_refundOfIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SplitSharesTable _settlesShareIdTable(_$AppDatabase db) => db
      .splitShares
      .createAlias('payments__settles_share_id__split_shares__id');

  $$SplitSharesTableProcessedTableManager? get settlesShareId {
    final $_column = $_itemColumn<int>('settles_share_id');
    if ($_column == null) return null;
    final manager = $$SplitSharesTableTableManager(
      $_db,
      $_db.splitShares,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_settlesShareIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$BillsTable, List<BillRow>> _billsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.bills,
    aliasName: 'payments__id__bills__payment_id',
  );

  $$BillsTableProcessedTableManager get billsRefs {
    final manager = $$BillsTableTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.paymentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_billsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PaymentTagsTable, List<PaymentTagRow>>
  _paymentTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.paymentTags,
    aliasName: 'payments__id__payment_tags__payment_id',
  );

  $$PaymentTagsTableProcessedTableManager get paymentTagsRefs {
    final manager = $$PaymentTagsTableTableManager(
      $_db,
      $_db.paymentTags,
    ).filter((f) => f.paymentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payeeName => $composableBuilder(
    column: $table.payeeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mySharePaise => $composableBuilder(
    column: $table.mySharePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placeLabel => $composableBuilder(
    column: $table.placeLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawQr => $composableBuilder(
    column: $table.rawQr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get upiApp => $composableBuilder(
    column: $table.upiApp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get handoffMethod => $composableBuilder(
    column: $table.handoffMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get importRef => $composableBuilder(
    column: $table.importRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get detailsDismissed => $composableBuilder(
    column: $table.detailsDismissed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PayeesTableFilterComposer get payeeId {
    final $$PayeesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payeeId,
      referencedTable: $db.payees,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PayeesTableFilterComposer(
            $db: $db,
            $table: $db.payees,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaymentsTableFilterComposer get refundOfId {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refundOfId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SplitSharesTableFilterComposer get settlesShareId {
    final $$SplitSharesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.settlesShareId,
      referencedTable: $db.splitShares,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitSharesTableFilterComposer(
            $db: $db,
            $table: $db.splitShares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> billsRefs(
    Expression<bool> Function($$BillsTableFilterComposer f) f,
  ) {
    final $$BillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.paymentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> paymentTagsRefs(
    Expression<bool> Function($$PaymentTagsTableFilterComposer f) f,
  ) {
    final $$PaymentTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paymentTags,
      getReferencedColumn: (t) => t.paymentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentTagsTableFilterComposer(
            $db: $db,
            $table: $db.paymentTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payeeName => $composableBuilder(
    column: $table.payeeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mySharePaise => $composableBuilder(
    column: $table.mySharePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placeLabel => $composableBuilder(
    column: $table.placeLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawQr => $composableBuilder(
    column: $table.rawQr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get upiApp => $composableBuilder(
    column: $table.upiApp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get handoffMethod => $composableBuilder(
    column: $table.handoffMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get importRef => $composableBuilder(
    column: $table.importRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get detailsDismissed => $composableBuilder(
    column: $table.detailsDismissed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PayeesTableOrderingComposer get payeeId {
    final $$PayeesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payeeId,
      referencedTable: $db.payees,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PayeesTableOrderingComposer(
            $db: $db,
            $table: $db.payees,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaymentsTableOrderingComposer get refundOfId {
    final $$PaymentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refundOfId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableOrderingComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SplitSharesTableOrderingComposer get settlesShareId {
    final $$SplitSharesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.settlesShareId,
      referencedTable: $db.splitShares,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitSharesTableOrderingComposer(
            $db: $db,
            $table: $db.splitShares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payeeName =>
      $composableBuilder(column: $table.payeeName, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get mySharePaise => $composableBuilder(
    column: $table.mySharePaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<String> get placeLabel => $composableBuilder(
    column: $table.placeLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get rawQr =>
      $composableBuilder(column: $table.rawQr, builder: (column) => column);

  GeneratedColumn<String> get upiApp =>
      $composableBuilder(column: $table.upiApp, builder: (column) => column);

  GeneratedColumn<String> get handoffMethod => $composableBuilder(
    column: $table.handoffMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get importRef =>
      $composableBuilder(column: $table.importRef, builder: (column) => column);

  GeneratedColumn<bool> get detailsDismissed => $composableBuilder(
    column: $table.detailsDismissed,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$PayeesTableAnnotationComposer get payeeId {
    final $$PayeesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payeeId,
      referencedTable: $db.payees,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PayeesTableAnnotationComposer(
            $db: $db,
            $table: $db.payees,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaymentsTableAnnotationComposer get refundOfId {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refundOfId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SplitSharesTableAnnotationComposer get settlesShareId {
    final $$SplitSharesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.settlesShareId,
      referencedTable: $db.splitShares,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitSharesTableAnnotationComposer(
            $db: $db,
            $table: $db.splitShares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> billsRefs<T extends Object>(
    Expression<T> Function($$BillsTableAnnotationComposer a) f,
  ) {
    final $$BillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.paymentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> paymentTagsRefs<T extends Object>(
    Expression<T> Function($$PaymentTagsTableAnnotationComposer a) f,
  ) {
    final $$PaymentTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paymentTags,
      getReferencedColumn: (t) => t.paymentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.paymentTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PaymentsTable,
          PaymentRow,
          $$PaymentsTableFilterComposer,
          $$PaymentsTableOrderingComposer,
          $$PaymentsTableAnnotationComposer,
          $$PaymentsTableCreateCompanionBuilder,
          $$PaymentsTableUpdateCompanionBuilder,
          (PaymentRow, $$PaymentsTableReferences),
          PaymentRow,
          PrefetchHooks Function({
            bool payeeId,
            bool refundOfId,
            bool settlesShareId,
            bool billsRefs,
            bool paymentTagsRefs,
          })
        > {
  $$PaymentsTableTableManager(_$AppDatabase db, $PaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> payeeId = const Value.absent(),
                Value<String> payeeName = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<int> mySharePaise = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> paidAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<String?> placeLabel = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> rawQr = const Value.absent(),
                Value<String?> upiApp = const Value.absent(),
                Value<String?> handoffMethod = const Value.absent(),
                Value<int?> refundOfId = const Value.absent(),
                Value<int?> settlesShareId = const Value.absent(),
                Value<String?> importRef = const Value.absent(),
                Value<bool> detailsDismissed = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
              }) => PaymentsCompanion(
                id: id,
                payeeId: payeeId,
                payeeName: payeeName,
                amountPaise: amountPaise,
                mySharePaise: mySharePaise,
                method: method,
                status: status,
                paidAt: paidAt,
                note: note,
                lat: lat,
                lng: lng,
                placeLabel: placeLabel,
                photoPath: photoPath,
                rawQr: rawQr,
                upiApp: upiApp,
                handoffMethod: handoffMethod,
                refundOfId: refundOfId,
                settlesShareId: settlesShareId,
                importRef: importRef,
                detailsDismissed: detailsDismissed,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> payeeId = const Value.absent(),
                required String payeeName,
                required int amountPaise,
                required int mySharePaise,
                required String method,
                required String status,
                required DateTime paidAt,
                Value<String?> note = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<String?> placeLabel = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> rawQr = const Value.absent(),
                Value<String?> upiApp = const Value.absent(),
                Value<String?> handoffMethod = const Value.absent(),
                Value<int?> refundOfId = const Value.absent(),
                Value<int?> settlesShareId = const Value.absent(),
                Value<String?> importRef = const Value.absent(),
                Value<bool> detailsDismissed = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
              }) => PaymentsCompanion.insert(
                id: id,
                payeeId: payeeId,
                payeeName: payeeName,
                amountPaise: amountPaise,
                mySharePaise: mySharePaise,
                method: method,
                status: status,
                paidAt: paidAt,
                note: note,
                lat: lat,
                lng: lng,
                placeLabel: placeLabel,
                photoPath: photoPath,
                rawQr: rawQr,
                upiApp: upiApp,
                handoffMethod: handoffMethod,
                refundOfId: refundOfId,
                settlesShareId: settlesShareId,
                importRef: importRef,
                detailsDismissed: detailsDismissed,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaymentsTable, PaymentRow>(table),
                  $$PaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                payeeId = false,
                refundOfId = false,
                settlesShareId = false,
                billsRefs = false,
                paymentTagsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (billsRefs) db.bills,
                    if (paymentTagsRefs) db.paymentTags,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (payeeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.payeeId,
                            referencedTable: $$PaymentsTableReferences
                                ._payeeIdTable(db),
                            referencedColumn: $$PaymentsTableReferences
                                ._payeeIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (refundOfId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.refundOfId,
                            referencedTable: $$PaymentsTableReferences
                                ._refundOfIdTable(db),
                            referencedColumn: $$PaymentsTableReferences
                                ._refundOfIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (settlesShareId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.settlesShareId,
                            referencedTable: $$PaymentsTableReferences
                                ._settlesShareIdTable(db),
                            referencedColumn: $$PaymentsTableReferences
                                ._settlesShareIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (billsRefs)
                        await $_getPrefetchedDataByColumns<
                          PaymentRow,
                          $PaymentsTable,
                          BillRow,
                          $BillsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PaymentsTableReferences
                              ._billsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PaymentsTableReferences(
                                db,
                                table,
                                p0,
                              ).billsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'payment_id',
                          typedResults: items,
                        ),
                      if (paymentTagsRefs)
                        await $_getPrefetchedDataByColumns<
                          PaymentRow,
                          $PaymentsTable,
                          PaymentTagRow,
                          $PaymentTagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PaymentsTableReferences
                              ._paymentTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PaymentsTableReferences(
                                db,
                                table,
                                p0,
                              ).paymentTagsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'payment_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PaymentsTable,
      PaymentRow,
      $$PaymentsTableFilterComposer,
      $$PaymentsTableOrderingComposer,
      $$PaymentsTableAnnotationComposer,
      $$PaymentsTableCreateCompanionBuilder,
      $$PaymentsTableUpdateCompanionBuilder,
      (PaymentRow, $$PaymentsTableReferences),
      PaymentRow,
      PrefetchHooks Function({
        bool payeeId,
        bool refundOfId,
        bool settlesShareId,
        bool billsRefs,
        bool paymentTagsRefs,
      })
    >;
typedef $$PaymentTagsTableCreateCompanionBuilder =
    PaymentTagsCompanion Function({
      required int paymentId,
      required int tagId,
      required int position,
      Value<int> rowid,
    });
typedef $$PaymentTagsTableUpdateCompanionBuilder =
    PaymentTagsCompanion Function({
      Value<int> paymentId,
      Value<int> tagId,
      Value<int> position,
      Value<int> rowid,
    });

final class $$PaymentTagsTableReferences
    extends BaseReferences<_$AppDatabase, $PaymentTagsTable, PaymentTagRow> {
  $$PaymentTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PaymentsTable _paymentIdTable(_$AppDatabase db) =>
      db.payments.createAlias('payment_tags__payment_id__payments__id');

  $$PaymentsTableProcessedTableManager get paymentId {
    final $_column = $_itemColumn<int>('payment_id')!;

    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_paymentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagsTable _tagIdTable(_$AppDatabase db) =>
      db.tags.createAlias('payment_tags__tag_id__tags__id');

  $$TagsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<int>('tag_id')!;

    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PaymentTagsTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentTagsTable> {
  $$PaymentTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$PaymentsTableFilterComposer get paymentId {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableFilterComposer get tagId {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentTagsTable> {
  $$PaymentTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$PaymentsTableOrderingComposer get paymentId {
    final $$PaymentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableOrderingComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableOrderingComposer get tagId {
    final $$TagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableOrderingComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentTagsTable> {
  $$PaymentTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$PaymentsTableAnnotationComposer get paymentId {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paymentId,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableAnnotationComposer get tagId {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PaymentTagsTable,
          PaymentTagRow,
          $$PaymentTagsTableFilterComposer,
          $$PaymentTagsTableOrderingComposer,
          $$PaymentTagsTableAnnotationComposer,
          $$PaymentTagsTableCreateCompanionBuilder,
          $$PaymentTagsTableUpdateCompanionBuilder,
          (PaymentTagRow, $$PaymentTagsTableReferences),
          PaymentTagRow,
          PrefetchHooks Function({bool paymentId, bool tagId})
        > {
  $$PaymentTagsTableTableManager(_$AppDatabase db, $PaymentTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> paymentId = const Value.absent(),
                Value<int> tagId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentTagsCompanion(
                paymentId: paymentId,
                tagId: tagId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int paymentId,
                required int tagId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => PaymentTagsCompanion.insert(
                paymentId: paymentId,
                tagId: tagId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaymentTagsTable, PaymentTagRow>(table),
                  $$PaymentTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({paymentId = false, tagId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (paymentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.paymentId,
                        referencedTable: $$PaymentTagsTableReferences
                            ._paymentIdTable(db),
                        referencedColumn: $$PaymentTagsTableReferences
                            ._paymentIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (tagId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tagId,
                        referencedTable: $$PaymentTagsTableReferences
                            ._tagIdTable(db),
                        referencedColumn: $$PaymentTagsTableReferences
                            ._tagIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PaymentTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PaymentTagsTable,
      PaymentTagRow,
      $$PaymentTagsTableFilterComposer,
      $$PaymentTagsTableOrderingComposer,
      $$PaymentTagsTableAnnotationComposer,
      $$PaymentTagsTableCreateCompanionBuilder,
      $$PaymentTagsTableUpdateCompanionBuilder,
      (PaymentTagRow, $$PaymentTagsTableReferences),
      PaymentTagRow,
      PrefetchHooks Function({bool paymentId, bool tagId})
    >;
typedef $$BillItemsTableCreateCompanionBuilder = BillItemsCompanion Function({
  Value<int> id,
  required int billId,
  required String name,
  Value<int> qty,
  required int pricePaise,
});
typedef $$BillItemsTableUpdateCompanionBuilder = BillItemsCompanion Function({
  Value<int> id,
  Value<int> billId,
  Value<String> name,
  Value<int> qty,
  Value<int> pricePaise,
});

final class $$BillItemsTableReferences
    extends BaseReferences<_$AppDatabase, $BillItemsTable, BillItemRow> {
  $$BillItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BillsTable _billIdTable(_$AppDatabase db) =>
      db.bills.createAlias('bill_items__bill_id__bills__id');

  $$BillsTableProcessedTableManager get billId {
    final $_column = $_itemColumn<int>('bill_id')!;

    final manager = $$BillsTableTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_billIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BillItemsTableFilterComposer
    extends Composer<_$AppDatabase, $BillItemsTable> {
  $$BillItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pricePaise => $composableBuilder(
    column: $table.pricePaise,
    builder: (column) => ColumnFilters(column),
  );

  $$BillsTableFilterComposer get billId {
    final $$BillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $BillItemsTable> {
  $$BillItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pricePaise => $composableBuilder(
    column: $table.pricePaise,
    builder: (column) => ColumnOrderings(column),
  );

  $$BillsTableOrderingComposer get billId {
    final $$BillsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableOrderingComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillItemsTable> {
  $$BillItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<int> get pricePaise => $composableBuilder(
    column: $table.pricePaise,
    builder: (column) => column,
  );

  $$BillsTableAnnotationComposer get billId {
    final $$BillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillItemsTable,
          BillItemRow,
          $$BillItemsTableFilterComposer,
          $$BillItemsTableOrderingComposer,
          $$BillItemsTableAnnotationComposer,
          $$BillItemsTableCreateCompanionBuilder,
          $$BillItemsTableUpdateCompanionBuilder,
          (BillItemRow, $$BillItemsTableReferences),
          BillItemRow,
          PrefetchHooks Function({bool billId})
        > {
  $$BillItemsTableTableManager(_$AppDatabase db, $BillItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> billId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> qty = const Value.absent(),
                Value<int> pricePaise = const Value.absent(),
              }) => BillItemsCompanion(
                id: id,
                billId: billId,
                name: name,
                qty: qty,
                pricePaise: pricePaise,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int billId,
                required String name,
                Value<int> qty = const Value.absent(),
                required int pricePaise,
              }) => BillItemsCompanion.insert(
                id: id,
                billId: billId,
                name: name,
                qty: qty,
                pricePaise: pricePaise,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillItemsTable, BillItemRow>(table),
                  $$BillItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({billId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (billId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.billId,
                        referencedTable: $$BillItemsTableReferences
                            ._billIdTable(db),
                        referencedColumn: $$BillItemsTableReferences
                            ._billIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BillItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillItemsTable,
      BillItemRow,
      $$BillItemsTableFilterComposer,
      $$BillItemsTableOrderingComposer,
      $$BillItemsTableAnnotationComposer,
      $$BillItemsTableCreateCompanionBuilder,
      $$BillItemsTableUpdateCompanionBuilder,
      (BillItemRow, $$BillItemsTableReferences),
      BillItemRow,
      PrefetchHooks Function({bool billId})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$PayeesTableTableManager get payees =>
      $$PayeesTableTableManager(_db, _db.payees);
  $$BillsTableTableManager get bills =>
      $$BillsTableTableManager(_db, _db.bills);
  $$SplitSharesTableTableManager get splitShares =>
      $$SplitSharesTableTableManager(_db, _db.splitShares);
  $$PaymentsTableTableManager get payments =>
      $$PaymentsTableTableManager(_db, _db.payments);
  $$PaymentTagsTableTableManager get paymentTags =>
      $$PaymentTagsTableTableManager(_db, _db.paymentTags);
  $$BillItemsTableTableManager get billItems =>
      $$BillItemsTableTableManager(_db, _db.billItems);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
