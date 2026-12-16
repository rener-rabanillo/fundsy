import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/budgets/data/datasources/budget_local_datasource.dart';
import 'package:fundsy/features/budgets/data/repositories/budget_repository_impl.dart';
import 'package:fundsy/features/budgets/domain/entities/budget.dart';
import 'package:fundsy/features/budgets/domain/repositories/budget_repository.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/budgets/domain/usecases/get_budget.dart';
import 'package:fundsy/features/budgets/domain/usecases/get_budget_transactions.dart';
import 'package:fundsy/features/budgets/domain/usecases/get_budgets.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:fundsy/core/providers/local_data.dart';

final budgetRepositoryProvider = FutureProvider<BudgetRepository>((ref) async {
  final currency = await ref.watch(currencyProvider.future);
  return BudgetRepositoryImpl(BudgetLocalDatasource(ref.watch(appDatabaseProvider)), currency);
});

/// The budgets of visible expense categories for a month. Reloads by itself
/// after local writes (`reloadOnChanges`).
final budgetsProvider = FutureProvider.family<List<Budget>, YearMonth>((ref, month) async {
  reloadOnChanges(ref, LocalTables.finance);
  return GetBudgets(await ref.watch(budgetRepositoryProvider.future))(month);
});

typedef BudgetKey = ({String categoryId, YearMonth month});

/// One category's budget for a month, or null when it isn't an expense
/// category (anymore).
final budgetProvider = FutureProvider.autoDispose.family<Budget?, BudgetKey>((ref, key) async {
  reloadOnChanges(ref, LocalTables.finance);
  return GetBudget(await ref.watch(budgetRepositoryProvider.future))(key.categoryId, key.month);
});

/// The category's transactions within one month on on-budget accounts (the
/// ones its budget counts), newest first.
final categoryMonthTransactionsProvider = FutureProvider.autoDispose.family<List<Transaction>, BudgetKey>((
  ref,
  key,
) async {
  reloadOnChanges(ref, LocalTables.finance);
  final (transactions, accounts) = await (
    ref.watch(transactionRepositoryProvider.future),
    ref.watch(accountRepositoryProvider.future),
  ).wait;
  return GetBudgetTransactions(transactions, accounts)(key.categoryId, key.month);
});
