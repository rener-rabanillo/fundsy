import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/home/domain/entities/home_summary.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// Builds the Home balance card for [month].
///
/// Only on-budget accounts count. Uncategorized entries (opening balances and
/// transfers between on-budget accounts) are neither received nor spent.
/// Transfer legs to or from off-budget accounts carry a category, so they are
/// counted like any other categorized entry.
class GetHomeSummary {
  const GetHomeSummary(this._accountRepository, this._transactionRepository, this._categoryRepository);

  final AccountRepository _accountRepository;
  final TransactionRepository _transactionRepository;
  final CategoryRepository _categoryRepository;

  Future<HomeSummary> call({required YearMonth month, required Currency currency}) async {
    final zero = Money.fromIntWithCurrency(0, currency);

    final onBudgetAccounts = (await _accountRepository.getAll()).where((account) => account.isOnBudget).toList();
    final onBudgetIds = {for (final account in onBudgetAccounts) account.id};
    final totalBalance = onBudgetAccounts.fold(zero, (sum, account) => sum + account.balance);

    final categoryTypes = {for (final category in await _categoryRepository.getAll()) category.id: category.type};
    final next = month.next;
    final transactions = await _transactionRepository.getAll(
      from: DateTime(month.year, month.month),
      to: DateTime(next.year, next.month),
    );

    var received = zero;
    var spent = zero;
    for (final transaction in transactions) {
      if (!onBudgetIds.contains(transaction.accountId)) continue;
      final type = categoryTypes[transaction.categoryId];
      switch (type) {
        case CategoryType.income:
          received += transaction.signedAmount;
        case CategoryType.expense:
          spent -= transaction.signedAmount;
        case null:
          break;
      }
    }

    return HomeSummary(month: month, totalBalance: totalBalance, received: received, spent: spent);
  }
}
