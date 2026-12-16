import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'in_memory_jobs.dart';

final class ManualFeed implements ApplicationsFeed {
  final snapshots = StreamController<ApplicationsSnapshot?>.broadcast();
  final acknowledged = <String>[];
  var failRefresh = false;

  @override
  Stream<ApplicationsSnapshot?> watch(User student) => snapshots.stream;

  @override
  Future<void> refresh(User student) async {
    if (failRefresh) throw const RepositoryException('No network', failure: RepositoryFailure.unreachable);
  }

  @override
  Future<void> acknowledge(String changeKey) async => acknowledged.add(changeKey);
}

void main() {
  InMemoryJobBoard seeded() => InMemoryJobBoard(
    jobs: [job('j1'), job('j2')],
    applications: [
      application('a1', 'j1', day: 1),
      application('a2', 'j2', status: ApplicationStatus.completed, day: 5),
      application('a3', 'j1', by: other),
    ],
  );

  MyApplicationsBloc over(ApplicationsFeed feed, InMemoryJobBoard jobs) => MyApplicationsBloc(
    watchMyApplications: WatchMyApplications(feed: feed),
    refreshMyApplications: RefreshMyApplications(feed: feed),
    acknowledgeRejection: AcknowledgeRejection(feed: feed),
    withdrawApplication: WithdrawApplication(applications: jobs, records: recordsOf(jobs)),
    student: student,
  );

  MyApplicationsBloc build(InMemoryJobBoard jobs) => over(
    OnlineApplicationsFeed(
      getMyApplications: GetMyApplications(applications: jobs, records: recordsOf(jobs)),
      clock: FixedClock(now),
    ),
    jobs,
  );

  Future<void> loaded(MyApplicationsBloc bloc) async {
    bloc.add(const MyApplicationsRequested());
    await bloc.stream.firstWhere((s) => s is MyApplicationsLoaded);
  }

  blocTest<MyApplicationsBloc, MyApplicationsState>(
    'učitava samo prijave studenta, najnovije prvo, sa vremenom osvežavanja',
    build: () => build(seeded()),
    act: (bloc) => bloc.add(const MyApplicationsRequested()),
    expect: () => [
      const MyApplicationsLoading(),
      isA<MyApplicationsLoaded>()
          .having((s) => [for (final r in s.applications) r.id.value], 'ids', ['a2', 'a1'])
          .having((s) => s.refreshedAt, 'refreshedAt', now)
          .having((s) => s.isConnected, 'connected', isTrue),
    ],
  );

  blocTest<MyApplicationsBloc, MyApplicationsState>(
    'bez prijava prikazuje prazno stanje',
    build: () => build(InMemoryJobBoard(jobs: [job('j1')])),
    act: (bloc) => bloc.add(const MyApplicationsRequested()),
    expect: () => [const MyApplicationsLoading(), MyApplicationsEmpty(refreshedAt: now)],
  );

  blocTest<MyApplicationsBloc, MyApplicationsState>(
    'greška bez podataka pa Pokušaj ponovo vraća podatke',
    build: () => build(seeded()..failingRequests = 1),
    act: (bloc) async {
      bloc.add(const MyApplicationsRequested());
      await bloc.stream.firstWhere((s) => s is MyApplicationsFailure);
      bloc.add(const MyApplicationsRetried());
    },
    expect: () => [
      const MyApplicationsLoading(),
      isA<MyApplicationsFailure>().having((s) => s.cause, 'cause', isA<RepositoryException>()),
      const MyApplicationsLoading(),
      isA<MyApplicationsLoaded>(),
    ],
  );

  test('neuspelo osvežavanje ostavlja poslednje podatke uz razlog, a uspešno ga briše', () async {
    final jobs = seeded();
    final bloc = build(jobs);
    await loaded(bloc);
    jobs.failingRequests = 1;
    final failed = MyApplicationsRefreshed();
    bloc.add(failed);
    await failed.handled;
    final offline = bloc.state as MyApplicationsLoaded;
    expect(offline.applications, hasLength(2));
    expect(offline.refreshFailure, isA<RepositoryException>());
    expect(offline.isConnected, isFalse);
    final again = MyApplicationsRefreshed();
    bloc.add(again);
    await again.handled;
    expect((bloc.state as MyApplicationsLoaded).isConnected, isTrue);
    await bloc.close();
  });

  blocTest<MyApplicationsBloc, MyApplicationsState>(
    'filter po stanju menja vidljive prijave',
    build: () => build(seeded()),
    act: (bloc) async {
      await loaded(bloc);
      bloc.add(const MyApplicationsFilterChanged(ApplicationStatus.completed));
    },
    skip: 2,
    expect: () => [
      isA<MyApplicationsLoaded>().having((s) => s.filter, 'filter', ApplicationStatus.completed).having(
        (s) => [for (final r in s.visible) r.id.value],
        'visible',
        ['a2'],
      ),
    ],
  );

  blocTest<MyApplicationsBloc, MyApplicationsState>(
    'povlačenje označi prijavu u toku, pa joj promeni stanje',
    build: () => build(seeded()),
    act: (bloc) async {
      await loaded(bloc);
      bloc.add(const WithdrawRequested(JobApplicationId('a1')));
    },
    skip: 2,
    expect: () => [
      isA<MyApplicationsLoaded>().having((s) => s.withdrawingId, 'withdrawing', const JobApplicationId('a1')),
      isA<MyApplicationsLoaded>()
          .having((s) => s.withdrawingId, 'withdrawing', isNull)
          .having((s) => s.find(const JobApplicationId('a1'))?.status, 'status', ApplicationStatus.withdrawn)
          .having((s) => s.applications.length, 'count', 2)
          .having((s) => s.notice, 'notice', isA<ApplicationWithdrawn>()),
    ],
  );

  blocTest<MyApplicationsBloc, MyApplicationsState>(
    'povlačenje završene prijave vraća grešku iz domena',
    build: () => build(seeded()),
    act: (bloc) async {
      await loaded(bloc);
      bloc.add(const WithdrawRequested(JobApplicationId('a2')));
    },
    skip: 3,
    expect: () => [
      isA<MyApplicationsLoaded>().having(
        (s) => s.notice,
        'notice',
        const WithdrawRejected(InvalidTransition(from: ApplicationStatus.completed, to: ApplicationStatus.withdrawn)),
      ),
    ],
  );

  blocTest<MyApplicationsBloc, MyApplicationsState>(
    'prekid veze pri povlačenju ostavlja podatke i javlja grešku',
    build: () => build(seeded()),
    act: (bloc) async {
      bloc.add(const MyApplicationsRequested());
      await bloc.stream.firstWhere((s) => s is MyApplicationsLoaded);
      (bloc.withdrawApplication.applications as InMemoryJobBoard).failingRequests = 1;
      bloc.add(const WithdrawRequested(JobApplicationId('a1')));
    },
    skip: 3,
    expect: () => [
      isA<MyApplicationsLoaded>()
          .having((s) => s.find(const JobApplicationId('a1'))?.status, 'status', ApplicationStatus.pending)
          .having((s) => s.withdrawingId, 'withdrawing', isNull)
          .having((s) => s.notice, 'notice', isA<WithdrawFailed>()),
    ],
  );

  test('odbijeno povlačenje ponovo učitava prijave', () async {
    final jobs = seeded();
    final bloc = build(jobs)..add(const MyApplicationsRequested());
    await bloc.stream.firstWhere((s) => s is MyApplicationsLoaded);
    jobs.replaceApplication(application('a1', 'j1', status: ApplicationStatus.rejected));
    bloc.add(const WithdrawRequested(JobApplicationId('a1')));
    final state = await bloc.stream.firstWhere(
      (s) =>
          s is MyApplicationsLoaded &&
          s.notice != null &&
          s.find(const JobApplicationId('a1'))?.status == ApplicationStatus.rejected,
    ) as MyApplicationsLoaded;
    expect(state.notice, isA<WithdrawRejected>());
    await bloc.close();
  });

  test('promena studenta prati njegove prijave', () async {
    final jobs = seeded();
    final bloc = build(jobs);
    await loaded(bloc);
    bloc.add(const MyApplicationsStudentChanged(other));
    final state = await bloc.stream.firstWhere((s) => s is MyApplicationsLoaded) as MyApplicationsLoaded;
    expect([for (final r in state.applications) r.id.value], ['a3']);
    await bloc.close();
  });

  test('osvežavanje javlja kada je završeno, a ekran dobija promenu iz toka', () async {
    final jobs = seeded();
    final bloc = build(jobs);
    await loaded(bloc);
    jobs.replaceApplication(application('a1', 'j1', status: ApplicationStatus.accepted));
    final refresh = MyApplicationsRefreshed();
    bloc.add(refresh);
    await refresh.handled;
    await pumpEventQueue();
    expect((bloc.state as MyApplicationsLoaded).find(const JobApplicationId('a1'))?.status, ApplicationStatus.accepted);
    await bloc.close();
  });

  test('tok donosi izmene koje čekaju slanje i odbijene izmene, i bez mreže', () async {
    final jobs = seeded();
    final records = await GetMyApplications(applications: jobs, records: recordsOf(jobs))(student);
    final feed = ManualFeed()..failRefresh = true;
    final bloc = over(feed, jobs)..add(const MyApplicationsRequested());
    await bloc.stream.firstWhere((s) => s is MyApplicationsFailure);
    const rejection = RejectedChange(
      key: 'k-1',
      applicationId: JobApplicationId('a2'),
      reason: InvalidTransition(from: ApplicationStatus.completed, to: ApplicationStatus.withdrawn),
    );
    feed.snapshots.add(
      ApplicationsSnapshot(
        records,
        refreshedAt: now,
        pending: {const JobApplicationId('a1')},
        rejections: const [rejection],
      ),
    );
    final state = await bloc.stream.firstWhere((s) => s is MyApplicationsLoaded) as MyApplicationsLoaded;
    expect(state.isPending(const JobApplicationId('a1')), isTrue);
    expect(state.rejectionOf(const JobApplicationId('a2')), rejection);
    expect(state.isConnected, isFalse);
    bloc.add(const MyApplicationsRejectionAcknowledged('k-1'));
    await pumpEventQueue();
    expect(feed.acknowledged, ['k-1']);
    await bloc.close();
  });
}
