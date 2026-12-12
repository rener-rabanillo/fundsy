import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:fundsy/features/transactions/domain/validators/transaction_validator.dart';

/// Records a user-entered income, expense or opening balance.
class AddTransaction {
  const AddTransaction(this._repository, this._validator);

  final TransactionRepository _repository;
  final TransactionValidator _validator;

  Future<void> call(Transaction transaction) async {
    if (transaction.automation != null) {
      throw ArgumentError('Automated transactions are created by their rules.', 'automation');
    }
    await _validator.validateTransaction(transaction);
    await _repository.add(transaction);
  }
}
