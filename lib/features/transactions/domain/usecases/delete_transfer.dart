import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

class DeleteTransfer {
  const DeleteTransfer(this._repository);

  final TransactionRepository _repository;

  Future<void> call(String id) async {
    if (id.trim().isEmpty) throw ArgumentError('Transfer ID is required.', 'id');
    await _repository.deleteTransfer(id);
  }
}
