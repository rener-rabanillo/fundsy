import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/budgets/domain/entities/budget.dart';

abstract interface class BudgetRepository {
  /// One budget per visible expense category for [month], sorted by name.
  /// Hidden categories are left out; their transactions and funding are kept.
  Future<List<Budget>> getForMonth(YearMonth month);

  /// The budget of one expense category for [month], hidden or not. Returns
  /// null when no expense category has [categoryId].
  Future<Budget?> getOne(String categoryId, YearMonth month);
}
