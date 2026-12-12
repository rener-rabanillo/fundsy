import 'package:money2/money2.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/plan/domain/repositories/plan_repository.dart';

/// Funds a budget or goal from the money bag, returns funds to it, or moves
/// funds between budgets and goals.
class MoveFunds {
  const MoveFunds(this._repository);

  final PlanRepository _repository;

  Future<void> call({required FundLocation from, required FundLocation to, required Money amount}) async {
    if (!amount.isPositive) {
      throw ArgumentError.value(amount.toString(), 'amount', 'Amount must be greater than zero.');
    }
    if (from == to) {
      throw ArgumentError('Pick a different destination.', 'to');
    }
    _requireIds(from, 'from');
    _requireIds(to, 'to');

    await _repository.moveFunds(from: from, to: to, amount: amount);
  }

  void _requireIds(FundLocation location, String name) {
    final id = switch (location) {
      MoneyBagLocation() => null,
      BudgetLocation(:final categoryId) => categoryId,
      GoalLocation(:final goalId) => goalId,
    };
    if (id != null && id.trim().isEmpty) {
      throw ArgumentError('A budget or goal is required.', name);
    }
  }
}
