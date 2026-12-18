import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';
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

  /// Starts a budget for the expense category [categoryId] in [month],
  /// funded with [amount] (zero or more) from the money bag. Throws
  /// `RuleViolationException` when the category already has a budget by
  /// [month] or isn't an expense category, `InsufficientFundsException` when
  /// the money bag holds less than [amount], and `StateError` when the
  /// category doesn't exist.
  Future<void> createBudget({required String categoryId, required YearMonth month, required Money amount});

  /// Removes the budget of [categoryId] from [month] on, keeping earlier
  /// months: its funding from [month] on and the unspent carry-over into
  /// [month] return to the money bag; resolves to the amount returned.
  /// The category and its transactions stay. Throws `RuleViolationException`
  /// while the category has on-budget transactions in [month], and
  /// `StateError` when it has no budget.
  Future<Money> removeBudget(String categoryId, YearMonth month);
}
