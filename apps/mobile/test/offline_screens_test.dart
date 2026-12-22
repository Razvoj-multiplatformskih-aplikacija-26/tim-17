import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/app.dart';
import 'package:mobile/data/fake_job_board.dart';
import 'package:mobile/data/fake_sessions.dart';
import 'package:mobile/dependencies.dart';
import 'package:mobile/screens/application_detail_screen.dart';
import 'package:mobile/widgets/application_card.dart';
import 'package:use_cases/use_cases.dart';

final _now = DateTime.utc(2026, 12, 14, 13, 32);

final class _Calendar implements DeviceCalendar {
  _Calendar(this.answer);

  final CalendarResult answer;
  final shifts = <ShiftDetails>[];

  @override
  Future<CalendarResult> addShift(ShiftDetails shift) async {
    shifts.add(shift);
    return answer;
  }
}

final class _ScriptedFeed implements ApplicationsFeed {
  _ScriptedFeed(this.board);

  final FakeJobBoard board;
  bool reachable = true;
  Set<JobApplicationId> pending = {};
  List<RejectedChange> rejections = [];
  final acknowledged = <String>[];
  final _snapshots = StreamController<ApplicationsSnapshot?>.broadcast();
  ApplicationsSnapshot? _latest;

  @override
  Stream<ApplicationsSnapshot?> watch(User student) => Stream.multi((listener) {
    listener.add(_latest);
    final changes = _snapshots.stream.listen(listener.add);
    listener.onCancel = changes.cancel;
  });

  Future<void> publish(User student) async {
    final records = await GetMyApplications(
      applications: board,
      records: ApplicationRecords(jobs: board, candidates: board),
    )(student);
    _latest = ApplicationsSnapshot(records, refreshedAt: _now, pending: pending, rejections: rejections);
    _snapshots.add(_latest);
  }

  @override
  Future<void> refresh(User student) async {
    if (_latest == null) await publish(student);
    if (!reachable) throw const RepositoryException('offline', failure: RepositoryFailure.unreachable);
  }

  @override
  Future<void> acknowledge(String changeKey) async {
    acknowledged.add(changeKey);
    rejections = [];
    _latest = ApplicationsSnapshot(_latest!.records, refreshedAt: _now, pending: pending);
    _snapshots.add(_latest);
  }
}

