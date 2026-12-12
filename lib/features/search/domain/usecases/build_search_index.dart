import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/goals/domain/repositories/goal_repository.dart';
import 'package:fundsy/features/search/domain/services/search_index.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:fundsy/features/transactions/domain/usecases/get_transaction_entries.dart';

/// Loads every account, category, goal and transaction (transfers as one
/// entry) and indexes them for search.
class BuildSearchIndex {
  const BuildSearchIndex(this._accounts, this._categories, this._goals, this._transactions);

  final AccountRepository _accounts;
  final CategoryRepository _categories;
  final GoalRepository _goals;
  final TransactionRepository _transactions;

  Future<SearchIndex> call() async {
    final (accounts, categories, goals, transactions) = await (
      _accounts.getAll(),
      _categories.getAll(),
      _goals.getAll(),
      GetTransactionEntries(_transactions)(),
    ).wait;
    return SearchIndex.build(accounts: accounts, categories: categories, goals: goals, transactions: transactions);
  }
}
