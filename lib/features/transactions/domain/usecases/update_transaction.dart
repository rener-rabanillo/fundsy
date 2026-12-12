import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:fundsy/features/transactions/domain/validators/transaction_validator.dart';

class UpdateTransaction {
  const UpdateTransaction(this._repository, this._validator);

  final TransactionRepository _repository;
  final TransactionValidator _validator;

  Future<void> call(Transaction transaction) async {
    await _validator.validateTransaction(transaction);
    await _repository.update(transaction);
  }
}
