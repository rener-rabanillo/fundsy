import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/core/domain/schedule_validator.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';

abstract final class GoalValidator {
  /// Throws [ArgumentError].
  static void validate(Goal goal) {
    if (goal.id.trim().isEmpty) throw ArgumentError('Goal ID is required.', 'id');
    if (goal.name.trim().isEmpty) throw ArgumentError('Goal name is required.', 'name');
    if (goal.icon.trim().isEmpty) throw ArgumentError('Goal icon is required.', 'icon');
    if (!goal.targetAmount.isPositive) {
      throw ArgumentError.value(
        goal.targetAmount.toString(),
        'targetAmount',
        'Target amount must be greater than zero.',
      );
    }

    final schedule = goal.schedule;
    if (schedule != null) {
      if (schedule.termInMonths <= 0) {
        throw ArgumentError.value(schedule.termInMonths, 'termInMonths', 'Goal term must be at least one month.');
      }
      ScheduleValidator.validate(
        schedule.contributionPeriod,
        schedule.semiMonthlyDays,
        allowed: Frequency.paymentCycles,
        name: 'contributionPeriod',
      );
    }
  }
}
