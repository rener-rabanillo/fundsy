import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/budgets/domain/entities/budget.dart';
import 'package:fundsy/features/budgets/domain/repositories/budget_repository.dart';

class GetBudget {
  const GetBudget(this._repository);

  final BudgetRepository _repository;

  /// Returns null when no expense category has [categoryId].
  Future<Budget?> call(String categoryId, YearMonth month) {
    if (categoryId.trim().isEmpty) throw ArgumentError('Category ID is required.', 'categoryId');
    return _repository.getOne(categoryId, month);
  }
}
