import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

class GetTransaction {
  const GetTransaction(this._repository);

  final TransactionRepository _repository;

  Future<Transaction?> call(String id) {
    if (id.trim().isEmpty) throw ArgumentError('Transaction ID is required.', 'id');
    return _repository.getById(id);
  }
}
