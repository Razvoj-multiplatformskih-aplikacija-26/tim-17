import 'package:domain/domain.dart';

abstract interface class WithdrawalSender {
  Future<Result<ApplicationRecord>> send(JobApplicationId id, {required String idempotencyKey});
}
