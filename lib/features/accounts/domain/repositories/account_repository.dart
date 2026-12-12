import 'package:money2/money2.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';

abstract interface class AccountRepository {
  Future<List<Account>> getAll();

  /// Returns null when no account has [id].
  Future<Account?> getById(String id);

  /// Creates the account. A non-zero [openingBalance] is recorded as an
  /// `opening_balance` transaction dated [openingDate].
  Future<void> add(Account account, {Money? openingBalance, DateTime? openingDate});

  /// Updates details. The type can't change and [Account.balance] is ignored.
  Future<void> update(Account account);

  Future<void> close(String id, bool value);

  /// Hard delete. Throws `DependencyException` when the account has
  /// transactions (other than its opening balance) or scheduled transactions.
  Future<void> delete(String id);
}
