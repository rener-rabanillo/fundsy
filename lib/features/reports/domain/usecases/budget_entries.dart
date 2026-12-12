import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// A categorized transaction on an on-budget account.
typedef BudgetEntry = ({Transaction transaction, Category category});

/// The entries the reports count, with the same rules as the budgets and
/// the Home summary: on-budget accounts only, and only categorized entries
/// (opening balances and on-budget ↔ on-budget transfers are uncategorized,
/// so they're neither income nor expense). Transfer legs to or from
/// off-budget accounts are categorized, so they count.
Future<List<BudgetEntry>> loadBudgetEntries(
  ReportRange range, {
  required AccountRepository accounts,
  required TransactionRepository transactions,
  required CategoryRepository categories,
}) async {
  final (allAccounts, allCategories, rows) = await (
    accounts.getAll(),
    categories.getAll(),
    transactions.getAll(from: range.start, to: range.end),
  ).wait;
  final onBudgetIds = {
    for (final account in allAccounts)
      if (account.isOnBudget) account.id,
  };
  final byId = {for (final category in allCategories) category.id: category};
  return [
    for (final transaction in rows)
      if (onBudgetIds.contains(transaction.accountId) && byId[transaction.categoryId] != null)
        (transaction: transaction, category: byId[transaction.categoryId]!),
  ];
}
