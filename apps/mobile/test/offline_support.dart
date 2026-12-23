import 'dart:async';

import 'package:domain/domain.dart';
import 'package:mobile/data/fake_job_board.dart';
import 'package:mobile/data/local/local_database.dart';
import 'package:mobile/data/local_first_applications.dart';
import 'package:mobile/dependencies.dart';
import 'package:use_cases/use_cases.dart';

final mondayMorning = DateTime.utc(2026, 12, 14, 8, 30);

const student = AppDependencies.demoStudent;

const otherStudent = User(
  id: UserId('u-ana'),
  username: 'student2',
  role: UserRole.student,
  firstName: 'Ana',
  lastName: 'Jovanović',
);

const unreachable = RepositoryException('offline', failure: RepositoryFailure.unreachable);

final class FakeServer implements JobPostingRepository, ApplicationRepository, CandidateRepository, WithdrawalSender {
  FakeServer(this.board);

  final FakeJobBoard board;
  bool reachable = true;
  bool expired = false;
  Future<void>? jobsHeldUntil;
  final sent = <String>[];

  late final _records = ApplicationRecords(jobs: board, candidates: board);

  void _check() {
    if (expired) throw const RepositoryException('expired', failure: RepositoryFailure.sessionExpired);
    if (!reachable) throw unreachable;
  }

  Future<void> rejectByStaff(JobApplicationId id) async {
    final current = (await board.findApplication(id))!;
    await board.saveApplication(current.copyWith(status: ApplicationStatus.rejected), from: current.status);
  }

  @override
  Future<Result<ApplicationRecord>> send(JobApplicationId id, {required String idempotencyKey}) async {
    sent.add(idempotencyKey);
    _check();
    final current = await board.findApplication(id);
    if (current == null) return const Failure(NotFound());
    if (sameIntent(current.status, ApplicationStatus.withdrawn)) return Success(await _records.one(current));
    if (!canTransition(current.status, ApplicationStatus.withdrawn)) {
      return Failure(InvalidTransition(from: current.status, to: ApplicationStatus.withdrawn));
    }
    final withdrawn = current.copyWith(status: ApplicationStatus.withdrawn);
    await board.saveApplication(withdrawn, from: current.status);
    return Success(await _records.one(withdrawn));
  }

  @override
  Future<List<JobPosting>> allJobs() async {
    _check();
    await jobsHeldUntil;
    return board.allJobs();
  }

  @override
  Future<JobPosting?> findJob(JobPostingId id) async {
    _check();
    return board.findJob(id);
  }

  @override
  Future<List<JobApplication>> allApplications() async {
    _check();
    return board.allApplications();
  }

  @override
  Future<List<JobApplication>> applicationsOf(UserId studentId) async {
    _check();
    return board.applicationsOf(studentId);
  }

  @override
  Future<List<JobApplication>> applicationsFor(JobPostingId jobId) async {
    _check();
    return board.applicationsFor(jobId);
  }

  @override
  Future<JobApplication?> findApplication(JobApplicationId id) async {
    _check();
    return board.findApplication(id);
  }

  @override
  Future<Result<JobApplication>> createApplication({
    required JobPostingId jobId,
    required UserId studentId,
    required MotivationLetter letter,
    required DateTime appliedAt,
  }) async {
    _check();
    return board.createApplication(jobId: jobId, studentId: studentId, letter: letter, appliedAt: appliedAt);
  }

  @override
  Future<Result<JobApplication>> saveApplication(JobApplication application, {required ApplicationStatus from}) async {
    _check();
    return board.saveApplication(application, from: from);
  }

  @override
  Future<List<Candidate>> candidatesWithIds(Set<UserId> ids) => board.candidatesWithIds(ids);
}

final class FakeServerSessions implements SessionRepository {
  bool reachable = true;
  User user = student;
  final _expirations = StreamController<void>.broadcast();

  void expire() => _expirations.add(null);

  @override
  Future<User?> logIn({required String username, required String password}) async => user;

  @override
  Future<User?> current() async {
    if (!reachable) throw unreachable;
    return user;
  }

  @override
  Future<void> logOut() async {
    if (!reachable) throw unreachable;
  }

  @override
  Stream<void> get expirations => _expirations.stream;
}

final class FakeTimers {
  final delays = <Duration>[];
  final _callbacks = <void Function()>[];

  Timer start(Duration delay, void Function() callback) {
    delays.add(delay);
    _callbacks.add(callback);
    return _FakeTimer();
  }

  void fireLast() => _callbacks.last();
}

final class _FakeTimer implements Timer {
  var _active = true;

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;
}

LocalFirstApplications localFirst(LocalDatabase database, FakeServer server, {FakeTimers? timers}) =>
    LocalFirstApplications(
      database: database,
      jobs: server,
      applications: server,
      candidates: server,
      sender: server,
      clock: FixedClock(mondayMorning),
      timer: (timers ?? FakeTimers()).start,
    );

Future<ApplicationsSnapshot> snapshotOf(LocalFirstApplications local, User user) async =>
    (await local.watch(user).firstWhere((snapshot) => snapshot != null))!;
