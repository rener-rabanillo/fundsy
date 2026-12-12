import 'package:money2/money2.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';

abstract interface class PlanRepository {
  /// Income and opening balances in on-budget cash accounts, minus all budget
  /// and goal funding. It can be negative if inflows were removed after
  /// funding.
  Future<Money> getMoneyBag();

  /// Moves [amount] atomically. Throws `InsufficientFundsException` when
  /// [from] holds less than [amount], `RuleViolationException` when a budget
  /// target isn't an expense category, and `StateError` when a goal or
  /// category doesn't exist.
  Future<void> moveFunds({required FundLocation from, required FundLocation to, required Money amount});
}
