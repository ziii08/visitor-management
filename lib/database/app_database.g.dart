// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $VisitorsTable extends Visitors
    with TableInfo<$VisitorsTable, VisitorData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisitorsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _visitDateTimeMeta = const VerificationMeta(
    'visitDateTime',
  );
  @override
  late final GeneratedColumn<DateTime> visitDateTime =
      GeneratedColumn<DateTime>(
        'visit_date_time',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneNumberMeta = const VerificationMeta(
    'phoneNumber',
  );
  @override
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
    'phone_number',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 8,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _companyMeta = const VerificationMeta(
    'company',
  );
  @override
  late final GeneratedColumn<String> company = GeneratedColumn<String>(
    'company',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 100),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _meetingWithMeta = const VerificationMeta(
    'meetingWith',
  );
  @override
  late final GeneratedColumn<String> meetingWith = GeneratedColumn<String>(
    'meeting_with',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 100),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purposeMeta = const VerificationMeta(
    'purpose',
  );
  @override
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
    'purpose',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 500),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plateNumberMeta = const VerificationMeta(
    'plateNumber',
  );
  @override
  late final GeneratedColumn<String> plateNumber = GeneratedColumn<String>(
    'plate_number',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idTypeMeta = const VerificationMeta('idType');
  @override
  late final GeneratedColumn<String> idType = GeneratedColumn<String>(
    'id_type',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idNumberMeta = const VerificationMeta(
    'idNumber',
  );
  @override
  late final GeneratedColumn<String> idNumber = GeneratedColumn<String>(
    'id_number',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 50),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    visitDateTime,
    name,
    phoneNumber,
    company,
    meetingWith,
    purpose,
    plateNumber,
    idType,
    idNumber,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'visitors';
  @override
  VerificationContext validateIntegrity(
    Insertable<VisitorData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('visit_date_time')) {
      context.handle(
        _visitDateTimeMeta,
        visitDateTime.isAcceptableOrUnknown(
          data['visit_date_time']!,
          _visitDateTimeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_visitDateTimeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone_number')) {
      context.handle(
        _phoneNumberMeta,
        phoneNumber.isAcceptableOrUnknown(
          data['phone_number']!,
          _phoneNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_phoneNumberMeta);
    }
    if (data.containsKey('company')) {
      context.handle(
        _companyMeta,
        company.isAcceptableOrUnknown(data['company']!, _companyMeta),
      );
    }
    if (data.containsKey('meeting_with')) {
      context.handle(
        _meetingWithMeta,
        meetingWith.isAcceptableOrUnknown(
          data['meeting_with']!,
          _meetingWithMeta,
        ),
      );
    }
    if (data.containsKey('purpose')) {
      context.handle(
        _purposeMeta,
        purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta),
      );
    }
    if (data.containsKey('plate_number')) {
      context.handle(
        _plateNumberMeta,
        plateNumber.isAcceptableOrUnknown(
          data['plate_number']!,
          _plateNumberMeta,
        ),
      );
    }
    if (data.containsKey('id_type')) {
      context.handle(
        _idTypeMeta,
        idType.isAcceptableOrUnknown(data['id_type']!, _idTypeMeta),
      );
    }
    if (data.containsKey('id_number')) {
      context.handle(
        _idNumberMeta,
        idNumber.isAcceptableOrUnknown(data['id_number']!, _idNumberMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VisitorData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VisitorData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      visitDateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}visit_date_time'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phoneNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_number'],
      )!,
      company: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company'],
      ),
      meetingWith: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meeting_with'],
      ),
      purpose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purpose'],
      ),
      plateNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plate_number'],
      ),
      idType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_type'],
      ),
      idNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_number'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $VisitorsTable createAlias(String alias) {
    return $VisitorsTable(attachedDatabase, alias);
  }
}

