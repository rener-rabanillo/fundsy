import 'package:fundsy/features/scheduled_transactions/domain/repositories/scheduled_transaction_repository.dart';

/// Deletes a schedule. Transactions it already posted are kept.
class DeleteScheduledTransaction {
  const DeleteScheduledTransaction(this._repository);

  final ScheduledTransactionRepository _repository;

  Future<void> call(String id) => _repository.delete(id);
}
