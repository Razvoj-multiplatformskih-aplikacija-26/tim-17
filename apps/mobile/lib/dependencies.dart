import 'package:api_client/api_client.dart';
import 'package:domain/domain.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:use_cases/use_cases.dart';

import 'data/fake_job_board.dart';
import 'data/fake_sessions.dart';
import 'data/local/local_database.dart';
import 'data/local_first_applications.dart';
import 'data/local_first_sessions.dart';
import 'data/plugin_device_calendar.dart';
import 'data/seed.dart';

final class AppDependencies {
  AppDependencies({
    required this.clock,
    required JobPostingRepository jobs,
    required ApplicationRepository applications,
    required CandidateRepository candidates,
    required SessionRepository sessions,
    ApplicationsFeed? feed,
    ApplicationRecords? records,
    DeviceCalendar? calendar,
    this.fakeJobBoard,
  }) : addShiftToCalendar = AddShiftToCalendar(calendar: calendar ?? PluginDeviceCalendar()),
       feed =
           feed ??
           OnlineApplicationsFeed(
             getMyApplications: GetMyApplications(
               applications: applications,
               records: ApplicationRecords(jobs: jobs, candidates: candidates),
             ),
             clock: clock,
           ),
       getJobs = GetJobs(jobs: jobs),
       applyForJob = ApplyForJob(
         jobs: jobs,
         applications: applications,
         records: records ?? ApplicationRecords(jobs: jobs, candidates: candidates),
         clock: clock,
       ),
       withdrawApplication = WithdrawApplication(
         applications: applications,
         records: records ?? ApplicationRecords(jobs: jobs, candidates: candidates),
       ),
       logIn = LogIn(sessions: sessions),
       restoreSession = RestoreSession(sessions: sessions),
       logOut = LogOut(sessions: sessions),
       sessionExpirations = sessions.expirations;

  factory AppDependencies.server({
    required Uri baseUri,
    required TokenStore tokens,
    Clock clock = const SystemClock(),
    LocalDatabase? localDatabase,
  }) {
    final api = ApiClient(baseUri: baseUri, tokens: tokens);
    final board = HttpJobBoard(api);
    final database =
        localDatabase ??
        LocalDatabase(
          driftDatabase(
            name: 'jobly',
            native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
          ),
        );
    final local = LocalFirstApplications(
      database: database,
      jobs: board,
      applications: board,
      candidates: board,
      sender: board,
      clock: clock,
    );
    return AppDependencies(
      clock: clock,
      jobs: local,
      applications: local,
      candidates: local,
      sessions: LocalFirstSessions(remote: HttpSessionRepository(api), database: database),
      feed: local,
      records: local.records,
    );
  }

  factory AppDependencies.fake({Clock clock = const SystemClock(), Duration? latency, bool signedIn = true}) {
    final board = latency == null ? FakeJobBoard(clock: clock) : FakeJobBoard(clock: clock, latency: latency);
    return AppDependencies(
      clock: clock,
      jobs: board,
      applications: board,
      candidates: board,
      sessions: FakeSessions(demoStudent, signedIn: signedIn),
      fakeJobBoard: board,
    );
  }

  static const demoStudent = User(
    id: currentStudentId,
    username: 'student1',
    role: UserRole.student,
    firstName: 'Nikola',
    lastName: 'Petrović',
  );

  final Clock clock;
  final GetJobs getJobs;
  final ApplyForJob applyForJob;
  final ApplicationsFeed feed;
  late final WatchMyApplications watchMyApplications = WatchMyApplications(feed: feed);
  late final RefreshMyApplications refreshMyApplications = RefreshMyApplications(feed: feed);
  late final AcknowledgeRejection acknowledgeRejection = AcknowledgeRejection(feed: feed);
  final WithdrawApplication withdrawApplication;
  final AddShiftToCalendar addShiftToCalendar;
  final LogIn logIn;
  final RestoreSession restoreSession;
  final LogOut logOut;
  final Stream<void> sessionExpirations;
  final FakeJobBoard? fakeJobBoard;
}
