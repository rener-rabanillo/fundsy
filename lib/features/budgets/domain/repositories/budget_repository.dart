import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/budgets/domain/entities/budget.dart';

abstract interface class BudgetRepository {
  /// The budgets the user has added by [month] (a budget carries over to
  /// later months), sorted by name. Categories without one aren't budgets.
  /// Hidden categories are left out; their transactions and funding are kept.
  Future<List<Budget>> getForMonth(YearMonth month);

  /// The budget of one expense category for [month], hidden or not. Returns
  /// null when no expense category has [categoryId].
  Future<Budget?> getOne(String categoryId, YearMonth month);
}
