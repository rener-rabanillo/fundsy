import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/plan/domain/repositories/plan_repository.dart';

/// Starts a budget for an expense category in a month, funded from the money
/// bag ([amount] may be zero). Budgets aren't made from categories by
/// themselves: only categories the user added a budget for are listed. The
/// budget then carries over to later months.
class AddBudget {
  const AddBudget(this._repository);

  final PlanRepository _repository;

  Future<void> call({required String categoryId, required YearMonth month, required Money amount}) async {
    if (categoryId.trim().isEmpty) {
      throw ArgumentError('Choose a category.', 'categoryId');
    }
    if (amount.isNegative) {
      throw ArgumentError.value(amount.toString(), 'amount', "The amount can't be negative.");
    }
    await _repository.createBudget(categoryId: categoryId, month: month, amount: amount);
  }
}
