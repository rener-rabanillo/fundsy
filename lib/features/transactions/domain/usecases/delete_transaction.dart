import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

class DeleteTransaction {
  const DeleteTransaction(this._repository);

  final TransactionRepository _repository;

  Future<void> call(String id) async {
    if (id.trim().isEmpty) throw ArgumentError('Transaction ID is required.', 'id');
    await _repository.delete(id);
  }
}
