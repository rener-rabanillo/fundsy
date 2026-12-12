import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/budgets/presentation/providers/budget_providers.dart';
import 'package:fundsy/features/goals/presentation/providers/goal_providers.dart';
import 'package:fundsy/features/plan/data/datasources/plan_local_datasource.dart';
import 'package:fundsy/features/plan/data/repositories/plan_repository_impl.dart';
import 'package:fundsy/features/plan/domain/repositories/plan_repository.dart';
import 'package:fundsy/features/plan/domain/usecases/get_money_bag.dart';
import 'package:fundsy/features/plan/domain/usecases/move_funds.dart';
import 'package:fundsy/features/reports/presentation/providers/report_providers.dart';

final planRepositoryProvider = FutureProvider<PlanRepository>((ref) async {
  final currency = await ref.watch(currencyProvider.future);
  return PlanRepositoryImpl(PlanLocalDatasource(ref.watch(appDatabaseProvider)), currency);
});

/// The month shown on the Plan tab (the date stepper). Starts at the current
/// month and is kept while the app runs.
class PlanMonthController extends Notifier<YearMonth> {
  @override
  YearMonth build() => YearMonth.fromDateTime(DateTime.now());

  void previous() => state = state.previous;

  void next() => state = state.next;
}

final planMonthProvider = NotifierProvider<PlanMonthController, YearMonth>(PlanMonthController.new);

/// Money not yet assigned to a budget or goal.
final moneyBagProvider = FutureProvider<Money>((ref) async {
  return GetMoneyBag(await ref.watch(planRepositoryProvider.future))();
});

final moveFundsProvider = FutureProvider<MoveFunds>(
  (ref) async => MoveFunds(await ref.watch(planRepositoryProvider.future)),
);

/// Refreshes everything funding, transaction or category writes can change
/// on the Plan tab: the money bag, every month's budgets and the goals, plus
/// the Home reports built from the same data.
void invalidatePlanData(WidgetRef ref) {
  ref
    ..invalidate(moneyBagProvider)
    ..invalidate(budgetsProvider)
    ..invalidate(budgetProvider)
    ..invalidate(categoryMonthTransactionsProvider)
    ..invalidate(goalsProvider)
    ..invalidate(goalProvider)
    ..invalidate(incomeExpenseReportProvider)
    ..invalidate(mostSpentCategoriesProvider);
  // Every Plan write (funding, goals, categories, accounts, transactions)
  // comes through here: let the automations catch up (reminders, sync).
  requestAutomationRun(ref);
}
