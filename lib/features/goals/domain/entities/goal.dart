import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/frequency.dart';

enum GoalType {
  variable('Variable'),
  fixed('Fixed');

  const GoalType(this.label);

  final String label;
}

/// Contribution plan of a fixed goal.
final class GoalSchedule {
  const GoalSchedule({
    required this.initialDate,
    required this.contributionPeriod,
    required this.termInMonths,
    this.semiMonthlyDays,
  });

  final DateTime initialDate;

  /// One of [Frequency.paymentCycles].
  final Frequency contributionPeriod;
  final int termInMonths;

  /// Required only when [contributionPeriod] is [Frequency.semiMonthly].
  final SemiMonthlyDays? semiMonthlyDays;
}

/// A savings target in the Plan. [amountFunded] is assigned from the money
/// bag (or moved from budgets and goals) through the plan feature. It is
/// read-only here and ignored by add and update.
final class Goal {
  const Goal({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.targetAmount,
    required this.amountFunded,
    this.schedule,
    this.achievedAt,
  });

  final String id;
  final String name;
  final String icon;
  final Color color;
  final Money targetAmount;
  final Money amountFunded;

  /// Present for fixed goals, null for variable goals.
  final GoalSchedule? schedule;
  final DateTime? achievedAt;

  GoalType get type => schedule == null ? GoalType.variable : GoalType.fixed;
  bool get isAchieved => achievedAt != null;
  bool get isFullyFunded => amountFunded >= targetAmount;

  Money get amountRemaining =>
      isFullyFunded ? Money.fromIntWithCurrency(0, targetAmount.currency) : targetAmount - amountFunded;
}
