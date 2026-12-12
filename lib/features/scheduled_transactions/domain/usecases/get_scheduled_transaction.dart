import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/domain/repositories/scheduled_transaction_repository.dart';

class GetScheduledTransaction {
  const GetScheduledTransaction(this._repository);

  final ScheduledTransactionRepository _repository;

  Future<ScheduledTransaction?> call(String id) => _repository.getById(id);
}
