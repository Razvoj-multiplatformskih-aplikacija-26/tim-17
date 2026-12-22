// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $StoredApplicationsTable extends StoredApplications with TableInfo<$StoredApplicationsTable, StoredApplication> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredApplicationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta('studentId');
  @override
  late final GeneratedColumn<String> studentId = GeneratedColumn<String>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta('contract');
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, studentId, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_applications';
  @override
  VerificationContext validateIntegrity(Insertable<StoredApplication> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('student_id')) {
      context.handle(_studentIdMeta, studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta));
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(_contractMeta, contract.isAcceptableOrUnknown(data['contract']!, _contractMeta));
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredApplication map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredApplication(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      studentId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}student_id'])!,
      contract: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}contract'])!,
    );
  }

  @override
  $StoredApplicationsTable createAlias(String alias) {
    return $StoredApplicationsTable(attachedDatabase, alias);
  }
}

class StoredApplication extends DataClass implements Insertable<StoredApplication> {
  final String id;
  final String studentId;
  final String contract;
  const StoredApplication({required this.id, required this.studentId, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['student_id'] = Variable<String>(studentId);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  StoredApplicationsCompanion toCompanion(bool nullToAbsent) {
    return StoredApplicationsCompanion(id: Value(id), studentId: Value(studentId), contract: Value(contract));
  }

  factory StoredApplication.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredApplication(
      id: serializer.fromJson<String>(json['id']),
      studentId: serializer.fromJson<String>(json['studentId']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'studentId': serializer.toJson<String>(studentId),
      'contract': serializer.toJson<String>(contract),
    };
  }

  StoredApplication copyWith({String? id, String? studentId, String? contract}) =>
      StoredApplication(id: id ?? this.id, studentId: studentId ?? this.studentId, contract: contract ?? this.contract);
  StoredApplication copyWithCompanion(StoredApplicationsCompanion data) {
    return StoredApplication(
      id: data.id.present ? data.id.value : this.id,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredApplication(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, studentId, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredApplication &&
          other.id == this.id &&
          other.studentId == this.studentId &&
          other.contract == this.contract);
}

class StoredApplicationsCompanion extends UpdateCompanion<StoredApplication> {
  final Value<String> id;
  final Value<String> studentId;
  final Value<String> contract;
  final Value<int> rowid;
  const StoredApplicationsCompanion({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredApplicationsCompanion.insert({
    required String id,
    required String studentId,
    required String contract,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       studentId = Value(studentId),
       contract = Value(contract);
  static Insertable<StoredApplication> custom({
    Expression<String>? id,
    Expression<String>? studentId,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentId != null) 'student_id': studentId,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredApplicationsCompanion copyWith({
    Value<String>? id,
    Value<String>? studentId,
    Value<String>? contract,
    Value<int>? rowid,
  }) {
    return StoredApplicationsCompanion(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      contract: contract ?? this.contract,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<String>(studentId.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredApplicationsCompanion(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoredJobsTable extends StoredJobs with TableInfo<$StoredJobsTable, StoredJob> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredJobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta('contract');
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_jobs';
  @override
  VerificationContext validateIntegrity(Insertable<StoredJob> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(_contractMeta, contract.isAcceptableOrUnknown(data['contract']!, _contractMeta));
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredJob map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredJob(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      contract: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}contract'])!,
    );
  }

  @override
  $StoredJobsTable createAlias(String alias) {
    return $StoredJobsTable(attachedDatabase, alias);
  }
}

class StoredJob extends DataClass implements Insertable<StoredJob> {
  final String id;
  final String contract;
  const StoredJob({required this.id, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  StoredJobsCompanion toCompanion(bool nullToAbsent) {
    return StoredJobsCompanion(id: Value(id), contract: Value(contract));
  }

  factory StoredJob.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredJob(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'id': serializer.toJson<String>(id), 'contract': serializer.toJson<String>(contract)};
  }

  StoredJob copyWith({String? id, String? contract}) =>
      StoredJob(id: id ?? this.id, contract: contract ?? this.contract);
  StoredJob copyWithCompanion(StoredJobsCompanion data) {
    return StoredJob(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredJob(')
          ..write('id: $id, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is StoredJob && other.id == this.id && other.contract == this.contract);
}

class StoredJobsCompanion extends UpdateCompanion<StoredJob> {
  final Value<String> id;
  final Value<String> contract;
  final Value<int> rowid;
  const StoredJobsCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredJobsCompanion.insert({required String id, required String contract, this.rowid = const Value.absent()})
    : id = Value(id),
      contract = Value(contract);
  static Insertable<StoredJob> custom({Expression<String>? id, Expression<String>? contract, Expression<int>? rowid}) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredJobsCompanion copyWith({Value<String>? id, Value<String>? contract, Value<int>? rowid}) {
    return StoredJobsCompanion(id: id ?? this.id, contract: contract ?? this.contract, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredJobsCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RefreshesTable extends Refreshes with TableInfo<$RefreshesTable, Refreshe> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RefreshesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _studentIdMeta = const VerificationMeta('studentId');
  @override
  late final GeneratedColumn<String> studentId = GeneratedColumn<String>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refreshedAtMeta = const VerificationMeta('refreshedAt');
  @override
  late final GeneratedColumn<DateTime> refreshedAt = GeneratedColumn<DateTime>(
    'refreshed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [studentId, refreshedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'refreshes';
  @override
  VerificationContext validateIntegrity(Insertable<Refreshe> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('student_id')) {
      context.handle(_studentIdMeta, studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta));
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('refreshed_at')) {
      context.handle(_refreshedAtMeta, refreshedAt.isAcceptableOrUnknown(data['refreshed_at']!, _refreshedAtMeta));
    } else if (isInserting) {
      context.missing(_refreshedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {studentId};
  @override
  Refreshe map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Refreshe(
      studentId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}student_id'])!,
      refreshedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}refreshed_at'])!,
    );
  }

  @override
  $RefreshesTable createAlias(String alias) {
    return $RefreshesTable(attachedDatabase, alias);
  }
}

class Refreshe extends DataClass implements Insertable<Refreshe> {
  final String studentId;
  final DateTime refreshedAt;
  const Refreshe({required this.studentId, required this.refreshedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['student_id'] = Variable<String>(studentId);
    map['refreshed_at'] = Variable<DateTime>(refreshedAt);
    return map;
  }

  RefreshesCompanion toCompanion(bool nullToAbsent) {
    return RefreshesCompanion(studentId: Value(studentId), refreshedAt: Value(refreshedAt));
  }

  factory Refreshe.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Refreshe(
      studentId: serializer.fromJson<String>(json['studentId']),
      refreshedAt: serializer.fromJson<DateTime>(json['refreshedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'studentId': serializer.toJson<String>(studentId),
      'refreshedAt': serializer.toJson<DateTime>(refreshedAt),
    };
  }

  Refreshe copyWith({String? studentId, DateTime? refreshedAt}) =>
      Refreshe(studentId: studentId ?? this.studentId, refreshedAt: refreshedAt ?? this.refreshedAt);
  Refreshe copyWithCompanion(RefreshesCompanion data) {
    return Refreshe(
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      refreshedAt: data.refreshedAt.present ? data.refreshedAt.value : this.refreshedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Refreshe(')
          ..write('studentId: $studentId, ')
          ..write('refreshedAt: $refreshedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(studentId, refreshedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Refreshe && other.studentId == this.studentId && other.refreshedAt == this.refreshedAt);
}

class RefreshesCompanion extends UpdateCompanion<Refreshe> {
  final Value<String> studentId;
  final Value<DateTime> refreshedAt;
  final Value<int> rowid;
  const RefreshesCompanion({
    this.studentId = const Value.absent(),
    this.refreshedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RefreshesCompanion.insert({
    required String studentId,
    required DateTime refreshedAt,
    this.rowid = const Value.absent(),
  }) : studentId = Value(studentId),
       refreshedAt = Value(refreshedAt);
  static Insertable<Refreshe> custom({
    Expression<String>? studentId,
    Expression<DateTime>? refreshedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (studentId != null) 'student_id': studentId,
      if (refreshedAt != null) 'refreshed_at': refreshedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RefreshesCompanion copyWith({Value<String>? studentId, Value<DateTime>? refreshedAt, Value<int>? rowid}) {
    return RefreshesCompanion(
      studentId: studentId ?? this.studentId,
      refreshedAt: refreshedAt ?? this.refreshedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (studentId.present) {
      map['student_id'] = Variable<String>(studentId.value);
    }
    if (refreshedAt.present) {
      map['refreshed_at'] = Variable<DateTime>(refreshedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RefreshesCompanion(')
          ..write('studentId: $studentId, ')
          ..write('refreshedAt: $refreshedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SignedInUsersTable extends SignedInUsers with TableInfo<$SignedInUsersTable, SignedInUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignedInUsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta('contract');
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signed_in_users';
  @override
  VerificationContext validateIntegrity(Insertable<SignedInUser> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(_contractMeta, contract.isAcceptableOrUnknown(data['contract']!, _contractMeta));
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SignedInUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignedInUser(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      contract: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}contract'])!,
    );
  }

  @override
  $SignedInUsersTable createAlias(String alias) {
    return $SignedInUsersTable(attachedDatabase, alias);
  }
}

class SignedInUser extends DataClass implements Insertable<SignedInUser> {
  final String id;
  final String contract;
  const SignedInUser({required this.id, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  SignedInUsersCompanion toCompanion(bool nullToAbsent) {
    return SignedInUsersCompanion(id: Value(id), contract: Value(contract));
  }

  factory SignedInUser.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignedInUser(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'id': serializer.toJson<String>(id), 'contract': serializer.toJson<String>(contract)};
  }

  SignedInUser copyWith({String? id, String? contract}) =>
      SignedInUser(id: id ?? this.id, contract: contract ?? this.contract);
  SignedInUser copyWithCompanion(SignedInUsersCompanion data) {
    return SignedInUser(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignedInUser(')
          ..write('id: $id, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is SignedInUser && other.id == this.id && other.contract == this.contract);
}

class SignedInUsersCompanion extends UpdateCompanion<SignedInUser> {
  final Value<String> id;
  final Value<String> contract;
  final Value<int> rowid;
  const SignedInUsersCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SignedInUsersCompanion.insert({required String id, required String contract, this.rowid = const Value.absent()})
    : id = Value(id),
      contract = Value(contract);
  static Insertable<SignedInUser> custom({
    Expression<String>? id,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SignedInUsersCompanion copyWith({Value<String>? id, Value<String>? contract, Value<int>? rowid}) {
    return SignedInUsersCompanion(id: id ?? this.id, contract: contract ?? this.contract, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignedInUsersCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta('idempotencyKey');
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta('studentId');
  @override
  late final GeneratedColumn<String> studentId = GeneratedColumn<String>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _applicationIdMeta = const VerificationMeta('applicationId');
  @override
  late final GeneratedColumn<String> applicationId = GeneratedColumn<String>(
    'application_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta('nextAttemptAt');
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt = GeneratedColumn<DateTime>(
    'next_attempt_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _problemMeta = const VerificationMeta('problem');
  @override
  late final GeneratedColumn<String> problem = GeneratedColumn<String>(
    'problem',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    idempotencyKey,
    studentId,
    applicationId,
    attempts,
    nextAttemptAt,
    problem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxData> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(data['idempotency_key']!, _idempotencyKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('student_id')) {
      context.handle(_studentIdMeta, studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta));
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('application_id')) {
      context.handle(
        _applicationIdMeta,
        applicationId.isAcceptableOrUnknown(data['application_id']!, _applicationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_applicationIdMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta, attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(data['next_attempt_at']!, _nextAttemptAtMeta),
      );
    }
    if (data.containsKey('problem')) {
      context.handle(_problemMeta, problem.isAcceptableOrUnknown(data['problem']!, _problemMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxData(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      studentId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}student_id'])!,
      applicationId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}application_id'])!,
      attempts: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
      problem: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}problem']),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxData extends DataClass implements Insertable<OutboxData> {
  final int id;
  final String idempotencyKey;
  final String studentId;
  final String applicationId;
  final int attempts;
  final DateTime? nextAttemptAt;
  final String? problem;
  const OutboxData({
    required this.id,
    required this.idempotencyKey,
    required this.studentId,
    required this.applicationId,
    required this.attempts,
    this.nextAttemptAt,
    this.problem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['student_id'] = Variable<String>(studentId);
    map['application_id'] = Variable<String>(applicationId);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || problem != null) {
      map['problem'] = Variable<String>(problem);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      idempotencyKey: Value(idempotencyKey),
      studentId: Value(studentId),
      applicationId: Value(applicationId),
      attempts: Value(attempts),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent ? const Value.absent() : Value(nextAttemptAt),
      problem: problem == null && nullToAbsent ? const Value.absent() : Value(problem),
    );
  }

  factory OutboxData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxData(
      id: serializer.fromJson<int>(json['id']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      studentId: serializer.fromJson<String>(json['studentId']),
      applicationId: serializer.fromJson<String>(json['applicationId']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      problem: serializer.fromJson<String?>(json['problem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'studentId': serializer.toJson<String>(studentId),
      'applicationId': serializer.toJson<String>(applicationId),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'problem': serializer.toJson<String?>(problem),
    };
  }

  OutboxData copyWith({
    int? id,
    String? idempotencyKey,
    String? studentId,
    String? applicationId,
    int? attempts,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> problem = const Value.absent(),
  }) => OutboxData(
    id: id ?? this.id,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    studentId: studentId ?? this.studentId,
    applicationId: applicationId ?? this.applicationId,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt.present ? nextAttemptAt.value : this.nextAttemptAt,
    problem: problem.present ? problem.value : this.problem,
  );
  OutboxData copyWithCompanion(OutboxCompanion data) {
    return OutboxData(
      id: data.id.present ? data.id.value : this.id,
      idempotencyKey: data.idempotencyKey.present ? data.idempotencyKey.value : this.idempotencyKey,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      applicationId: data.applicationId.present ? data.applicationId.value : this.applicationId,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present ? data.nextAttemptAt.value : this.nextAttemptAt,
      problem: data.problem.present ? data.problem.value : this.problem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxData(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('studentId: $studentId, ')
          ..write('applicationId: $applicationId, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('problem: $problem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, idempotencyKey, studentId, applicationId, attempts, nextAttemptAt, problem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxData &&
          other.id == this.id &&
          other.idempotencyKey == this.idempotencyKey &&
          other.studentId == this.studentId &&
          other.applicationId == this.applicationId &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.problem == this.problem);
}

class OutboxCompanion extends UpdateCompanion<OutboxData> {
  final Value<int> id;
  final Value<String> idempotencyKey;
  final Value<String> studentId;
  final Value<String> applicationId;
  final Value<int> attempts;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> problem;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.studentId = const Value.absent(),
    this.applicationId = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.problem = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.id = const Value.absent(),
    required String idempotencyKey,
    required String studentId,
    required String applicationId,
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.problem = const Value.absent(),
  }) : idempotencyKey = Value(idempotencyKey),
       studentId = Value(studentId),
       applicationId = Value(applicationId);
  static Insertable<OutboxData> custom({
    Expression<int>? id,
    Expression<String>? idempotencyKey,
    Expression<String>? studentId,
    Expression<String>? applicationId,
    Expression<int>? attempts,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? problem,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (studentId != null) 'student_id': studentId,
      if (applicationId != null) 'application_id': applicationId,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (problem != null) 'problem': problem,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? idempotencyKey,
    Value<String>? studentId,
    Value<String>? applicationId,
    Value<int>? attempts,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? problem,
  }) {
    return OutboxCompanion(
      id: id ?? this.id,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      studentId: studentId ?? this.studentId,
      applicationId: applicationId ?? this.applicationId,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      problem: problem ?? this.problem,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<String>(studentId.value);
    }
    if (applicationId.present) {
      map['application_id'] = Variable<String>(applicationId.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (problem.present) {
      map['problem'] = Variable<String>(problem.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('studentId: $studentId, ')
          ..write('applicationId: $applicationId, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('problem: $problem')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $StoredApplicationsTable storedApplications = $StoredApplicationsTable(this);
  late final $StoredJobsTable storedJobs = $StoredJobsTable(this);
  late final $RefreshesTable refreshes = $RefreshesTable(this);
  late final $SignedInUsersTable signedInUsers = $SignedInUsersTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    storedApplications,
    storedJobs,
    refreshes,
    signedInUsers,
    outbox,
  ];
  @override
  DriftDatabaseOptions get options => const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$StoredApplicationsTableCreateCompanionBuilder = StoredApplicationsCompanion Function({
  required String id,
  required String studentId,
  required String contract,
  Value<int> rowid,
});
typedef $$StoredApplicationsTableUpdateCompanionBuilder = StoredApplicationsCompanion Function({
  Value<String> id,
  Value<String> studentId,
  Value<String> contract,
  Value<int> rowid,
});

class $$StoredApplicationsTableFilterComposer extends Composer<_$LocalDatabase, $StoredApplicationsTable> {
  $$StoredApplicationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get studentId =>
      $composableBuilder(column: $table.studentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnFilters(column));
}

class $$StoredApplicationsTableOrderingComposer extends Composer<_$LocalDatabase, $StoredApplicationsTable> {
  $$StoredApplicationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get studentId =>
      $composableBuilder(column: $table.studentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnOrderings(column));
}

class $$StoredApplicationsTableAnnotationComposer extends Composer<_$LocalDatabase, $StoredApplicationsTable> {
  $$StoredApplicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get studentId => $composableBuilder(column: $table.studentId, builder: (column) => column);

  GeneratedColumn<String> get contract => $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$StoredApplicationsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredApplicationsTable,
          StoredApplication,
          $$StoredApplicationsTableFilterComposer,
          $$StoredApplicationsTableOrderingComposer,
          $$StoredApplicationsTableAnnotationComposer,
          $$StoredApplicationsTableCreateCompanionBuilder,
          $$StoredApplicationsTableUpdateCompanionBuilder,
          (StoredApplication, BaseReferences<_$LocalDatabase, $StoredApplicationsTable, StoredApplication>),
          StoredApplication,
          PrefetchHooks Function()
        > {
  $$StoredApplicationsTableTableManager(_$LocalDatabase db, $StoredApplicationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StoredApplicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StoredApplicationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$StoredApplicationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> studentId = const Value.absent(),
            Value<String> contract = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => StoredApplicationsCompanion(id: id, studentId: studentId, contract: contract, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String studentId,
            required String contract,
            Value<int> rowid = const Value.absent(),
          }) => StoredApplicationsCompanion.insert(id: id, studentId: studentId, contract: contract, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredApplicationsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredApplicationsTable,
      StoredApplication,
      $$StoredApplicationsTableFilterComposer,
      $$StoredApplicationsTableOrderingComposer,
      $$StoredApplicationsTableAnnotationComposer,
      $$StoredApplicationsTableCreateCompanionBuilder,
      $$StoredApplicationsTableUpdateCompanionBuilder,
      (StoredApplication, BaseReferences<_$LocalDatabase, $StoredApplicationsTable, StoredApplication>),
      StoredApplication,
      PrefetchHooks Function()
    >;
typedef $$StoredJobsTableCreateCompanionBuilder = StoredJobsCompanion Function({
  required String id,
  required String contract,
  Value<int> rowid,
});
typedef $$StoredJobsTableUpdateCompanionBuilder = StoredJobsCompanion Function({
  Value<String> id,
  Value<String> contract,
  Value<int> rowid,
});

class $$StoredJobsTableFilterComposer extends Composer<_$LocalDatabase, $StoredJobsTable> {
  $$StoredJobsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnFilters(column));
}

class $$StoredJobsTableOrderingComposer extends Composer<_$LocalDatabase, $StoredJobsTable> {
  $$StoredJobsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnOrderings(column));
}

class $$StoredJobsTableAnnotationComposer extends Composer<_$LocalDatabase, $StoredJobsTable> {
  $$StoredJobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract => $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$StoredJobsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredJobsTable,
          StoredJob,
          $$StoredJobsTableFilterComposer,
          $$StoredJobsTableOrderingComposer,
          $$StoredJobsTableAnnotationComposer,
          $$StoredJobsTableCreateCompanionBuilder,
          $$StoredJobsTableUpdateCompanionBuilder,
          (StoredJob, BaseReferences<_$LocalDatabase, $StoredJobsTable, StoredJob>),
          StoredJob,
          PrefetchHooks Function()
        > {
  $$StoredJobsTableTableManager(_$LocalDatabase db, $StoredJobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StoredJobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StoredJobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$StoredJobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> contract = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => StoredJobsCompanion(id: id, contract: contract, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String contract,
            Value<int> rowid = const Value.absent(),
          }) => StoredJobsCompanion.insert(id: id, contract: contract, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredJobsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredJobsTable,
      StoredJob,
      $$StoredJobsTableFilterComposer,
      $$StoredJobsTableOrderingComposer,
      $$StoredJobsTableAnnotationComposer,
      $$StoredJobsTableCreateCompanionBuilder,
      $$StoredJobsTableUpdateCompanionBuilder,
      (StoredJob, BaseReferences<_$LocalDatabase, $StoredJobsTable, StoredJob>),
      StoredJob,
      PrefetchHooks Function()
    >;
typedef $$RefreshesTableCreateCompanionBuilder = RefreshesCompanion Function({
  required String studentId,
  required DateTime refreshedAt,
  Value<int> rowid,
});
typedef $$RefreshesTableUpdateCompanionBuilder = RefreshesCompanion Function({
  Value<String> studentId,
  Value<DateTime> refreshedAt,
  Value<int> rowid,
});

class $$RefreshesTableFilterComposer extends Composer<_$LocalDatabase, $RefreshesTable> {
  $$RefreshesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get studentId =>
      $composableBuilder(column: $table.studentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => ColumnFilters(column));
}

class $$RefreshesTableOrderingComposer extends Composer<_$LocalDatabase, $RefreshesTable> {
  $$RefreshesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get studentId =>
      $composableBuilder(column: $table.studentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => ColumnOrderings(column));
}

class $$RefreshesTableAnnotationComposer extends Composer<_$LocalDatabase, $RefreshesTable> {
  $$RefreshesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get studentId => $composableBuilder(column: $table.studentId, builder: (column) => column);

  GeneratedColumn<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => column);
}

class $$RefreshesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $RefreshesTable,
          Refreshe,
          $$RefreshesTableFilterComposer,
          $$RefreshesTableOrderingComposer,
          $$RefreshesTableAnnotationComposer,
          $$RefreshesTableCreateCompanionBuilder,
          $$RefreshesTableUpdateCompanionBuilder,
          (Refreshe, BaseReferences<_$LocalDatabase, $RefreshesTable, Refreshe>),
          Refreshe,
          PrefetchHooks Function()
        > {
  $$RefreshesTableTableManager(_$LocalDatabase db, $RefreshesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RefreshesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RefreshesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RefreshesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> studentId = const Value.absent(),
            Value<DateTime> refreshedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => RefreshesCompanion(studentId: studentId, refreshedAt: refreshedAt, rowid: rowid),
          createCompanionCallback: ({
            required String studentId,
            required DateTime refreshedAt,
            Value<int> rowid = const Value.absent(),
          }) => RefreshesCompanion.insert(studentId: studentId, refreshedAt: refreshedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RefreshesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $RefreshesTable,
      Refreshe,
      $$RefreshesTableFilterComposer,
      $$RefreshesTableOrderingComposer,
      $$RefreshesTableAnnotationComposer,
      $$RefreshesTableCreateCompanionBuilder,
      $$RefreshesTableUpdateCompanionBuilder,
      (Refreshe, BaseReferences<_$LocalDatabase, $RefreshesTable, Refreshe>),
      Refreshe,
      PrefetchHooks Function()
    >;
typedef $$SignedInUsersTableCreateCompanionBuilder = SignedInUsersCompanion Function({
  required String id,
  required String contract,
  Value<int> rowid,
});
typedef $$SignedInUsersTableUpdateCompanionBuilder = SignedInUsersCompanion Function({
  Value<String> id,
  Value<String> contract,
  Value<int> rowid,
});

class $$SignedInUsersTableFilterComposer extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnFilters(column));
}

class $$SignedInUsersTableOrderingComposer extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnOrderings(column));
}

class $$SignedInUsersTableAnnotationComposer extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract => $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$SignedInUsersTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $SignedInUsersTable,
          SignedInUser,
          $$SignedInUsersTableFilterComposer,
          $$SignedInUsersTableOrderingComposer,
          $$SignedInUsersTableAnnotationComposer,
          $$SignedInUsersTableCreateCompanionBuilder,
          $$SignedInUsersTableUpdateCompanionBuilder,
          (SignedInUser, BaseReferences<_$LocalDatabase, $SignedInUsersTable, SignedInUser>),
          SignedInUser,
          PrefetchHooks Function()
        > {
  $$SignedInUsersTableTableManager(_$LocalDatabase db, $SignedInUsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SignedInUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SignedInUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SignedInUsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> contract = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SignedInUsersCompanion(id: id, contract: contract, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String contract,
            Value<int> rowid = const Value.absent(),
          }) => SignedInUsersCompanion.insert(id: id, contract: contract, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignedInUsersTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $SignedInUsersTable,
      SignedInUser,
      $$SignedInUsersTableFilterComposer,
      $$SignedInUsersTableOrderingComposer,
      $$SignedInUsersTableAnnotationComposer,
      $$SignedInUsersTableCreateCompanionBuilder,
      $$SignedInUsersTableUpdateCompanionBuilder,
      (SignedInUser, BaseReferences<_$LocalDatabase, $SignedInUsersTable, SignedInUser>),
      SignedInUser,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  required String idempotencyKey,
  required String studentId,
  required String applicationId,
  Value<int> attempts,
  Value<DateTime?> nextAttemptAt,
  Value<String?> problem,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  Value<String> idempotencyKey,
  Value<String> studentId,
  Value<String> applicationId,
  Value<int> attempts,
  Value<DateTime?> nextAttemptAt,
  Value<String?> problem,
});

class $$OutboxTableFilterComposer extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get studentId =>
      $composableBuilder(column: $table.studentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get applicationId =>
      $composableBuilder(column: $table.applicationId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get problem =>
      $composableBuilder(column: $table.problem, builder: (column) => ColumnFilters(column));
}

class $$OutboxTableOrderingComposer extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get studentId =>
      $composableBuilder(column: $table.studentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get applicationId =>
      $composableBuilder(column: $table.applicationId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get problem =>
      $composableBuilder(column: $table.problem, builder: (column) => ColumnOrderings(column));
}

class $$OutboxTableAnnotationComposer extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => column);

  GeneratedColumn<String> get studentId => $composableBuilder(column: $table.studentId, builder: (column) => column);

  GeneratedColumn<String> get applicationId =>
      $composableBuilder(column: $table.applicationId, builder: (column) => column);

  GeneratedColumn<int> get attempts => $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => column);

  GeneratedColumn<String> get problem => $composableBuilder(column: $table.problem, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $OutboxTable,
          OutboxData,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxData, BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>),
          OutboxData,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$LocalDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> studentId = const Value.absent(),
                Value<String> applicationId = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> problem = const Value.absent(),
              }) => OutboxCompanion(
                id: id,
                idempotencyKey: idempotencyKey,
                studentId: studentId,
                applicationId: applicationId,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                problem: problem,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String idempotencyKey,
                required String studentId,
                required String applicationId,
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> problem = const Value.absent(),
              }) => OutboxCompanion.insert(
                id: id,
                idempotencyKey: idempotencyKey,
                studentId: studentId,
                applicationId: applicationId,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                problem: problem,
              ),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $OutboxTable,
      OutboxData,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxData, BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>),
      OutboxData,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$StoredApplicationsTableTableManager get storedApplications =>
      $$StoredApplicationsTableTableManager(_db, _db.storedApplications);
  $$StoredJobsTableTableManager get storedJobs => $$StoredJobsTableTableManager(_db, _db.storedJobs);
  $$RefreshesTableTableManager get refreshes => $$RefreshesTableTableManager(_db, _db.refreshes);
  $$SignedInUsersTableTableManager get signedInUsers => $$SignedInUsersTableTableManager(_db, _db.signedInUsers);
  $$OutboxTableTableManager get outbox => $$OutboxTableTableManager(_db, _db.outbox);
}