Future<(_ScriptedFeed, FakeJobBoard)> _open(
  WidgetTester tester, {
  bool reachable = true,
  Set<JobApplicationId> pending = const {},
  List<RejectedChange> rejections = const [],
  DeviceCalendar? calendar,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  final clock = FixedClock(_now);
  final board = FakeJobBoard(clock: clock, latency: Duration.zero);
  final feed = _ScriptedFeed(board)
    ..reachable = reachable
    ..pending = pending
    ..rejections = rejections;
  final dependencies = AppDependencies(
    clock: clock,
    jobs: board,
    applications: board,
    candidates: board,
    sessions: FakeSessions(AppDependencies.demoStudent),
    feed: feed,
    calendar: calendar,
  );
  await tester.pumpWidget(JoblyApp(dependencies: dependencies, themeMode: ThemeMode.light));
  await tester.pumpAndSettle();
  return (feed, board);
}

Future<void> _openMyApplications(WidgetTester tester) async {
  await tester.tap(find.text('Moje prijave').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('traka kaže da je aplikacija povezana i kada je poslednji put osvežila podatke', (tester) async {
    await _open(tester);
    await _openMyApplications(tester);

    expect(find.textContaining('Povezano · osveženo u'), findsOneWidget);
    expect(find.text('Pokušaj ponovo'), findsNothing);
  });

  testWidgets('bez veze podaci ostaju, traka to kaže i nudi ponovni pokušaj', (tester) async {
    await _open(tester, reachable: false);
    await _openMyApplications(tester);

    expect(find.textContaining('Nema veze sa serverom · podaci od'), findsOneWidget);
    expect(find.text('Pokušaj ponovo'), findsOneWidget);
    expect(find.byType(ApplicationCard), findsWidgets);
  });

  testWidgets('povlačenje koje čeka slanje ima oznaku na listi i na detalju', (tester) async {
    await _open(tester, reachable: false, pending: {const JobApplicationId('app-6')});
    await _openMyApplications(tester);

    final pending = find.text('Čeka slanje');
    await tester.scrollUntilVisible(pending, 200, scrollable: find.byType(Scrollable).first);
    expect(pending, findsOneWidget);

    unawaited(GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/applications/app-6'));
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationDetailScreen), findsOneWidget);
    expect(find.text('Čeka slanje'), findsOneWidget);
  });

  testWidgets('odbijena izmena se vidi sa razlogom dok je student ne potvrdi', (tester) async {
    const rejection = RejectedChange(
      key: 'key-1',
      applicationId: JobApplicationId('app-5'),
      reason: InvalidTransition(from: ApplicationStatus.rejected, to: ApplicationStatus.withdrawn),
    );
    final (feed, _) = await _open(tester, rejections: [rejection]);
    await _openMyApplications(tester);

    expect(find.text('Server je odbio izmenu.'), findsOneWidget);
    expect(find.text('Povlačenje nije primenjeno: prijava je u međuvremenu odbijena.'), findsOneWidget);

    await tester.tap(find.text('U redu'));
    await tester.pumpAndSettle();

    expect(feed.acknowledged, ['key-1']);
    expect(find.text('Server je odbio izmenu.'), findsNothing);
  });

  testWidgets('prijava na oglas bez veze je onemogućena uz objašnjenje', (tester) async {
    final (_, board) = await _open(tester, reachable: false);
    final (mine, jobs) = (await tester.runAsync(
      () async => (await board.applicationsOf(AppDependencies.demoStudent.id), await board.allJobs()),
    ))!;
    final applied = {for (final a in mine) a.jobId};
    final job = jobs.firstWhere((j) => j.isOpen && !applied.contains(j.id));

    unawaited(GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/jobs/${job.id.value}'));
    await tester.pumpAndSettle();

    final button = find.widgetWithText(OutlinedButton, 'Prijavi se');
    await tester.scrollUntilVisible(button, 200, scrollable: find.byType(Scrollable).last);
    expect(tester.widget<OutlinedButton>(button).onPressed, isNull);
    expect(
      find.text('Prijava na oglas traži vezu sa serverom, jer o slobodnom mestu odlučuje server.'),
      findsOneWidget,
    );
  });

  testWidgets('odjava upozori koliko izmena čeka slanje', (tester) async {
    await _open(tester, reachable: false, pending: {const JobApplicationId('app-6')});
    await _openMyApplications(tester);

    await tester.tap(find.byTooltip('Odjavi se'));
    await tester.pumpAndSettle();

    expect(find.textContaining('1 izmena čeka slanje.'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Odjavi se'));
    await tester.pumpAndSettle();

    expect(find.text('Prijava za studente'), findsOneWidget);
  });

  testWidgets('odjava bez izmena koje čekaju ide bez pitanja', (tester) async {
    await _open(tester);
    await _openMyApplications(tester);

    await tester.tap(find.byTooltip('Odjavi se'));
    await tester.pumpAndSettle();

    expect(find.text('Prijava za studente'), findsOneWidget);
  });

  Future<void> openAccepted(WidgetTester tester) async {
    await _openMyApplications(tester);
    unawaited(GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/applications/app-4'));
    await tester.pumpAndSettle();
  }

  testWidgets('prihvaćena prijava nudi dodavanje smene u kalendar', (tester) async {
    final calendar = _Calendar(CalendarResult.added);
    await _open(tester, calendar: calendar);
    await openAccepted(tester);

    final button = find.text('Dodaj u kalendar');
    await tester.scrollUntilVisible(button, 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(calendar.shifts.single.title, isNotEmpty);
    expect(find.text('Dodavanje u kalendar nije dostupno na ovom uređaju.'), findsNothing);
  });

  testWidgets('bez kalendara na uređaju dugme to kaže', (tester) async {
    await _open(tester, calendar: _Calendar(CalendarResult.unavailable));
    await openAccepted(tester);

    final button = find.text('Dodaj u kalendar');
    await tester.scrollUntilVisible(button, 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.text('Dodavanje u kalendar nije dostupno na ovom uređaju.'), findsOneWidget);
  });

  testWidgets('prijava koja nije prihvaćena nema dugme za kalendar', (tester) async {
    await _open(tester);
    await _openMyApplications(tester);
    unawaited(GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/applications/app-1'));
    await tester.pumpAndSettle();

    expect(find.text('Dodaj u kalendar'), findsNothing);
  });
}
