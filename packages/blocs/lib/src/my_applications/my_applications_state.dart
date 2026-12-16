part of 'my_applications_bloc.dart';

sealed class MyApplicationsState extends Equatable {
  const MyApplicationsState();

  @override
  List<Object?> get props => const [];

  @override
  String toString() => '$runtimeType';
}

final class MyApplicationsLoading extends MyApplicationsState {
  const MyApplicationsLoading();
}

final class MyApplicationsFailure extends MyApplicationsState {
  const MyApplicationsFailure(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];

  @override
  String toString() => 'MyApplicationsFailure($cause)';
}

sealed class MyApplicationsReady extends MyApplicationsState {
  const MyApplicationsReady({this.refreshedAt, this.refreshFailure, this.rejections = const []});

  final DateTime? refreshedAt;
  final Object? refreshFailure;
  final List<RejectedChange> rejections;

  bool get isConnected => refreshFailure == null;

  MyApplicationsReady withRefreshFailure(Object? cause);

  @override
  List<Object?> get props => [refreshedAt, refreshFailure, rejections];
}

final class MyApplicationsEmpty extends MyApplicationsReady {
  const MyApplicationsEmpty({super.refreshedAt, super.refreshFailure, super.rejections});

  @override
  MyApplicationsEmpty withRefreshFailure(Object? cause) =>
      MyApplicationsEmpty(refreshedAt: refreshedAt, refreshFailure: cause, rejections: rejections);
}

final class MyApplicationsLoaded extends MyApplicationsReady {
  const MyApplicationsLoaded({
    required this.applications,
    this.filter,
    this.withdrawingId,
    this.notice,
    this.pending = const {},
    super.refreshedAt,
    super.refreshFailure,
    super.rejections,
  });

  final List<ApplicationRecord> applications;
  final ApplicationStatus? filter;
  final JobApplicationId? withdrawingId;
  final MyApplicationsNotice? notice;
  final Set<JobApplicationId> pending;

  List<ApplicationRecord> get visible => [
    for (final record in applications)
      if (filter == null || record.status == filter) record,
  ];

  int countOf(ApplicationStatus status) => applications.where((r) => r.status == status).length;

  ApplicationRecord? find(JobApplicationId id) => applications.where((r) => r.id == id).firstOrNull;

  bool canWithdraw(ApplicationRecord record) => canTransition(record.status, ApplicationStatus.withdrawn);

  bool isPending(JobApplicationId id) => pending.contains(id);

  RejectedChange? rejectionOf(JobApplicationId id) => rejections.where((r) => r.applicationId == id).firstOrNull;

  bool get isBusy => withdrawingId != null;

  @override
  MyApplicationsLoaded withRefreshFailure(Object? cause) => copyWith(refreshFailure: () => cause);

  MyApplicationsLoaded copyWith({
    List<ApplicationRecord>? applications,
    ApplicationStatus? Function()? filter,
    JobApplicationId? Function()? withdrawingId,
    MyApplicationsNotice? Function()? notice,
    Set<JobApplicationId>? pending,
    DateTime? refreshedAt,
    Object? Function()? refreshFailure,
    List<RejectedChange>? rejections,
  }) => MyApplicationsLoaded(
    applications: applications ?? this.applications,
    filter: filter == null ? this.filter : filter(),
    withdrawingId: withdrawingId == null ? this.withdrawingId : withdrawingId(),
    notice: notice == null ? this.notice : notice(),
    pending: pending ?? this.pending,
    refreshedAt: refreshedAt ?? this.refreshedAt,
    refreshFailure: refreshFailure == null ? this.refreshFailure : refreshFailure(),
    rejections: rejections ?? this.rejections,
  );

  @override
  List<Object?> get props => [...super.props, applications, filter, withdrawingId, notice, pending];

  @override
  String toString() => [
    'MyApplicationsLoaded(${applications.length}',
    if (filter case final status?) ', filter ${status.name}',
    if (withdrawingId case final id?) ', withdrawing ${id.value}',
    if (notice case final notice?) ', ${notice.runtimeType}',
    if (pending.isNotEmpty) ', ${pending.length} pending',
    if (rejections.isNotEmpty) ', ${rejections.length} rejected',
    if (refreshFailure != null) ', not refreshed',
    ')',
  ].join();
}

sealed class MyApplicationsNotice extends Equatable {
  const MyApplicationsNotice();

  @override
  List<Object?> get props => const [];
}

final class ApplicationWithdrawn extends MyApplicationsNotice {
  const ApplicationWithdrawn(this.record);

  final ApplicationRecord record;

  @override
  List<Object?> get props => [record];
}

final class WithdrawRejected extends MyApplicationsNotice {
  const WithdrawRejected(this.error);

  final DomainError error;

  @override
  List<Object?> get props => [error];
}

final class WithdrawFailed extends MyApplicationsNotice {
  const WithdrawFailed(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}
