import 'dart:convert';

import 'package:api_client/api_client.dart';
import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

final letter = MotivationLetter.parse('Rado bih radio ovaj posao uz fakultet.').valueOrNull!;

ApiClient clientOver(MockClient server, {TokenStore? tokens}) => ApiClient(
  baseUri: Uri.parse('http://localhost:8080'),
  tokens: tokens,
  httpClient: server,
  keepsSessionInCookie: false,
);

http.Response problemAnswer(ProblemDto problem) =>
    http.Response(jsonEncode(problem.toJson()), problem.status, headers: {'content-type': ProblemDto.mediaType});

Future<Result<JobApplication>> apply(HttpJobBoard board) => board.createApplication(
  jobId: const JobPostingId('job-1'),
  studentId: const UserId('u-student'),
  letter: letter,
  appliedAt: DateTime.utc(2026, 11, 18),
);

void main() {
  test('422 sa servera postaje ista domenska greška kao na klijentu', () async {
    final server = MockClient(
      (request) async => problemAnswer(
        const ProblemDto(status: 422, code: ErrorCodes.letterTooShort, title: 'Too short', value: 5, min: 20),
      ),
    );

    final result = await apply(HttpJobBoard(clientOver(server)));

    expect(result, const Failure<JobApplication>(LetterTooShort(5, min: 20)));
  });

  test('nepoznat kôd postaje ApiRefused i ne obara aplikaciju', () async {
    final server = MockClient(
      (request) async => problemAnswer(const ProblemDto(status: 409, code: 'new-rule', title: 'New rule')),
    );

    final answer = await clientOver(server).post(ApiPaths.applications, body: const {});

    expect(answer, isA<ApiRefused>().having((a) => a.problem.code, 'code', 'new-rule'));
    expect(
      apply(HttpJobBoard(clientOver(server))),
      throwsA(isA<RepositoryException>().having((e) => e.failure, 'failure', RepositoryFailure.refused)),
    );
  });

  test('401 session-expired javlja istek prijave', () async {
    final server = MockClient(
      (request) async =>
          problemAnswer(const ProblemDto(status: 401, code: ErrorCodes.sessionExpired, title: 'Session expired')),
    );
    final api = clientOver(server);
    final expired = expectLater(api.expirations, emits(null));

    await expectLater(
      HttpJobBoard(api).allJobs(),
      throwsA(isA<RepositoryException>().having((e) => e.failure, 'failure', RepositoryFailure.sessionExpired)),
    );
    await expired;
  });

  test('nedostupan server postaje RepositoryException koju ekrani umeju da objasne', () async {
    final server = MockClient((request) async => throw http.ClientException('Connection refused', request.url));

    expect(
      HttpJobBoard(clientOver(server)).allJobs(),
      throwsA(isA<RepositoryException>().having((e) => e.failure, 'failure', RepositoryFailure.unreachable)),
    );
  });

  test('van pregledača token ide kao Authorization: Bearer', () async {
    final tokens = MemoryTokenStore();
    await tokens.write('token-of-nikola');
    final seen = <String?>[];
    final server = MockClient((request) async {
      seen.add(request.headers['Authorization']);
      return http.Response('[]', 200, headers: {'content-type': 'application/json'});
    });

    expect(await HttpJobBoard(clientOver(server, tokens: tokens)).allJobs(), isEmpty);
    expect(seen, ['Bearer token-of-nikola']);
  });

  test('greška iz masovne promene vraća se kao Failure za tu prijavu', () async {
    final server = MockClient((request) async {
      expect(request.url.path, ApiPaths.statusChanges);
      final outcome = const StatusChangeOutcomeDto(
        changed: [],
        errors: [
          StatusChangeErrorDto(
            id: 'app-1',
            problem: ProblemDto(status: 409, code: ErrorCodes.noSlotsLeft, title: 'No slots left'),
          ),
        ],
      );
      return http.Response(jsonEncode(outcome.toJson()), 200, headers: {'content-type': 'application/json'});
    });
    final application = JobApplication(
      id: const JobApplicationId('app-1'),
      jobId: const JobPostingId('job-8'),
      studentId: const UserId('u-ana'),
      status: ApplicationStatus.accepted,
      appliedAt: DateTime.utc(2026, 11, 1),
    );

    final result = await HttpJobBoard(clientOver(server)).saveApplication(application, from: ApplicationStatus.pending);

    expect(result, const Failure<JobApplication>(NoSlotsLeft()));
  });

  group('slanje povlačenja iz reda', () {
    ApplicationRecord record(ApplicationStatus status) => ApplicationRecord(
      application: JobApplication(
        id: const JobApplicationId('app-1'),
        jobId: const JobPostingId('job-1'),
        studentId: const UserId('u-student'),
        status: status,
        appliedAt: DateTime.utc(2026, 11, 1),
      ),
      job: JobPosting(
        id: const JobPostingId('job-1'),
        employerId: const EmployerId('emp-1'),
        employerName: 'Logistika Plus',
        title: 'Radnik u magacinu',
        description: 'Sortiranje robe.',
        city: 'Beograd',
        category: JobCategory.warehouse,
        shift: WorkShift.morning,
        payType: PayType.hourly,
        hourlyRate: 450,
        requiredWorkers: 5,
        startsAt: DateTime.utc(2026, 12, 20, 7),
        postedAt: DateTime.utc(2026, 12, 1),
      ),
      candidate: const Candidate(
        id: UserId('u-student'),
        fullName: 'Nikola Petrović',
        faculty: '',
        email: '',
        phone: '',
      ),
    );

    http.Response recordAnswer(ApplicationStatus status, {bool replayed = false}) => http.Response(
      jsonEncode(record(status).toDto().toJson()),
      200,
      headers: {'content-type': 'application/json', if (replayed) 'idempotent-replayed': 'true'},
    );

    test('svaki pokušaj nosi isti ključ u zaglavlju Idempotency-Key', () async {
      final keys = <String?>[];
      final server = MockClient((request) async {
        keys.add(request.headers[ApiHeaders.idempotencyKey]);
        expect(request.url.path, ApiPaths.withdrawal('app-1'));
        return recordAnswer(ApplicationStatus.withdrawn);
      });
      final board = HttpJobBoard(clientOver(server));

      await board.send(const JobApplicationId('app-1'), idempotencyKey: 'k-1');
      final result = await board.send(const JobApplicationId('app-1'), idempotencyKey: 'k-1');

      expect(keys, ['k-1', 'k-1']);
      expect(result.valueOrNull?.status, ApplicationStatus.withdrawn);
    });

    test('ponovljen sačuvan odgovor se dopunjuje trenutnim stanjem sa servera', () async {
      final server = MockClient(
        (request) async => request.method == 'POST'
            ? recordAnswer(ApplicationStatus.withdrawn, replayed: true)
            : recordAnswer(ApplicationStatus.withdrawn),
      );

      final result = await HttpJobBoard(clientOver(server))
          .send(const JobApplicationId('app-1'), idempotencyKey: 'k-2');

      expect(result.valueOrNull?.status, ApplicationStatus.withdrawn);
    });

    test('odbijeno povlačenje je Failure sa razlogom, a ključ u obradi je prolazna greška', () async {
      var answers = [
        problemAnswer(
          const ProblemDto(
            status: 409,
            code: ErrorCodes.invalidTransition,
            title: 'Invalid transition',
            from: 'rejected',
            to: 'withdrawn',
          ),
        ),
        problemAnswer(const ProblemDto(status: 409, code: ErrorCodes.idempotencyKeyInUse, title: 'Running')),
      ];
      final server = MockClient((request) async {
        final next = answers.first;
        answers = answers.sublist(1);
        return next;
      });
      final board = HttpJobBoard(clientOver(server));

      final refused = await board.send(const JobApplicationId('app-1'), idempotencyKey: 'k-3');

      expect(
        refused,
        const Failure<ApplicationRecord>(
          InvalidTransition(from: ApplicationStatus.rejected, to: ApplicationStatus.withdrawn),
        ),
      );
      await expectLater(
        board.send(const JobApplicationId('app-1'), idempotencyKey: 'k-3'),
        throwsA(isA<RepositoryException>().having((e) => e.failure, 'failure', RepositoryFailure.unavailable)),
      );
    });
  });
}
