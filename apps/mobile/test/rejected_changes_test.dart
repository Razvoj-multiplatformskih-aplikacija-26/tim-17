import 'dart:io';

import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/fake_job_board.dart';
import 'package:mobile/data/local/local_database.dart';
import 'package:mobile/data/local_first_applications.dart';
import 'package:mobile/data/local_first_sessions.dart';
import 'package:use_cases/use_cases.dart';

import 'offline_support.dart';

void main() {
  const pendingId = JobApplicationId('app-1');
  const acceptedId = JobApplicationId('app-4');

  late Directory folder;
  late File file;
  late LocalDatabase database;
  late FakeServer server;
  late FakeServerSessions remote;
  late LocalFirstApplications local;

  Future<void> open() async {
    database = LocalDatabase(NativeDatabase(file));
    local = localFirst(database, server);
  }

  Future<void> shutDown() async {
    await local.close();
    await database.close();
  }

  ApplicationStatus statusIn(ApplicationsSnapshot snapshot, JobApplicationId id) =>
      snapshot.records.firstWhere((record) => record.id == id).application.status;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('jobly_rejected');
    file = File('${folder.path}/jobly.sqlite');
    server = FakeServer(FakeJobBoard(clock: FixedClock(mondayMorning), latency: Duration.zero));
    remote = FakeServerSessions();
    await open();
    await LocalFirstSessions(remote: remote, database: database).logIn(username: 'student1', password: 'jobly-demo');
    await local.refresh(student);
    server.reachable = false;
  });

  tearDown(() async {
    await shutDown();
    await folder.delete(recursive: true);
  });

  test('povlačenje koje je referent preduhitrio odbijanjem izlazi iz reda kao odbijeno', () async {
    await WithdrawApplication(applications: local, records: local.records)(id: pendingId, by: student);
    await local.send();
    await server.rejectByStaff(pendingId);

    server.reachable = true;
    await local.send();

    final snapshot = await snapshotOf(local, student);
    expect(statusIn(snapshot, pendingId), ApplicationStatus.rejected);
    expect(snapshot.pending, isEmpty);
    expect(snapshot.rejections, hasLength(1));
    expect(snapshot.rejections.single.applicationId, pendingId);
    expect(
      snapshot.rejections.single.reason,
      const InvalidTransition(from: ApplicationStatus.rejected, to: ApplicationStatus.withdrawn),
    );
    final attempts = server.sent.length;
    await local.send();
    expect(server.sent, hasLength(attempts));
  });

  test('odbijena izmena ostaje posle gašenja aplikacije dok je student ne potvrdi', () async {
    await WithdrawApplication(applications: local, records: local.records)(id: pendingId, by: student);
    await server.rejectByStaff(pendingId);
    server.reachable = true;
    await local.send();
    await shutDown();

    await open();
    final reopened = await snapshotOf(local, student);
    expect(reopened.rejections, hasLength(1));
    expect(statusIn(reopened, pendingId), ApplicationStatus.rejected);

    await local.acknowledge(reopened.rejections.single.key);

    final acknowledged = await snapshotOf(local, student);
    expect(acknowledged.rejections, isEmpty);
    expect(await database.select(database.outbox).get(), isEmpty);
  });

  test('povlačenje prihvaćene prijave važi i kada stigne kasnije', () async {
    await WithdrawApplication(applications: local, records: local.records)(id: acceptedId, by: student);

    server.reachable = true;
    await local.send();

    final snapshot = await snapshotOf(local, student);
    expect(statusIn(snapshot, acceptedId), ApplicationStatus.withdrawn);
    expect(snapshot.rejections, isEmpty);
    expect((await server.board.findApplication(acceptedId))!.status, ApplicationStatus.withdrawn);
  });
}
