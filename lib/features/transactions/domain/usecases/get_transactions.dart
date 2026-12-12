import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

class GetTransactions {
  const GetTransactions(this._repository);

  final TransactionRepository _repository;

  /// Newest first. [from] is inclusive and [to] is exclusive.
  Future<List<Transaction>> call({String? accountId, String? categoryId, DateTime? from, DateTime? to}) {
    if (from != null && to != null && !from.isBefore(to)) {
      throw ArgumentError('The start must be before the end.', 'from');
    }
    return _repository.getAll(accountId: accountId, categoryId: categoryId, from: from, to: to);
  }
}
