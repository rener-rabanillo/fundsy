import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/plan/domain/repositories/plan_repository.dart';

/// Removes a category's budget from a month on: only while it has no
/// transactions in that month. Its funding in that month and later ones, and
/// the unspent amount carried over into it, go back to the money bag, and it
/// leaves the Budgets list from that month; earlier months keep their
/// figures. The category and its transactions stay (it can get a budget again
/// later, with a fresh carry-over). Resolves to the amount returned to the
/// money bag.
class RemoveBudget {
  const RemoveBudget(this._repository);

  final PlanRepository _repository;

  Future<Money> call(String categoryId, YearMonth month) async {
    if (categoryId.trim().isEmpty) {
      throw ArgumentError('A budget is required.', 'categoryId');
    }
    return _repository.removeBudget(categoryId, month);
  }
}
