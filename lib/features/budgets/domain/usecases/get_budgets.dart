import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/budgets/domain/entities/budget.dart';
import 'package:fundsy/features/budgets/domain/repositories/budget_repository.dart';

class GetBudgets {
  const GetBudgets(this._repository);

  final BudgetRepository _repository;

  Future<List<Budget>> call(YearMonth month) => _repository.getForMonth(month);
}
