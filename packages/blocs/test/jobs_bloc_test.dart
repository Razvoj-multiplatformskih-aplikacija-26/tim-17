import 'package:bloc_test/bloc_test.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'in_memory_jobs.dart';

void main() {
  InMemoryJobBoard seeded() => InMemoryJobBoard(
    jobs: [
      job('j1', rate: 400, postedDay: 1),
      job('j2', rate: 600, city: 'Niš', postedDay: 3),
      job('full', workers: 1),
    ],
    applications: [application('a1', 'full', status: ApplicationStatus.accepted, by: other)],
  );

  JobsBloc build(InMemoryJobBoard jobs) => JobsBloc(
    getJobs: GetJobs(jobs: jobs),
    applyForJob: ApplyForJob(jobs: jobs, applications: jobs, records: recordsOf(jobs), clock: FixedClock(now)),
    student: student,
  );

  List<String> ids(JobsLoaded state) => [for (final j in state.visible) j.id.value];

  Future<void> loaded(JobsBloc bloc) async {
    bloc.add(const JobsRequested());
    await bloc.stream.firstWhere((s) => s is JobsReady);
  }

  blocTest<JobsBloc, JobsState>(
    'učitava oglase sortirane od najnovijeg',
    build: () => build(seeded()),
    act: (bloc) => bloc.add(const JobsRequested()),
    expect: () => [
      const JobsLoading(),
      isA<JobsLoaded>().having(ids, 'visible', ['j2', 'full', 'j1']),
    ],
  );

  blocTest<JobsBloc, JobsState>(
    'bez oglasa prikazuje prazno stanje',
    build: () => build(InMemoryJobBoard()),
    act: (bloc) => bloc.add(const JobsRequested()),
    expect: () => [const JobsLoading(), isA<JobsEmpty>().having((s) => s.isFiltered, 'filtered', isFalse)],
  );

  blocTest<JobsBloc, JobsState>(
    'greška pa Pokušaj ponovo',
    build: () => build(seeded()..failingRequests = 1),
    act: (bloc) => bloc
      ..add(const JobsRequested())
      ..add(const JobsRetried()),
    expect: () => [const JobsLoading(), isA<JobsFailure>(), const JobsLoading(), isA<JobsLoaded>()],
  );

  blocTest<JobsBloc, JobsState>(
    'filteri i sortiranje su događaji, a prazan rezultat je posebno stanje',
    build: () => build(seeded()),
    act: (bloc) async {
      await loaded(bloc);
      bloc
        ..add(const JobFiltersChanged(JobFilters(sort: JobSort.payHighest)))
        ..add(const JobFiltersChanged(JobFilters(cities: {'Niš'})))
        ..add(const JobFiltersChanged(JobFilters(cities: {'Subotica'})));
    },
    skip: 2,
    expect: () => [
      isA<JobsLoaded>().having(ids, 'visible', ['j2', 'full', 'j1']),
      isA<JobsLoaded>().having(ids, 'visible', ['j2']),
      isA<JobsEmpty>().having((s) => s.isFiltered, 'filtered', isTrue).having((s) => s.jobs.length, 'all', 3),
    ],
  );

  blocTest<JobsBloc, JobsState>(
    'prijava na oglas javlja uspeh',
    build: () => build(seeded()),
    act: (bloc) async {
      await loaded(bloc);
      bloc.add(ApplyRequested(const JobPostingId('j1'), letter()));
    },
    skip: 2,
    expect: () => [
      isA<JobsLoaded>().having((s) => s.applyingJobId, 'applying', const JobPostingId('j1')),
      isA<JobsLoaded>()
          .having((s) => s.applyingJobId, 'applying', isNull)
          .having((s) => s.notice, 'notice', isA<ApplicationSubmitted>()),
    ],
  );

  blocTest<JobsBloc, JobsState>(
    'prijava na popunjen oglas vraća grešku iz domena',
    build: () => build(seeded()),
    act: (bloc) async {
      await loaded(bloc);
      bloc.add(ApplyRequested(const JobPostingId('full'), letter()));
    },
    skip: 3,
    expect: () => [
      isA<JobsLoaded>().having(
        (s) => s.notice,
        'notice',
        const ApplicationRejected(JobPostingId('full'), NoSlotsLeft()),
      ),
    ],
  );

  blocTest<JobsBloc, JobsState>(
    'potvrđeno obaveštenje se briše',
    build: () => build(seeded()),
    act: (bloc) async {
      await loaded(bloc);
      bloc.add(ApplyRequested(const JobPostingId('j1'), letter()));
      await bloc.stream.firstWhere((s) => s is JobsReady && s.notice != null);
      bloc.add(const JobsNoticeAcknowledged());
    },
    skip: 4,
    expect: () => [isA<JobsLoaded>().having((s) => s.notice, 'notice', isNull)],
  );

  test('prekid veze pri prijavi javlja ApplicationFailed', () async {
    final jobs = seeded();
    final bloc = build(jobs)..add(const JobsRequested());
    await bloc.stream.firstWhere((s) => s is JobsLoaded);
    jobs.failingRequests = 1;
    bloc.add(ApplyRequested(const JobPostingId('j1'), letter()));
    final state = await bloc.stream.firstWhere((s) => s is JobsReady && s.notice != null) as JobsReady;
    expect(state.notice, isA<ApplicationFailed>().having((n) => n.cause, 'cause', isA<RepositoryException>()));
    await bloc.close();
  });

  test('odbijena prijava ponovo učitava oglase', () async {
    final jobs = seeded();
    final bloc = build(jobs)..add(const JobsRequested());
    await bloc.stream.firstWhere((s) => s is JobsLoaded);
    jobs.replaceJob(job('j1', status: JobStatus.closed));
    bloc.add(ApplyRequested(const JobPostingId('j1'), letter()));
    final state = await bloc.stream.firstWhere((s) => s is JobsReady && s.notice != null) as JobsReady;
    expect(state.notice, const ApplicationRejected(JobPostingId('j1'), JobClosed()));
    expect(state.find(const JobPostingId('j1'))?.status, JobStatus.closed);
    await bloc.close();
  });

  test('oglasi se učitavaju tek kada se student prijavi', () async {
    final jobs = seeded();
    final bloc = JobsBloc(
      getJobs: GetJobs(jobs: jobs),
      applyForJob: ApplyForJob(jobs: jobs, applications: jobs, records: recordsOf(jobs), clock: FixedClock(now)),
    )..add(const JobsRequested());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, isA<JobsLoading>());
    bloc.add(const JobsStudentChanged(student));
    await bloc.stream.firstWhere((s) => s is JobsLoaded);
    expect(bloc.student, student);
    await bloc.close();
  });

  test('osvežavanje donosi nove oglase bez stanja učitavanja', () async {
    final jobs = seeded();
    final bloc = build(jobs);
    await loaded(bloc);
    jobs.replaceJob(job('j1', status: JobStatus.closed));
    final states = <JobsState>[];
    final subscription = bloc.stream.listen(states.add);
    final refresh = JobsRefreshed();
    bloc.add(refresh);
    await refresh.handled;
    await subscription.cancel();
    expect(states.whereType<JobsLoading>(), isEmpty);
    expect((bloc.state as JobsReady).find(const JobPostingId('j1'))?.status, JobStatus.closed);
    await bloc.close();
  });

  test('posetilac bez naloga vidi i filtrira oglase, ali ne može da se prijavi', () async {
    final jobs = seeded();
    final bloc = JobsBloc.forVisitors(getJobs: GetJobs(jobs: jobs));
    await loaded(bloc);
    bloc.add(const JobFiltersChanged(JobFilters(cities: {'Niš'})));
    final filtered = await bloc.stream.firstWhere((s) => s is JobsLoaded) as JobsLoaded;
    expect(ids(filtered), ['j2']);
    bloc.add(ApplyRequested(const JobPostingId('j2'), letter()));
    await bloc.close();
    expect(jobs.applications, hasLength(1));
    expect((bloc.state as JobsReady).notice, isNull);
  });

  test('posetilac kome server ne odgovara vidi grešku, a ponovni pokušaj učitava oglase', () async {
    final bloc = JobsBloc.forVisitors(getJobs: GetJobs(jobs: seeded()..failingRequests = 1))
      ..add(const JobsRequested());
    final failed = await bloc.stream.firstWhere((s) => s is! JobsLoading);
    expect(failed, isA<JobsFailure>().having((s) => s.cause, 'cause', isA<RepositoryException>()));
    bloc.add(const JobsRetried());
    expect(await bloc.stream.firstWhere((s) => s is! JobsLoading), isA<JobsLoaded>());
    await bloc.close();
  });
}
