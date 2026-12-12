import 'package:money2/money2.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/accounts/domain/validators/account_validator.dart';

class AddAccount {
  const AddAccount(this._repository);

  final AccountRepository _repository;

  /// [openingBalance] uses the account's sign convention: negative for money
  /// owed on credit, liability and loan accounts.
  Future<void> call(Account account, {Money? openingBalance, DateTime? openingDate}) async {
    AccountValidator.validate(account);
    if (openingBalance != null) {
      AccountValidator.validateOpeningBalance(account.type, openingBalance);
    }
    await _repository.add(account, openingBalance: openingBalance, openingDate: openingDate);
  }
}
