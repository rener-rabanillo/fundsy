import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/payment_schedule.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';

/// One scheduled contribution of a fixed goal.
final class GoalContribution {
  const GoalContribution({
    required this.number,
    required this.dueDate,
    required this.amount,
    required this.amountFunded,
  });

  /// 1-based position in the schedule.
  final int number;
  final DateTime dueDate;

  /// The contribution due for this period.
  final Money amount;

  /// How much of [amount] the goal's funding covers. Funding fills the
  /// schedule in order: a period is only credited once every earlier period
  /// is fully funded.
  final Money amountFunded;

  bool get isFunded => amountFunded >= amount;

  /// 0–1, for progress bars.
  double get progress => amount.isZero ? 1.0 : amountFunded.dividedBy(amount).clamp(0.0, 1.0);
}

/// The contribution plan of a fixed goal. Nothing here is stored: the
/// target is split evenly over the periods of the goal's term (any rounding
/// remainder goes to the earliest periods), and the goal's funded amount is
/// marked against the periods in order, like payments on a loan schedule.
final class GoalContributionSchedule {
  const GoalContributionSchedule({required this.contributions, required this.amountFunded});

  final List<GoalContribution> contributions;
  final Money amountFunded;

  /// The amount due per period (the largest one when the target doesn't split
  /// evenly), or null when the schedule is empty.
  Money? get contributionPerPeriod => contributions.isEmpty ? null : contributions.first.amount;

  int get fundedCount => contributions.where((contribution) => contribution.isFunded).length;

  /// Returns null for a variable goal, which has no schedule.
  static GoalContributionSchedule? forGoal(Goal goal) {
    final schedule = goal.schedule;
    if (schedule == null) return null;

    final count = PaymentSchedule.periodCount(schedule.contributionPeriod, schedule.termInMonths);
    if (count <= 0) return GoalContributionSchedule(contributions: const [], amountFunded: goal.amountFunded);

    final dates = PaymentSchedule.dueDates(
      initialDate: schedule.initialDate,
      cycle: schedule.contributionPeriod,
      count: count,
      semiMonthlyDays: schedule.semiMonthlyDays,
    );
    final amounts = goal.targetAmount.allocationTo(count);
    final zero = Money.fromIntWithCurrency(0, goal.targetAmount.currency);

    final contributions = <GoalContribution>[];
    var unallocated = goal.amountFunded;
    for (var index = 0; index < count; index++) {
      final amount = amounts[index];
      final covered = unallocated.isNegative || unallocated.isZero
          ? zero
          : (unallocated > amount ? amount : unallocated);
      unallocated -= covered;
      contributions.add(
        GoalContribution(number: index + 1, dueDate: dates[index], amount: amount, amountFunded: covered),
      );
    }
    return GoalContributionSchedule(contributions: List.unmodifiable(contributions), amountFunded: goal.amountFunded);
  }
}
