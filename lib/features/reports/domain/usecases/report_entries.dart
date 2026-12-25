import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// A categorized transaction, on any account.
typedef ReportEntry = ({Transaction transaction, Category category});

/// The entries Incomes vs Expenses and Most Spent Categories count: every
/// categorized transaction on every account, on- and off-budget, open or
/// closed (user, 2026-12-19), so spending on a credit card or from savings
/// shows up. Opening balances (uncategorized) are neither income nor expense.
/// Transfers never count, even categorized ones (user, 2026-12-25): they move
/// the user's own money, and a credit card payment would count its purchases
/// a second time. Budgets vs Actuals doesn't use this: it reads the budgets,
/// which count on-budget accounts only, transfers out of the budget included.
Future<List<ReportEntry>> loadReportEntries(
  ReportRange range, {
  required TransactionRepository transactions,
  required CategoryRepository categories,
}) async {
  final (allCategories, rows) = await (categories.getAll(), transactions.getAll(from: range.start, to: range.end)).wait;
  final byId = {for (final category in allCategories) category.id: category};
  return [
    for (final transaction in rows)
      if (transaction.kind != TransactionKind.transfer)
        if (byId[transaction.categoryId] case final category?) (transaction: transaction, category: category),
  ];
}
