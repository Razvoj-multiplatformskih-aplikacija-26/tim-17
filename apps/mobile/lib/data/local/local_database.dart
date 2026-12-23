import 'package:drift/drift.dart';

part 'local_database.g.dart';

class StoredApplications extends Table {
  TextColumn get id => text()();
  TextColumn get studentId => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class StoredJobs extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Refreshes extends Table {
  TextColumn get studentId => text()();
  DateTimeColumn get refreshedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {studentId};
}

class SignedInUsers extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get studentId => text()();
  TextColumn get applicationId => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get problem => text().nullable()();
}

@DriftDatabase(tables: [StoredApplications, StoredJobs, Refreshes, SignedInUsers, Outbox])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  Future<void> clearCache() => transaction(() async {
    await delete(storedApplications).go();
    await delete(storedJobs).go();
    await delete(refreshes).go();
    await delete(signedInUsers).go();
  });
}
