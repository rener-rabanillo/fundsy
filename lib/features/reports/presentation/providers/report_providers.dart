import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/reports/domain/entities/category_spending.dart';
import 'package:fundsy/features/reports/domain/entities/income_expense_report.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';
import 'package:fundsy/features/reports/domain/usecases/get_income_expense_report.dart';
import 'package:fundsy/features/reports/domain/usecases/get_most_spent_categories.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:fundsy/core/providers/local_data.dart';

/// Incomes vs Expenses for the current week, month or year. Reloads by
/// itself after local writes (`reloadOnChanges`).
final incomeExpenseReportProvider = FutureProvider.autoDispose.family<IncomeExpenseReport, ReportPeriod>((
  ref,
  period,
) async {
  reloadOnChanges(ref, LocalTables.finance);
  final getReport = GetIncomeExpenseReport(
    await ref.watch(accountRepositoryProvider.future),
    await ref.watch(transactionRepositoryProvider.future),
    ref.watch(categoryRepositoryProvider),
  );
  return getReport(period, day: DateTime.now(), currency: await ref.watch(currencyProvider.future));
});

/// Expense categories ranked by spending in the current week, month or year.
/// Invalidated like [incomeExpenseReportProvider].
final mostSpentCategoriesProvider = FutureProvider.autoDispose.family<MostSpentCategories, ReportPeriod>((
  ref,
  period,
) async {
  reloadOnChanges(ref, LocalTables.finance);
  final getRanking = GetMostSpentCategories(
    await ref.watch(accountRepositoryProvider.future),
    await ref.watch(transactionRepositoryProvider.future),
    ref.watch(categoryRepositoryProvider),
  );
  return getRanking(period, day: DateTime.now(), currency: await ref.watch(currencyProvider.future));
});
