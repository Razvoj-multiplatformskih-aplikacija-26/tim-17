import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:use_cases/use_cases.dart';

import 'local/local_database.dart';

typedef RetryTimer = Timer Function(Duration delay, void Function() callback);

final class LocalFirstApplications
    implements ApplicationsFeed, ApplicationRepository, JobPostingRepository, CandidateRepository {
  LocalFirstApplications({
    required this.database,
    required this.jobs,
    required this.applications,
    required this.candidates,
    required this.sender,
    required this.clock,
    Random? random,
    RetryTimer? timer,
    this.retryDelays = const [
      Duration(seconds: 5),
      Duration(seconds: 15),
      Duration(seconds: 30),
      Duration(seconds: 60),
    ],
  }) : _random = random ?? Random.secure(),
       _timer = timer ?? Timer.new;

  final LocalDatabase database;
  final JobPostingRepository jobs;
  final ApplicationRepository applications;
  final CandidateRepository candidates;
  final WithdrawalSender sender;
  final Clock clock;
  final List<Duration> retryDelays;
  final Random _random;
  final RetryTimer _timer;
  Future<void>? _sending;
  var _sendAgain = false;
  Timer? _retry;
  var _closed = false;
  var _settled = 0;

  late final ApplicationRecords records = ApplicationRecords(jobs: _StoredJobs(this), candidates: this);

  @override
  Stream<ApplicationsSnapshot?> watch(User student) {
    final id = student.id.value;
    final refreshed = (database.select(database.refreshes)..where((r) => r.studentId.equals(id))).watchSingleOrNull();
    final stored = (database.select(database.storedApplications)..where((a) => a.studentId.equals(id))).watch();
    final queue =
        (database.select(database.outbox)
              ..where((o) => o.studentId.equals(id))
              ..orderBy([(o) => OrderingTerm.asc(o.id)]))
            .watch();
    return refreshed.combineLatest(stored, (refresh, rows) => (refresh, rows)).combineLatest(queue, (pair, changes) {
      final (refresh, rows) = pair;
      if (refresh == null) return null;
      return ApplicationsSnapshot(
        newestFirst([for (final row in rows) _record(row.contract)]),
        refreshedAt: refresh.refreshedAt,
        pending: {
          for (final change in changes)
            if (change.problem == null) JobApplicationId(change.applicationId),
        },
        rejections: [
          for (final change in changes)
            if (change.problem case final problem?)
              RejectedChange(
                key: change.idempotencyKey,
                applicationId: JobApplicationId(change.applicationId),
                reason: ProblemDto.fromJson(_object(problem)).toDomainError(),
              ),
        ],
      );
    });
  }

  @override
  Future<void> refresh(User student) async {
    try {
      while (!await _refreshed(student)) {}
    } on RepositoryException {
      if (_sending == null && !(_retry?.isActive ?? false)) unawaited(send());
      rethrow;
    }
    await send();
  }

  Future<bool> _refreshed(User student) async {
    final settled = _settled;
    final mine = await applications.applicationsOf(student.id);
    final postings = await jobs.allJobs();
    final visible = [
      for (final application in mine)
        if (AccessPolicy.canView(student, application)) application,
    ];
    final fresh = await ApplicationRecords(jobs: _ListedJobs(postings), candidates: candidates).of(visible);
    return database.transaction(() async {
      if (await _signedInId() != student.id.value) return true;
      if (settled != _settled) return false;
      final waiting = await _waiting(student.id.value);
      await (database.delete(
        database.storedApplications,
      )..where((a) => a.studentId.equals(student.id.value) & a.id.isNotIn(waiting))).go();
      await database.batch(
        (batch) => batch.insertAllOnConflictUpdate(database.storedApplications, [
          for (final record in fresh)
            if (!waiting.contains(record.id.value)) _row(record),
        ]),
      );
      await _replaceJobs(postings);
      await database
          .into(database.refreshes)
          .insertOnConflictUpdate(RefreshesCompanion.insert(studentId: student.id.value, refreshedAt: clock.now()));
      return true;
    });
  }

  @override
  Future<void> acknowledge(String changeKey) =>
      (database.delete(database.outbox)..where((o) => o.idempotencyKey.equals(changeKey) & o.problem.isNotNull())).go();

  @override
  Future<List<JobApplication>> allApplications() => applications.allApplications();

  @override
  Future<List<JobApplication>> applicationsFor(JobPostingId jobId) => applications.applicationsFor(jobId);

  @override
  Future<List<JobApplication>> applicationsOf(UserId studentId) async => [
    for (final row in await (database.select(
      database.storedApplications,
    )..where((a) => a.studentId.equals(studentId.value))).get())
      _record(row.contract).application,
  ];

  @override
  Future<JobApplication?> findApplication(JobApplicationId id) async {
    if (await _stored(id) case final record?) return record.application;
    return applications.findApplication(id);
  }

  @override
  Future<Result<JobApplication>> createApplication({
    required JobPostingId jobId,
    required UserId studentId,
    required MotivationLetter letter,
    required DateTime appliedAt,
  }) async {
    final result = await applications.createApplication(
      jobId: jobId,
      studentId: studentId,
      letter: letter,
      appliedAt: appliedAt,
    );
    if (result case Success(value: final application)) {
      _settled++;
      final job = await findJob(application.jobId);
      final candidate = (await candidatesWithIds({application.studentId})).firstOrNull;
      if (job != null && candidate != null) {
        await _store(ApplicationRecord(application: application, job: job, candidate: candidate));
      }
    }
    return result;
  }

  @override
  Future<Result<JobApplication>> saveApplication(JobApplication application, {required ApplicationStatus from}) async {
    if (application.status != ApplicationStatus.withdrawn) {
      return applications.saveApplication(application, from: from);
    }
    await database.transaction(() async {
      final student = await _signedInId();
      if (student == null) {
        throw const RepositoryException('Nobody is signed in', failure: RepositoryFailure.sessionExpired);
      }
      if (await _stored(application.id) case final record?) {
        await _store(ApplicationRecord(application: application, job: record.job, candidate: record.candidate));
      }
      await database
          .into(database.outbox)
          .insert(
            OutboxCompanion.insert(idempotencyKey: _newKey(), studentId: student, applicationId: application.id.value),
          );
    });
    unawaited(send());
    return Success(application);
  }

  @override
  Future<List<JobPosting>> allJobs() async {
    try {
      final fresh = await jobs.allJobs();
      await _replaceJobs(fresh);
      return fresh;
    } on RepositoryException catch (error) {
      if (error.failure == RepositoryFailure.sessionExpired) rethrow;
      final stored = await _storedJobs();
      if (stored.isEmpty) rethrow;
      return stored;
    }
  }

  @override
  Future<JobPosting?> findJob(JobPostingId id) async {
    final stored = await (database.select(database.storedJobs)..where((j) => j.id.equals(id.value))).getSingleOrNull();
    if (stored != null) return JobPostingDto.fromJson(_object(stored.contract)).toDomain();
    for (final row in await database.select(database.storedApplications).get()) {
      final record = _record(row.contract);
      if (record.job.id == id) return record.job;
    }
    return jobs.findJob(id);
  }

  @override
  Future<List<Candidate>> candidatesWithIds(Set<UserId> ids) async {
    final found = <UserId, Candidate>{};
    for (final row in await database.select(database.storedApplications).get()) {
      final candidate = _record(row.contract).candidate;
      if (ids.contains(candidate.id)) found[candidate.id] = candidate;
    }
    final missing = ids.difference(found.keys.toSet());
    if (missing.isNotEmpty) {
      for (final candidate in await candidates.candidatesWithIds(missing)) {
        found[candidate.id] = candidate;
      }
    }
    return [...found.values];
  }

  Future<void> send() {
    if (_closed) return Future.value();
    _sendAgain = _sending != null;
    return _sending ??= _sendAll().whenComplete(() => _sending = null);
  }

  Future<void> close() async {
    _closed = true;
    _retry?.cancel();
    await _sending;
  }

  Future<void> _sendAll() async {
    do {
      _sendAgain = false;
      while (!_closed && await _sendNext()) {}
    } while (_sendAgain && !_closed);
  }

  Future<bool> _sendNext() async {
    final student = await _signedInId();
    if (student == null) return false;
    final next =
        await (database.select(database.outbox)
              ..where((o) => o.studentId.equals(student) & o.problem.isNull())
              ..orderBy([(o) => OrderingTerm.asc(o.id)])
              ..limit(1))
            .getSingleOrNull();
    if (next == null) return false;
    final id = JobApplicationId(next.applicationId);
    final Result<ApplicationRecord> answer;
    try {
      answer = await sender.send(id, idempotencyKey: next.idempotencyKey);
    } on RepositoryException catch (error) {
      switch (error.failure) {
        case RepositoryFailure.refused:
          await _reject(next, ProblemDto(status: 400, code: 'refused', title: error.message));
          return true;
        case RepositoryFailure.sessionExpired:
          return false;
        case RepositoryFailure.unavailable || RepositoryFailure.unreachable || RepositoryFailure.serverError:
          await _later(next);
          return false;
      }
    }
    _retry?.cancel();
    switch (answer) {
      case Success(value: final record):
        _settled++;
        await database.transaction(() async {
          await (database.delete(database.outbox)..where((o) => o.id.equals(next.id))).go();
          if (!(await _waiting(student)).contains(id.value)) await _store(record);
        });
      case Failure(:final error):
        await _reject(next, error.toProblem());
    }
    return true;
  }

  Future<void> _later(OutboxData change) async {
    final attempts = change.attempts + 1;
    final delay = retryDelays[min(attempts, retryDelays.length) - 1];
    await (database.update(database.outbox)..where((o) => o.id.equals(change.id))).write(
      OutboxCompanion(attempts: Value(attempts), nextAttemptAt: Value(clock.now().add(delay))),
    );
    _retry?.cancel();
    if (!_closed) _retry = _timer(delay, () => unawaited(send()));
  }

  Future<void> _reject(OutboxData change, ProblemDto problem) async {
    _settled++;
    await (database.update(database.outbox)..where((o) => o.id.equals(change.id))).write(
      OutboxCompanion(problem: Value(jsonEncode(problem.toJson())), nextAttemptAt: const Value(null)),
    );
    final id = JobApplicationId(change.applicationId);
    try {
      final current = await applications.findApplication(id);
      final stored = await _stored(id);
      if (current != null && stored != null) {
        await _store(ApplicationRecord(application: current, job: stored.job, candidate: stored.candidate));
      }
    } on RepositoryException {
      return;
    }
  }

  Future<Set<String>> _waiting(String studentId) async => {
    for (final change in await (database.select(
      database.outbox,
    )..where((o) => o.studentId.equals(studentId) & o.problem.isNull())).get())
      change.applicationId,
  };

  Future<ApplicationRecord?> _stored(JobApplicationId id) async {
    final row = await (database.select(
      database.storedApplications,
    )..where((a) => a.id.equals(id.value))).getSingleOrNull();
    return row == null ? null : _record(row.contract);
  }

  Future<void> _store(ApplicationRecord record) async {
    final student = await _signedInId();
    if (student == null || student != record.application.studentId.value) return;
    await database.into(database.storedApplications).insertOnConflictUpdate(_row(record));
  }

  Future<void> _replaceJobs(List<JobPosting> postings) => database.transaction(() async {
    if (await _signedInId() == null) return;
    await database.delete(database.storedJobs).go();
    await database.batch(
      (batch) => batch.insertAll(database.storedJobs, [
        for (final job in postings)
          StoredJobsCompanion.insert(id: job.id.value, contract: jsonEncode(job.toDto().toJson())),
      ]),
    );
  });

  Future<List<JobPosting>> _storedJobs() async => [
    for (final row in await database.select(database.storedJobs).get())
      JobPostingDto.fromJson(_object(row.contract)).toDomain(),
  ];

  Future<List<JobPosting>> _knownJobs() async {
    final known = {for (final job in await _storedJobs()) job.id: job};
    for (final row in await database.select(database.storedApplications).get()) {
      final job = _record(row.contract).job;
      known.putIfAbsent(job.id, () => job);
    }
    return [...known.values];
  }

  Future<String?> _signedInId() async => (await database.select(database.signedInUsers).getSingleOrNull())?.id;

  StoredApplicationsCompanion _row(ApplicationRecord record) => StoredApplicationsCompanion.insert(
    id: record.id.value,
    studentId: record.application.studentId.value,
    contract: jsonEncode(record.toDto().toJson()),
  );

  String _newKey() {
    final bytes = [for (var i = 0; i < 16; i++) _random.nextInt(256)];
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = [for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0')].join();
    return [
      hex.substring(0, 8),
      hex.substring(8, 12),
      hex.substring(12, 16),
      hex.substring(16, 20),
      hex.substring(20),
    ].join('-');
  }

  static ApplicationRecord _record(String json) => ApplicationRecordDto.fromJson(_object(json)).toDomain();

  static Map<String, Object?> _object(String json) => jsonDecode(json) as Map<String, Object?>;
}

final class _StoredJobs implements JobPostingRepository {
  const _StoredJobs(this._local);

  final LocalFirstApplications _local;

  @override
  Future<List<JobPosting>> allJobs() => _local._knownJobs();

  @override
  Future<JobPosting?> findJob(JobPostingId id) => _local.findJob(id);
}

final class _ListedJobs implements JobPostingRepository {
  const _ListedJobs(this._jobs);

  final List<JobPosting> _jobs;

  @override
  Future<List<JobPosting>> allJobs() async => _jobs;

  @override
  Future<JobPosting?> findJob(JobPostingId id) async => _jobs.where((job) => job.id == id).firstOrNull;
}
