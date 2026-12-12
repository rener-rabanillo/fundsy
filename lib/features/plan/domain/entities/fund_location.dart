import 'package:fundsy/core/domain/year_month.dart';

/// Where planned money sits: the money bag, a monthly budget or a goal.
sealed class FundLocation {
  const FundLocation();
}

/// Money from on-budget cash inflows that isn't assigned yet.
final class MoneyBagLocation extends FundLocation {
  const MoneyBagLocation();

  @override
  bool operator ==(Object other) => other is MoneyBagLocation;

  @override
  int get hashCode => (MoneyBagLocation).hashCode;
}

final class BudgetLocation extends FundLocation {
  const BudgetLocation({required this.categoryId, required this.month});

  final String categoryId;
  final YearMonth month;

  @override
  bool operator ==(Object other) => other is BudgetLocation && other.categoryId == categoryId && other.month == month;

  @override
  int get hashCode => Object.hash(categoryId, month);
}

final class GoalLocation extends FundLocation {
  const GoalLocation(this.goalId);

  final String goalId;

  @override
  bool operator ==(Object other) => other is GoalLocation && other.goalId == goalId;

  @override
  int get hashCode => goalId.hashCode;
}