class VisitorData extends DataClass implements Insertable<VisitorData> {
  final int id;
  final DateTime visitDateTime;
  final String name;
  final String phoneNumber;
  final String? company;
  final String? meetingWith;
  final String? purpose;
  final String? plateNumber;
  final String? idType;
  final String? idNumber;
  final DateTime createdAt;
  const VisitorData({
    required this.id,
    required this.visitDateTime,
    required this.name,
    required this.phoneNumber,
    this.company,
    this.meetingWith,
    this.purpose,
    this.plateNumber,
    this.idType,
    this.idNumber,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['visit_date_time'] = Variable<DateTime>(visitDateTime);
    map['name'] = Variable<String>(name);
    map['phone_number'] = Variable<String>(phoneNumber);
    if (!nullToAbsent || company != null) {
      map['company'] = Variable<String>(company);
    }
    if (!nullToAbsent || meetingWith != null) {
      map['meeting_with'] = Variable<String>(meetingWith);
    }
    if (!nullToAbsent || purpose != null) {
      map['purpose'] = Variable<String>(purpose);
    }
    if (!nullToAbsent || plateNumber != null) {
      map['plate_number'] = Variable<String>(plateNumber);
    }
    if (!nullToAbsent || idType != null) {
      map['id_type'] = Variable<String>(idType);
    }
    if (!nullToAbsent || idNumber != null) {
      map['id_number'] = Variable<String>(idNumber);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  VisitorsCompanion toCompanion(bool nullToAbsent) {
    return VisitorsCompanion(
      id: Value(id),
      visitDateTime: Value(visitDateTime),
      name: Value(name),
      phoneNumber: Value(phoneNumber),
      company: company == null && nullToAbsent
          ? const Value.absent()
          : Value(company),
      meetingWith: meetingWith == null && nullToAbsent
          ? const Value.absent()
          : Value(meetingWith),
      purpose: purpose == null && nullToAbsent
          ? const Value.absent()
          : Value(purpose),
      plateNumber: plateNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(plateNumber),
      idType: idType == null && nullToAbsent
          ? const Value.absent()
          : Value(idType),
      idNumber: idNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(idNumber),
      createdAt: Value(createdAt),
    );
  }

  factory VisitorData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VisitorData(
      id: serializer.fromJson<int>(json['id']),
      visitDateTime: serializer.fromJson<DateTime>(json['visitDateTime']),
      name: serializer.fromJson<String>(json['name']),
      phoneNumber: serializer.fromJson<String>(json['phoneNumber']),
      company: serializer.fromJson<String?>(json['company']),
      meetingWith: serializer.fromJson<String?>(json['meetingWith']),
      purpose: serializer.fromJson<String?>(json['purpose']),
      plateNumber: serializer.fromJson<String?>(json['plateNumber']),
      idType: serializer.fromJson<String?>(json['idType']),
      idNumber: serializer.fromJson<String?>(json['idNumber']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'visitDateTime': serializer.toJson<DateTime>(visitDateTime),
      'name': serializer.toJson<String>(name),
      'phoneNumber': serializer.toJson<String>(phoneNumber),
      'company': serializer.toJson<String?>(company),
      'meetingWith': serializer.toJson<String?>(meetingWith),
      'purpose': serializer.toJson<String?>(purpose),
      'plateNumber': serializer.toJson<String?>(plateNumber),
      'idType': serializer.toJson<String?>(idType),
      'idNumber': serializer.toJson<String?>(idNumber),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  VisitorData copyWith({
    int? id,
    DateTime? visitDateTime,
    String? name,
    String? phoneNumber,
    Value<String?> company = const Value.absent(),
    Value<String?> meetingWith = const Value.absent(),
    Value<String?> purpose = const Value.absent(),
    Value<String?> plateNumber = const Value.absent(),
    Value<String?> idType = const Value.absent(),
    Value<String?> idNumber = const Value.absent(),
    DateTime? createdAt,
  }) => VisitorData(
    id: id ?? this.id,
    visitDateTime: visitDateTime ?? this.visitDateTime,
    name: name ?? this.name,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    company: company.present ? company.value : this.company,
    meetingWith: meetingWith.present ? meetingWith.value : this.meetingWith,
    purpose: purpose.present ? purpose.value : this.purpose,
    plateNumber: plateNumber.present ? plateNumber.value : this.plateNumber,
    idType: idType.present ? idType.value : this.idType,
    idNumber: idNumber.present ? idNumber.value : this.idNumber,
    createdAt: createdAt ?? this.createdAt,
  );
  VisitorData copyWithCompanion(VisitorsCompanion data) {
    return VisitorData(
      id: data.id.present ? data.id.value : this.id,
      visitDateTime: data.visitDateTime.present
          ? data.visitDateTime.value
          : this.visitDateTime,
      name: data.name.present ? data.name.value : this.name,
      phoneNumber: data.phoneNumber.present
          ? data.phoneNumber.value
          : this.phoneNumber,
      company: data.company.present ? data.company.value : this.company,
      meetingWith: data.meetingWith.present
          ? data.meetingWith.value
          : this.meetingWith,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      plateNumber: data.plateNumber.present
          ? data.plateNumber.value
          : this.plateNumber,
      idType: data.idType.present ? data.idType.value : this.idType,
      idNumber: data.idNumber.present ? data.idNumber.value : this.idNumber,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VisitorData(')
          ..write('id: $id, ')
          ..write('visitDateTime: $visitDateTime, ')
          ..write('name: $name, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('company: $company, ')
          ..write('meetingWith: $meetingWith, ')
          ..write('purpose: $purpose, ')
          ..write('plateNumber: $plateNumber, ')
          ..write('idType: $idType, ')
          ..write('idNumber: $idNumber, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    visitDateTime,
    name,
    phoneNumber,
    company,
    meetingWith,
    purpose,
    plateNumber,
    idType,
    idNumber,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VisitorData &&
          other.id == this.id &&
          other.visitDateTime == this.visitDateTime &&
          other.name == this.name &&
          other.phoneNumber == this.phoneNumber &&
          other.company == this.company &&
          other.meetingWith == this.meetingWith &&
          other.purpose == this.purpose &&
          other.plateNumber == this.plateNumber &&
          other.idType == this.idType &&
          other.idNumber == this.idNumber &&
          other.createdAt == this.createdAt);
}

class VisitorsCompanion extends UpdateCompanion<VisitorData> {
  final Value<int> id;
  final Value<DateTime> visitDateTime;
  final Value<String> name;
  final Value<String> phoneNumber;
  final Value<String?> company;
  final Value<String?> meetingWith;
  final Value<String?> purpose;
  final Value<String?> plateNumber;
  final Value<String?> idType;
  final Value<String?> idNumber;
  final Value<DateTime> createdAt;
  const VisitorsCompanion({
    this.id = const Value.absent(),
    this.visitDateTime = const Value.absent(),
    this.name = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.company = const Value.absent(),
    this.meetingWith = const Value.absent(),
    this.purpose = const Value.absent(),
    this.plateNumber = const Value.absent(),
    this.idType = const Value.absent(),
    this.idNumber = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  VisitorsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime visitDateTime,
    required String name,
    required String phoneNumber,
    this.company = const Value.absent(),
    this.meetingWith = const Value.absent(),
    this.purpose = const Value.absent(),
    this.plateNumber = const Value.absent(),
    this.idType = const Value.absent(),
    this.idNumber = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : visitDateTime = Value(visitDateTime),
       name = Value(name),
       phoneNumber = Value(phoneNumber);
  static Insertable<VisitorData> custom({
    Expression<int>? id,
    Expression<DateTime>? visitDateTime,
    Expression<String>? name,
    Expression<String>? phoneNumber,
    Expression<String>? company,
    Expression<String>? meetingWith,
    Expression<String>? purpose,
    Expression<String>? plateNumber,
    Expression<String>? idType,
    Expression<String>? idNumber,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (visitDateTime != null) 'visit_date_time': visitDateTime,
      if (name != null) 'name': name,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (company != null) 'company': company,
      if (meetingWith != null) 'meeting_with': meetingWith,
      if (purpose != null) 'purpose': purpose,
      if (plateNumber != null) 'plate_number': plateNumber,
      if (idType != null) 'id_type': idType,
      if (idNumber != null) 'id_number': idNumber,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  VisitorsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? visitDateTime,
    Value<String>? name,
    Value<String>? phoneNumber,
    Value<String?>? company,
    Value<String?>? meetingWith,
    Value<String?>? purpose,
    Value<String?>? plateNumber,
    Value<String?>? idType,
    Value<String?>? idNumber,
    Value<DateTime>? createdAt,
  }) {
    return VisitorsCompanion(
      id: id ?? this.id,
      visitDateTime: visitDateTime ?? this.visitDateTime,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      company: company ?? this.company,
      meetingWith: meetingWith ?? this.meetingWith,
      purpose: purpose ?? this.purpose,
      plateNumber: plateNumber ?? this.plateNumber,
      idType: idType ?? this.idType,
      idNumber: idNumber ?? this.idNumber,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (visitDateTime.present) {
      map['visit_date_time'] = Variable<DateTime>(visitDateTime.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (company.present) {
      map['company'] = Variable<String>(company.value);
    }
    if (meetingWith.present) {
      map['meeting_with'] = Variable<String>(meetingWith.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (plateNumber.present) {
      map['plate_number'] = Variable<String>(plateNumber.value);
    }
    if (idType.present) {
      map['id_type'] = Variable<String>(idType.value);
    }
    if (idNumber.present) {
      map['id_number'] = Variable<String>(idNumber.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VisitorsCompanion(')
          ..write('id: $id, ')
          ..write('visitDateTime: $visitDateTime, ')
          ..write('name: $name, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('company: $company, ')
          ..write('meetingWith: $meetingWith, ')
          ..write('purpose: $purpose, ')
          ..write('plateNumber: $plateNumber, ')
          ..write('idType: $idType, ')
          ..write('idNumber: $idNumber, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $VisitorsTable visitors = $VisitorsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [visitors];
}

typedef $$VisitorsTableCreateCompanionBuilder =
    VisitorsCompanion Function({
      Value<int> id,
      required DateTime visitDateTime,
      required String name,
      required String phoneNumber,
      Value<String?> company,
      Value<String?> meetingWith,
      Value<String?> purpose,
      Value<String?> plateNumber,
      Value<String?> idType,
      Value<String?> idNumber,
      Value<DateTime> createdAt,
    });
typedef $$VisitorsTableUpdateCompanionBuilder =
    VisitorsCompanion Function({
      Value<int> id,
      Value<DateTime> visitDateTime,
      Value<String> name,
      Value<String> phoneNumber,
      Value<String?> company,
      Value<String?> meetingWith,
      Value<String?> purpose,
      Value<String?> plateNumber,
      Value<String?> idType,
      Value<String?> idNumber,
      Value<DateTime> createdAt,
    });

class $$VisitorsTableFilterComposer
    extends Composer<_$AppDatabase, $VisitorsTable> {
  $$VisitorsTableFilterComposer({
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

  ColumnFilters<DateTime> get visitDateTime => $composableBuilder(
    column: $table.visitDateTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get company => $composableBuilder(
    column: $table.company,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meetingWith => $composableBuilder(
    column: $table.meetingWith,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plateNumber => $composableBuilder(
    column: $table.plateNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idType => $composableBuilder(
    column: $table.idType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idNumber => $composableBuilder(
    column: $table.idNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VisitorsTableOrderingComposer
    extends Composer<_$AppDatabase, $VisitorsTable> {
  $$VisitorsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get visitDateTime => $composableBuilder(
    column: $table.visitDateTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get company => $composableBuilder(
    column: $table.company,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meetingWith => $composableBuilder(
    column: $table.meetingWith,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plateNumber => $composableBuilder(
    column: $table.plateNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idType => $composableBuilder(
    column: $table.idType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idNumber => $composableBuilder(
    column: $table.idNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VisitorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VisitorsTable> {
  $$VisitorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get visitDateTime => $composableBuilder(
    column: $table.visitDateTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get company =>
      $composableBuilder(column: $table.company, builder: (column) => column);

  GeneratedColumn<String> get meetingWith => $composableBuilder(
    column: $table.meetingWith,
    builder: (column) => column,
  );

  GeneratedColumn<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => column);

  GeneratedColumn<String> get plateNumber => $composableBuilder(
    column: $table.plateNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idType =>
      $composableBuilder(column: $table.idType, builder: (column) => column);

  GeneratedColumn<String> get idNumber =>
      $composableBuilder(column: $table.idNumber, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$VisitorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VisitorsTable,
          VisitorData,
          $$VisitorsTableFilterComposer,
          $$VisitorsTableOrderingComposer,
          $$VisitorsTableAnnotationComposer,
          $$VisitorsTableCreateCompanionBuilder,
          $$VisitorsTableUpdateCompanionBuilder,
          (
            VisitorData,
            BaseReferences<_$AppDatabase, $VisitorsTable, VisitorData>,
          ),
          VisitorData,
          PrefetchHooks Function()
        > {
  $$VisitorsTableTableManager(_$AppDatabase db, $VisitorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VisitorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VisitorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VisitorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> visitDateTime = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> phoneNumber = const Value.absent(),
                Value<String?> company = const Value.absent(),
                Value<String?> meetingWith = const Value.absent(),
                Value<String?> purpose = const Value.absent(),
                Value<String?> plateNumber = const Value.absent(),
                Value<String?> idType = const Value.absent(),
                Value<String?> idNumber = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => VisitorsCompanion(
                id: id,
                visitDateTime: visitDateTime,
                name: name,
                phoneNumber: phoneNumber,
                company: company,
                meetingWith: meetingWith,
                purpose: purpose,
                plateNumber: plateNumber,
                idType: idType,
                idNumber: idNumber,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime visitDateTime,
                required String name,
                required String phoneNumber,
                Value<String?> company = const Value.absent(),
                Value<String?> meetingWith = const Value.absent(),
                Value<String?> purpose = const Value.absent(),
                Value<String?> plateNumber = const Value.absent(),
                Value<String?> idType = const Value.absent(),
                Value<String?> idNumber = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => VisitorsCompanion.insert(
                id: id,
                visitDateTime: visitDateTime,
                name: name,
                phoneNumber: phoneNumber,
                company: company,
                meetingWith: meetingWith,
                purpose: purpose,
                plateNumber: plateNumber,
                idType: idType,
                idNumber: idNumber,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VisitorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VisitorsTable,
      VisitorData,
      $$VisitorsTableFilterComposer,
      $$VisitorsTableOrderingComposer,
      $$VisitorsTableAnnotationComposer,
      $$VisitorsTableCreateCompanionBuilder,
      $$VisitorsTableUpdateCompanionBuilder,
      (VisitorData, BaseReferences<_$AppDatabase, $VisitorsTable, VisitorData>),
      VisitorData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$VisitorsTableTableManager get visitors =>
      $$VisitorsTableTableManager(_db, _db.visitors);
}
