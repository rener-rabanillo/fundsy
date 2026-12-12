import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// The entry a transaction ID belongs to: the whole transfer when the
/// transaction is a transfer leg, otherwise the transaction itself.
class GetTransactionEntry {
  const GetTransactionEntry(this._repository);

  final TransactionRepository _repository;

  /// Returns null when no transaction has [transactionId].
  Future<TransactionEntry?> call(String transactionId) async {
    if (transactionId.trim().isEmpty) throw ArgumentError('Transaction ID is required.', 'transactionId');
    final transaction = await _repository.getById(transactionId);
    if (transaction == null) return null;
    if (transaction.kind != TransactionKind.transfer) return SingleEntry(transaction);

    final transfer = await _repository.getTransferByTransactionId(transactionId);
    return transfer == null ? SingleEntry(transaction) : TransferEntry(transfer);
  }
}
