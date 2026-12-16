import 'package:domain/domain.dart';

abstract interface class ApplicationsFeed {
  Stream<ApplicationsSnapshot?> watch(User student);

  Future<void> refresh(User student);

  Future<void> acknowledge(String changeKey);
}

final class ApplicationsSnapshot {
  const ApplicationsSnapshot(
    this.records, {
    required this.refreshedAt,
    this.pending = const {},
    this.rejections = const [],
  });

  final List<ApplicationRecord> records;
  final DateTime refreshedAt;

  final Set<JobApplicationId> pending;

  final List<RejectedChange> rejections;
}

final class RejectedChange {
  const RejectedChange({required this.key, required this.applicationId, required this.reason});

  final String key;
  final JobApplicationId applicationId;

  final DomainError? reason;

  @override
  bool operator ==(Object other) =>
      other is RejectedChange && other.key == key && other.applicationId == applicationId && other.reason == reason;

  @override
  int get hashCode => Object.hash(key, applicationId, reason);

  @override
  String toString() => 'RejectedChange($key, ${applicationId.value}, $reason)';
}
