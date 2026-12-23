import 'dart:async';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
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

  late LocalDatabase database;
  late FakeServer server;
  late FakeServerSessions remote;
  late LocalFirstSessions sessions;
  late FakeTimers timers;
  late LocalFirstApplications local;

  WithdrawApplication withdraw(LocalFirstApplications local) =>
      WithdrawApplication(applications: local, records: local.records);

  ApplicationStatus statusIn(ApplicationsSnapshot snapshot, JobApplicationId id) =>
      snapshot.records.firstWhere((record) => record.id == id).application.status;

  Future<ApplicationStatus> serverStatus(JobApplicationId id) async => (await server.board.findApplication(id))!.status;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    database = LocalDatabase(NativeDatabase.memory());
    server = FakeServer(FakeJobBoard(clock: FixedClock(mondayMorning), latency: Duration.zero));
    remote = FakeServerSessions();
    sessions = LocalFirstSessions(remote: remote, database: database);
    timers = FakeTimers();
    local = localFirst(database, server, timers: timers);
    await sessions.logIn(username: 'student1', password: 'jobly-demo');
  });

  tearDown(() async {
    await local.close();
    await database.close();
  });

  test('pre prvog osvežavanja nema sačuvanih prijava', () async {
    expect(await local.watch(student).first, isNull);
  });

  test('odgovor servera ide u bazu, a ekran ga dobija kroz tok', () async {
    await local.refresh(student);

    final snapshot = await snapshotOf(local, student);
    expect(snapshot.records.map((r) => r.id), contains(pendingId));
    expect(snapshot.records.every((r) => r.application.studentId == student.id), isTrue);
    expect(snapshot.refreshedAt, mondayMorning);
    expect(await database.select(database.storedJobs).get(), isNotEmpty);
  });

  test('osvežavanje bez mreže baca grešku, a poslednji podaci ostaju', () async {
    await local.refresh(student);
    server.reachable = false;

    await expectLater(local.refresh(student), throwsA(isA<RepositoryException>()));

    final snapshot = await snapshotOf(local, student);
    expect(snapshot.records, isNotEmpty);
    expect(snapshot.refreshedAt, mondayMorning);
    expect(await local.allJobs(), isNotEmpty);
  });

  test('povlačenje bez mreže se odmah vidi i čeka slanje, pa ide jednom kada se veza vrati', () async {
    await local.refresh(student);
    server.reachable = false;

    final result = await withdraw(local)(id: pendingId, by: student);
    expect(result.isSuccess, isTrue);
    await local.send();

    final waiting = await snapshotOf(local, student);
    expect(statusIn(waiting, pendingId), ApplicationStatus.withdrawn);
    expect(waiting.pending, {pendingId});
    expect(await serverStatus(pendingId), ApplicationStatus.pending);

    server.reachable = true;
    await local.refresh(student);

    final synced = await snapshotOf(local, student);
    expect(statusIn(synced, pendingId), ApplicationStatus.withdrawn);
    expect(synced.pending, isEmpty);
    expect(await serverStatus(pendingId), ApplicationStatus.withdrawn);
    expect(await database.select(database.outbox).get(), isEmpty);
    expect(server.sent.toSet(), hasLength(1));
    expect(server.sent.length, greaterThan(1));
  });

  test('ponovljeno povlačenje iste prijave ne pravi novu operaciju', () async {
    await local.refresh(student);
    server.reachable = false;

    await withdraw(local)(id: pendingId, by: student);
    final again = await withdraw(local)(id: pendingId, by: student);

    expect(again.isSuccess, isTrue);
    expect(await database.select(database.outbox).get(), hasLength(1));
  });

  test('prolazna greška zakazuje ponovno slanje posle 5 s, 15 s, 30 s, pa na 60 s', () async {
    await local.refresh(student);
    server.reachable = false;

    await withdraw(local)(id: pendingId, by: student);
    while (timers.delays.length < 5) {
      await local.send();
    }

    expect(timers.delays.take(5), const [
      Duration(seconds: 5),
      Duration(seconds: 15),
      Duration(seconds: 30),
      Duration(seconds: 60),
      Duration(seconds: 60),
    ]);
    final change = await database.select(database.outbox).getSingle();
    expect(change.attempts, timers.delays.length);
    expect(change.nextAttemptAt, mondayMorning.add(const Duration(seconds: 60)));

    server.reachable = true;
    timers.fireLast();
    await local.send();
    expect(await serverStatus(pendingId), ApplicationStatus.withdrawn);
  });

  test('osvežavanje započeto pre slanja ne vraća povučenu prijavu na čekanje', () async {
    await local.refresh(student);
    final hold = Completer<void>();
    server.jobsHeldUntil = hold.future;
    final refreshing = local.refresh(student);
    await pumpEventQueue();

    await withdraw(local)(id: pendingId, by: student);
    await local.send();
    expect(await serverStatus(pendingId), ApplicationStatus.withdrawn);
    hold.complete();
    await refreshing;

    final snapshot = await snapshotOf(local, student);
    expect(statusIn(snapshot, pendingId), ApplicationStatus.withdrawn);
    expect(snapshot.pending, isEmpty);
  });

  test('neuspelo osvežavanje ne šalje red pre zakazanog pokušaja', () async {
    await local.refresh(student);
    server.reachable = false;
    await withdraw(local)(id: pendingId, by: student);
    await local.send();
    final attempts = server.sent.length;

    await expectLater(local.refresh(student), throwsA(isA<RepositoryException>()));
    await pumpEventQueue();

    expect(server.sent, hasLength(attempts));
  });

  test('neuspelo osvežavanje posle pokretanja bez mreže zakazuje slanje', () async {
    await local.refresh(student);
    server.reachable = false;
    await withdraw(local)(id: pendingId, by: student);
    await local.send();

    final restartedTimers = FakeTimers();
    final restarted = localFirst(database, server, timers: restartedTimers);
    addTearDown(restarted.close);
    await expectLater(restarted.refresh(student), throwsA(isA<RepositoryException>()));
    await pumpEventQueue();

    expect(restartedTimers.delays, isNotEmpty);
  });

  test('istekla prijava zaustavlja red, a operacija ostaje', () async {
    await local.refresh(student);
    server.expired = true;

    await withdraw(local)(id: pendingId, by: student);
    await local.send();

    final change = await database.select(database.outbox).getSingle();
    expect(change.attempts, 0);
    expect(change.problem, isNull);
    expect(timers.delays, isEmpty);
  });

  test('operacija preživi gašenje aplikacije i šalje se posle ponovnog pokretanja', () async {
    final folder = await Directory.systemTemp.createTemp('jobly_offline');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/jobly.sqlite');

    var stored = LocalDatabase(NativeDatabase(file));
    var app = localFirst(stored, server);
    await LocalFirstSessions(remote: remote, database: stored).logIn(username: 'student1', password: 'jobly-demo');
    await app.refresh(student);
    server.reachable = false;
    await withdraw(app)(id: pendingId, by: student);
    await app.close();
    await stored.close();

    stored = LocalDatabase(NativeDatabase(file));
    app = localFirst(stored, server);
    addTearDown(() async {
      await app.close();
      await stored.close();
    });
    final key = (await stored.select(stored.outbox).getSingle()).idempotencyKey;
    remote.reachable = false;
    expect(await LocalFirstSessions(remote: remote, database: stored).current(), student);

    server.reachable = true;
    await app.send();

    expect(await serverStatus(pendingId), ApplicationStatus.withdrawn);
    expect(await stored.select(stored.outbox).get(), isEmpty);
    expect(server.sent.toSet(), {key});
  });

  test('student koji je bio prijavljen otvara aplikaciju bez mreže', () async {
    remote.reachable = false;

    expect(await sessions.current(), student);
  });

  test('odjava bez mreže briše podatke sa uređaja, a neposlata operacija ostaje', () async {
    await local.refresh(student);
    server.reachable = false;
    remote.reachable = false;
    await withdraw(local)(id: pendingId, by: student);

    await sessions.logOut();

    expect(await database.select(database.storedApplications).get(), isEmpty);
    expect(await database.select(database.storedJobs).get(), isEmpty);
    expect(await database.select(database.signedInUsers).get(), isEmpty);
    expect(await database.select(database.refreshes).get(), isEmpty);
    expect(await database.select(database.outbox).get(), hasLength(1));
  });

  test('drugi student ne vidi tuđu operaciju i ona se ne šalje u njegovo ime', () async {
    await local.refresh(student);
    server.reachable = false;
    await withdraw(local)(id: pendingId, by: student);
    await local.send();
    await sessions.logOut();
    final attempts = server.sent.length;

    server.reachable = true;
    remote.user = otherStudent;
    await sessions.logIn(username: 'student2', password: 'jobly-demo');
    await local.refresh(otherStudent);

    final theirs = await snapshotOf(local, otherStudent);
    expect(theirs.pending, isEmpty);
    expect(theirs.rejections, isEmpty);
    expect(theirs.records.every((r) => r.application.studentId == otherStudent.id), isTrue);
    expect(server.sent, hasLength(attempts));
    expect(await serverStatus(pendingId), ApplicationStatus.pending);

    await sessions.logOut();
    remote.user = student;
    await sessions.logIn(username: 'student1', password: 'jobly-demo');
    await local.refresh(student);

    expect(await serverStatus(pendingId), ApplicationStatus.withdrawn);
    expect(await database.select(database.outbox).get(), isEmpty);
  });

  test('istek prijave briše podatke, a red ostaje', () async {
    await local.refresh(student);
    server.reachable = false;
    await withdraw(local)(id: pendingId, by: student);
    final cleared = sessions.expirations.first;

    remote.expire();
    await cleared;

    expect(await database.select(database.storedApplications).get(), isEmpty);
    expect(await database.select(database.signedInUsers).get(), isEmpty);
    expect(await database.select(database.outbox).get(), hasLength(1));
  });
}
