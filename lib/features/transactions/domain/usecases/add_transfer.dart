import 'package:fundsy/features/transactions/domain/entities/transfer.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:fundsy/features/transactions/domain/validators/transaction_validator.dart';

class AddTransfer {
  const AddTransfer(this._repository, this._validator);

  final TransactionRepository _repository;
  final TransactionValidator _validator;

  Future<void> call(Transfer transfer) async {
    await _validator.validateTransfer(transfer);
    await _repository.addTransfer(transfer);
  }
}
