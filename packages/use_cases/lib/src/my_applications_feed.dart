import 'dart:async';

import 'package:domain/domain.dart';

import 'clock.dart';
import 'get_my_applications.dart';
import 'ports/applications_feed.dart';

final class WatchMyApplications {
  const WatchMyApplications({required this.feed});

  final ApplicationsFeed feed;

  Stream<ApplicationsSnapshot?> call(User student) => feed.watch(student);
}

final class RefreshMyApplications {
  const RefreshMyApplications({required this.feed});

  final ApplicationsFeed feed;

  Future<void> call(User student) => feed.refresh(student);
}

final class AcknowledgeRejection {
  const AcknowledgeRejection({required this.feed});

  final ApplicationsFeed feed;

  Future<void> call(String changeKey) => feed.acknowledge(changeKey);
}

final class OnlineApplicationsFeed implements ApplicationsFeed {
  OnlineApplicationsFeed({required this.getMyApplications, required this.clock});

  final GetMyApplications getMyApplications;
  final Clock clock;
  final _latest = <UserId, ApplicationsSnapshot>{};
  final _changes = StreamController<(UserId, ApplicationsSnapshot)>.broadcast();

  @override
  Stream<ApplicationsSnapshot?> watch(User student) => Stream.multi((listener) {
    listener.add(_latest[student.id]);
    final changes = _changes.stream
        .where((change) => change.$1 == student.id)
        .listen((change) => listener.add(change.$2));
    listener.onCancel = changes.cancel;
  });

  @override
  Future<void> refresh(User student) async {
    final snapshot = ApplicationsSnapshot(await getMyApplications(student), refreshedAt: clock.now());
    _latest[student.id] = snapshot;
    _changes.add((student.id, snapshot));
  }

  @override
  Future<void> acknowledge(String changeKey) async {}
}
