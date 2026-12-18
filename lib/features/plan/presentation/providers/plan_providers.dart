import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/plan/data/datasources/plan_local_datasource.dart';
import 'package:fundsy/features/plan/data/repositories/plan_repository_impl.dart';
import 'package:fundsy/features/plan/domain/repositories/plan_repository.dart';
import 'package:fundsy/features/plan/domain/usecases/add_budget.dart';
import 'package:fundsy/features/plan/domain/usecases/get_money_bag.dart';
import 'package:fundsy/features/plan/domain/usecases/move_funds.dart';
import 'package:fundsy/features/plan/domain/usecases/remove_budget.dart';
import 'package:fundsy/core/providers/local_data.dart';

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
  reloadOnChanges(ref, LocalTables.finance);
  return GetMoneyBag(await ref.watch(planRepositoryProvider.future))();
});

final moveFundsProvider = FutureProvider<MoveFunds>(
  (ref) async => MoveFunds(await ref.watch(planRepositoryProvider.future)),
);

final addBudgetProvider = FutureProvider<AddBudget>(
  (ref) async => AddBudget(await ref.watch(planRepositoryProvider.future)),
);

final removeBudgetProvider = FutureProvider<RemoveBudget>(
  (ref) async => RemoveBudget(await ref.watch(planRepositoryProvider.future)),
);
