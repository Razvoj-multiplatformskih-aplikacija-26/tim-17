@Tags(['db'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:api_contract/api_contract.dart';
import 'package:domain/domain.dart';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
import 'package:relic/relic.dart' show IOAdapter, RelicServer;
import 'package:server/server.dart';
import 'package:server/src/passwords.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

late Pool<void> database;
late RelicServer server;
late SessionHandlers sessions;
late Uri base;
late String demoPassword;

const testStudents = 11;

Future<String> logIn(String username, {String? password}) async {
  final answer = await http.post(
    base.replace(path: ApiPaths.sessions),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(LoginDto(username: username, password: password ?? demoPassword).toJson()),
  );
  return SessionDto.fromJson(jsonDecode(answer.body) as Map<String, Object?>).token!;
}

Map<String, String> as(String token) => {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};

Future<http.Response> apply(String token, String jobId, {String letter = 'Rado bih radio ovaj posao uz fakultet.'}) =>
    http.post(
      base.replace(path: ApiPaths.applications),
      headers: as(token),
      body: jsonEncode(NewApplicationDto(jobId: jobId, letter: letter).toJson()),
    );

Future<StatusChangeOutcomeDto> change(String token, List<String> ids, String to) async {
  final answer = await http.post(
    base.replace(path: ApiPaths.statusChanges),
    headers: as(token),
    body: jsonEncode(StatusChangeDto(ids: ids, to: to).toJson()),
  );
  expect(answer.statusCode, 200, reason: answer.body);
  return StatusChangeOutcomeDto.fromJson(jsonDecode(answer.body) as Map<String, Object?>);
}

Future<http.Response> withdraw(String token, String id, {String? key}) =>
    http.post(base.replace(path: ApiPaths.withdrawal(id)), headers: {...as(token), ApiHeaders.idempotencyKey: ?key});

String statusOf(http.Response response) =>
    ApplicationRecordDto.fromJson(jsonDecode(response.body) as Map<String, Object?>).application.status;

Future<String> storedStatus(String id) async {
  final rows = await database.execute(
    Sql.named('SELECT status FROM applications WHERE id = @id'),
    parameters: {'id': id},
  );
  return rows.single.single! as String;
}

Future<String> pending(String studentId, String jobId, {ApplicationStatus status = ApplicationStatus.pending}) async {
  final created = await JobBoardStore(database).insertApplication(
    jobId: JobPostingId(jobId),
    studentId: UserId(studentId),
    appliedAt: DateTime.now(),
    letter: MotivationLetter.stored('Rado bih radio ovaj posao uz fakultet.'),
    status: status,
  );
  return created.id.value;
}

Future<void> migrateWithDbmate(Uri databaseUrl) async {
  final insideCompose = databaseUrl.replace(host: 'db', port: 5432, path: '/jobly_test');
  final result = await Process.run('docker', [
    'compose',
    'run',
    '--rm',
    '-e',
    'DATABASE_URL=$insideCompose',
    'migrate',
  ], workingDirectory: '../..');
  if (result.exitCode != 0) throw StateError('dbmate failed: ${result.stderr}');
}

Map<String, Object?> bodyOf(http.Response response) => jsonDecode(response.body) as Map<String, Object?>;

String codeOf(http.Response response) => bodyOf(response)['code']! as String;

void main() {
  setUpAll(() async {
    final config = ServerConfig.fromEnvironment(serverEnvironment());
    demoPassword = config.demoPassword!;
    final admin = Pool<void>.withUrl(config.databaseUrl);
    await admin.execute('DROP DATABASE IF EXISTS jobly_test WITH (FORCE)');
    await admin.execute('CREATE DATABASE jobly_test');
    await admin.close();
    database = Pool<void>.withUrl(Uri.parse(config.databaseUrl).replace(path: '/jobly_test').toString());
    await migrateWithDbmate(Uri.parse(config.databaseUrl));
    await seedDemoData(database, now: DateTime.now(), demoPassword: demoPassword);
    final hash = await hashPassword(demoPassword);
    for (var n = 1; n <= testStudents; n++) {
      await database.execute(
        Sql.named(
          'INSERT INTO users (id, username, password_hash, role, first_name, last_name) '
          "VALUES (@id, @username, @hash, 'student', 'Test', @username)",
        ),
        parameters: {'id': 'u-test-$n', 'username': 'test$n', 'hash': hash},
      );
    }
    sessions = SessionHandlers(
      accounts: AccountStore(database),
      secret: config.jwtSecret,
      ttl: const Duration(hours: 1),
    );
    final handlers = JobBoardHandlers(
      board: PostgresJobBoard(database),
      clock: const SystemClock(),
      notifications: const LoggingNotificationSender(apiKey: ''),
    );
    server = RelicServer(() => IOAdapter.bind(InternetAddress.loopbackIPv4, port: 0));
    await server.mountAndStart(
      buildHandler(
        handlers,
        sessions,
        idempotency: IdempotencyKeys(database, clock: const SystemClock()),
        corsOrigins: const [],
      ),
    );
    base = Uri.parse('http://localhost:${server.port}');
  });

  tearDownAll(() async {
    await server.close();
    await database.close();
  });

  test('dva referenta istovremeno prihvataju za poslednje mesto: prolazi tačno jedan', () async {
    await pending('u-test-1', 'job-12', status: ApplicationStatus.accepted);
    final second = await pending('u-test-2', 'job-12');
    final third = await pending('u-test-3', 'job-12');
    final first = await logIn('referent1');
    final other = await logIn('referent1');

    final outcomes = await Future.wait([
      change(first, [second], ApplicationStatusDto.accepted),
      change(other, [third], ApplicationStatusDto.accepted),
    ]);

    expect(outcomes.map((o) => o.changed.length), unorderedEquals([1, 0]));
    final slower = outcomes.firstWhere((o) => o.changed.isEmpty);
    expect(slower.errors.single.problem.code, ErrorCodes.noSlotsLeft);
    expect(slower.errors.single.problem.status, 409);
  });

  test('ista prijava poslata dva puta istovremeno: jedna 201, druga already-applied', () async {
    final token = await logIn('test4');

    final answers = await Future.wait([apply(token, 'job-2'), apply(token, 'job-2')]);

    expect(answers.map((a) => a.statusCode), unorderedEquals([201, 409]));
    expect(codeOf(answers.firstWhere((a) => a.statusCode == 409)), ErrorCodes.alreadyApplied);
  });

  test('dva referenta istovremeno daju različite odluke: drugi dobija invalid-transition', () async {
    final id = await pending('u-test-5', 'job-3', status: ApplicationStatus.accepted);
    final first = await logIn('referent1');
    final other = await logIn('referent1');

    final outcomes = await Future.wait([
      change(first, [id], ApplicationStatusDto.rejected),
      change(other, [id], ApplicationStatusDto.completed),
    ]);

    expect(outcomes.map((o) => o.changed.length), unorderedEquals([1, 0]));
    expect(outcomes.firstWhere((o) => o.changed.isEmpty).errors.single.problem.code, ErrorCodes.invalidTransition);
  });

  test('dva referenta istovremeno daju istu odluku: ista namera, oba vide odbijenu prijavu', () async {
    final id = await pending('u-test-5', 'job-4');
    final first = await logIn('referent1');
    final other = await logIn('referent1');

    final outcomes = await Future.wait([
      change(first, [id], ApplicationStatusDto.rejected),
      change(other, [id], ApplicationStatusDto.rejected),
    ]);

    expect(outcomes.map((o) => o.changed.length), [1, 1]);
    expect(outcomes.expand((o) => o.errors), isEmpty);
    expect(await storedStatus(id), ApplicationStatusDto.rejected);
  });

  test('kratko pismo mimo aplikacije: 422 letter-too-short sa granicom', () async {
    final answer = await apply(await logIn('test6'), 'job-9', letter: 'Kratk');

    expect(answer.statusCode, 422);
    expect(answer.headers['content-type'], startsWith(ProblemDto.mediaType));
    final problem = ProblemDto.fromJson(bodyOf(answer));
    expect(problem.code, ErrorCodes.letterTooShort);
    expect(problem.min, MotivationLetter.minLength);
    expect(problem.value, 5);
  });

  test('student ne sme da menja statuse: 403 not-allowed', () async {
    final answer = await http.post(
      base.replace(path: ApiPaths.statusChanges),
      headers: as(await logIn('student1')),
      body: jsonEncode(const StatusChangeDto(ids: ['app-1'], to: ApplicationStatusDto.accepted).toJson()),
    );

    expect(answer.statusCode, 403);
    expect(codeOf(answer), ErrorCodes.notAllowed);
  });

  test('student ne vidi celu tablu: 403 not-allowed', () async {
    final answer = await http.get(base.replace(path: ApiPaths.applications), headers: as(await logIn('student1')));

    expect(answer.statusCode, 403);
    expect(codeOf(answer), ErrorCodes.notAllowed);
  });

  test('student ne može da povuče tuđu prijavu', () async {
    final answer = await http.post(
      base.replace(path: ApiPaths.withdrawal('app-11')),
      headers: as(await logIn('student1')),
    );

    expect(answer.statusCode, 403);
    expect(codeOf(answer), ErrorCodes.notAllowed);
  });

  test('ista prijava na oglas dvaput sa istim ključem: isti odgovor i jedan zapis u bazi', () async {
    final token = await logIn('test7');
    final headers = {...as(token), ApiHeaders.idempotencyKey: 'apply-test7'};
    Future<http.Response> send() => http.post(
      base.replace(path: ApiPaths.applications),
      headers: headers,
      body: jsonEncode(
        const NewApplicationDto(jobId: 'job-5', letter: 'Rado bih radio ovaj posao uz fakultet.').toJson(),
      ),
    );

    final first = await send();
    final repeated = await send();
    final rows = await database.execute(
      Sql.named("SELECT count(*) FROM applications WHERE student_id = 'u-test-7' AND job_id = 'job-5'"),
    );

    expect([first.statusCode, repeated.statusCode], [201, 201]);
    expect(repeated.body, first.body);
    expect(repeated.headers['idempotent-replayed'], 'true');
    expect(rows.single.single, 1);
  });

  test('jedan ključ je jedan zahtev: drugi zahtev odbijen, započet čeka, napušten se izvršava', () async {
    final token = await logIn('test8');
    final first = await pending('u-test-8', 'job-6');
    final second = await pending('u-test-8', 'job-7');
    final key = {'key': 'withdraw-test8'};

    final once = await withdraw(token, first, key: 'withdraw-test8');
    final other = await withdraw(token, second, key: 'withdraw-test8');
    await database.execute(
      Sql.named('UPDATE idempotency_keys SET status = NULL, body = NULL WHERE key = @key'),
      parameters: key,
    );
    final running = await withdraw(token, first, key: 'withdraw-test8');
    await database.execute(
      Sql.named("UPDATE idempotency_keys SET created_at = now() - interval '2 minutes' WHERE key = @key"),
      parameters: key,
    );
    final abandoned = await withdraw(token, first, key: 'withdraw-test8');

    expect([once, other, running, abandoned].map((a) => a.statusCode), [200, 422, 409, 200]);
    expect([codeOf(other), codeOf(running)], [ErrorCodes.idempotencyKeyReused, ErrorCodes.idempotencyKeyInUse]);
    expect(await storedStatus(second), ApplicationStatusDto.pending);
  });

  test('isti ključ drugog studenta nije isti zahtev', () async {
    final mine = await pending('u-test-9', 'job-6');
    final theirs = await pending('u-test-10', 'job-6');

    final answers = [
      await withdraw(await logIn('test9'), mine, key: 'shared-key'),
      await withdraw(await logIn('test10'), theirs, key: 'shared-key'),
    ];

    expect(answers.map((a) => a.statusCode), [200, 200]);
    expect(
      [await storedStatus(mine), await storedStatus(theirs)],
      [ApplicationStatusDto.withdrawn, ApplicationStatusDto.withdrawn],
    );
  });

  test('sukob: referent je odbio prijavu dok je student bez mreže povukao, odluka referenta važi', () async {
    final id = await pending('u-test-11', 'job-6');
    await change(await logIn('referent1'), [id], ApplicationStatusDto.rejected);

    final late = await withdraw(await logIn('test11'), id, key: 'offline-$id');

    expect(late.statusCode, 409);
    expect(codeOf(late), ErrorCodes.invalidTransition);
    expect(bodyOf(late)['from'], ApplicationStatusDto.rejected);
    expect(await storedStatus(id), ApplicationStatusDto.rejected);
  });

  test('referent je prihvatio prijavu dok je student bez mreže povukao: povlačenje važi', () async {
    final id = await pending('u-test-11', 'job-1');
    await change(await logIn('referent1'), [id], ApplicationStatusDto.accepted);

    final late = await withdraw(await logIn('test11'), id, key: 'offline-$id');

    expect(late.statusCode, 200);
    expect(statusOf(late), ApplicationStatusDto.withdrawn);
  });

  test('ista namera: povlačenje sa dva uređaja sa različitim ključevima daje isti ishod', () async {
    final id = await pending('u-test-11', 'job-7');
    final token = await logIn('test11');

    final phone = await withdraw(token, id, key: 'phone-$id');
    final tablet = await withdraw(token, id, key: 'tablet-$id');

    expect([phone.statusCode, tablet.statusCode], [200, 200]);
    expect([statusOf(phone), statusOf(tablet)], [ApplicationStatusDto.withdrawn, ApplicationStatusDto.withdrawn]);
    expect(tablet.headers['idempotent-replayed'], isNull);
  });

  test('loša lozinka: 401 invalid-credentials', () async {
    final answer = await http.post(
      base.replace(path: ApiPaths.sessions),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(const LoginDto(username: 'student1', password: 'pogresna').toJson()),
    );

    expect(answer.statusCode, 401);
    expect(codeOf(answer), ErrorCodes.invalidCredentials);
  });

  test('istekao token: 401 session-expired, a bez tokena sign-in-required', () async {
    const student = User(
      id: UserId('u-student'),
      username: 'student1',
      role: UserRole.student,
      firstName: 'Nikola',
      lastName: 'Petrović',
    );
    final expired = sessions.issueToken(student, expiresIn: const Duration(seconds: -10));

    final stale = await http.get(base.replace(path: ApiPaths.myApplications), headers: as(expired));
    final missing = await http.get(base.replace(path: ApiPaths.myApplications));

    expect(stale.statusCode, 401);
    expect(codeOf(stale), ErrorCodes.sessionExpired);
    expect(missing.statusCode, 401);
    expect(codeOf(missing), ErrorCodes.signInRequired);
  });

  test('oglasi su javni: posetilac bez naloga vidi listu i jedan oglas, a nepostojeći daje 404', () async {
    final list = await http.get(base.replace(path: ApiPaths.jobs));
    final jobs = [
      for (final item in jsonDecode(list.body) as List<Object?>) JobPostingDto.fromJson(item! as Map<String, Object?>),
    ];
    final one = await http.get(base.replace(path: ApiPaths.job(jobs.first.id)));
    final missing = await http.get(base.replace(path: ApiPaths.job('ne-postoji')));

    expect(list.statusCode, 200);
    expect(jobs.length, greaterThanOrEqualTo(10));
    expect(one.statusCode, 200);
    expect(JobPostingDto.fromJson(bodyOf(one)).title, jobs.first.title);
    expect([missing.statusCode, codeOf(missing)], [404, ErrorCodes.notFound]);
  });

  test('bez naloga su javni samo oglasi: prijave i kandidati traže prijavu', () async {
    for (final path in [ApiPaths.applications, ApiPaths.myApplications, ApiPaths.application('app-1')]) {
      final answer = await http.get(base.replace(path: path));
      expect([answer.statusCode, codeOf(answer)], [401, ErrorCodes.signInRequired], reason: path);
    }
  });

  test('početni podaci poštuju pravila i imaju sva stanja', () async {
    final board = PostgresJobBoard(database);
    final seeded = [
      for (final a in await board.allApplications())
        if (a.id.value.startsWith('app-')) a,
    ];
    expect(seeded.length, greaterThanOrEqualTo(10));
    expect({for (final a in seeded) a.status}, ApplicationStatus.values.toSet());
    for (final job in await board.allJobs()) {
      expect(filledSlots(job, seeded), lessThanOrEqualTo(job.requiredWorkers), reason: job.id.value);
    }
    for (final student in {for (final a in seeded) a.studentId}) {
      expect(activeApplicationsOf(student, seeded), lessThanOrEqualTo(maxActiveApplications));
    }
  });
}
