import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/accounts/domain/validators/account_validator.dart';

class UpdateAccount {
  const UpdateAccount(this._repository);

  final AccountRepository _repository;

  Future<void> call(Account account) async {
    AccountValidator.validate(account);
    await _repository.update(account);
  }
}
