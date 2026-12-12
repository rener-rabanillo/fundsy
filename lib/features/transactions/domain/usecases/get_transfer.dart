import 'package:fundsy/features/transactions/domain/entities/transfer.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

class GetTransfer {
  const GetTransfer(this._repository);

  final TransactionRepository _repository;

  /// Looks up by transfer ID, or by the ID of either leg.
  Future<Transfer?> call({String? id, String? transactionId}) {
    if ((id == null) == (transactionId == null)) {
      throw ArgumentError('Pass exactly one of id or transactionId.');
    }
    return id != null ? _repository.getTransfer(id) : _repository.getTransferByTransactionId(transactionId!);
  }
}
