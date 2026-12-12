import 'package:money2/money2.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/reports/domain/entities/income_expense_report.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';
import 'package:fundsy/features/reports/domain/usecases/budget_entries.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// Incomes vs Expenses for the week, month or year containing [day].
///
/// Received = income-categorized credits − debits; spent = expense-categorized
/// debits − credits (refunds). On-budget accounts only (see
/// [loadBudgetEntries]).
class GetIncomeExpenseReport {
  const GetIncomeExpenseReport(this._accounts, this._transactions, this._categories);

  final AccountRepository _accounts;
  final TransactionRepository _transactions;
  final CategoryRepository _categories;

  Future<IncomeExpenseReport> call(ReportPeriod period, {required DateTime day, required Currency currency}) async {
    final range = ReportRange.containing(period, day);
    final entries = await loadBudgetEntries(
      range,
      accounts: _accounts,
      transactions: _transactions,
      categories: _categories,
    );

    final zero = Money.fromIntWithCurrency(0, currency);
    final buckets = range.buckets;
    final received = List.filled(buckets.length, zero);
    final spent = List.filled(buckets.length, zero);

    for (final (:transaction, :category) in entries) {
      final index = buckets.indexWhere((bucket) => bucket.contains(transaction.occurredAt));
      if (index < 0) continue;
      switch (category.type) {
        case CategoryType.income:
          received[index] += transaction.signedAmount;
        case CategoryType.expense:
          spent[index] -= transaction.signedAmount;
      }
    }

    return IncomeExpenseReport(
      range: range,
      buckets: [
        for (final (index, bucket) in buckets.indexed)
          IncomeExpenseBucket(bucket: bucket, received: received[index], spent: spent[index]),
      ],
      totalReceived: received.fold(zero, (sum, value) => sum + value),
      totalSpent: spent.fold(zero, (sum, value) => sum + value),
    );
  }
}
