import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// The transactions a budget counts: the category's entries in [YearMonth]
/// on on-budget accounts, newest first. Entries on off-budget accounts
/// (credit, asset, liability, loan) are left out, like in the budget's spent
/// amount.
class GetBudgetTransactions {
  const GetBudgetTransactions(this._transactions, this._accounts);

  final TransactionRepository _transactions;
  final AccountRepository _accounts;

  Future<List<Transaction>> call(String categoryId, YearMonth month) async {
    if (categoryId.trim().isEmpty) throw ArgumentError('Category ID is required.', 'categoryId');
    final next = month.next;
    final (accounts, transactions) = await (
      _accounts.getAll(),
      _transactions.getAll(
        categoryId: categoryId,
        from: DateTime(month.year, month.month),
        to: DateTime(next.year, next.month),
      ),
    ).wait;
    final onBudgetIds = {
      for (final account in accounts)
        if (account.isOnBudget) account.id,
    };
    return [
      for (final transaction in transactions)
        if (onBudgetIds.contains(transaction.accountId)) transaction,
    ];
  }
}
