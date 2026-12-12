import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/goals/domain/entities/goal_contribution_schedule.dart';

import '../../../../helpers/fixtures.dart';

Goal _goal({required int target, required int funded, GoalSchedule? schedule}) => Goal(
  id: '01936f4e-0000-7000-8000-0000000000d1',
  name: 'Trip',
  icon: 'ic_travel',
  color: color,
  targetAmount: php(target),
  amountFunded: php(funded),
  schedule: schedule,
);

void main() {
  test('variable goals have no schedule', () {
    expect(GoalContributionSchedule.forGoal(_goal(target: 100000, funded: 0)), isNull);
  });

  test('splits the target evenly; the remainder goes to the earliest periods', () {
    final schedule = GoalContributionSchedule.forGoal(
      _goal(
        target: 100000, // ₱1,000.00 over 3 months
        funded: 0,
        schedule: GoalSchedule(
          initialDate: DateTime(2026, 1, 31),
          contributionPeriod: Frequency.monthly,
          termInMonths: 3,
        ),
      ),
    )!;
    expect(schedule.contributions.map((c) => c.amount), [php(33334), php(33333), php(33333)]);
    expect(schedule.contributions.map((c) => c.dueDate), [
      DateTime(2026, 2, 28),
      DateTime(2026, 3, 31),
      DateTime(2026, 4, 30),
    ]);
    expect(schedule.contributionPerPeriod, php(33334));
  });

  test('funding fills the periods in order', () {
    final schedule = GoalContributionSchedule.forGoal(
      _goal(
        target: 120000,
        funded: 50000,
        schedule: GoalSchedule(
          initialDate: DateTime(2026, 1, 1),
          contributionPeriod: Frequency.monthly,
          termInMonths: 3,
        ),
      ),
    )!;
    expect(schedule.contributions.map((c) => c.amountFunded), [php(40000), php(10000), php(0)]);
    expect(schedule.contributions.map((c) => c.isFunded), [true, false, false]);
    expect(schedule.contributions[1].progress, 0.25);
    expect(schedule.fundedCount, 1);
  });

  test('semi-monthly periods use the chosen days, starting after the initial date', () {
    final schedule = GoalContributionSchedule.forGoal(
      _goal(
        target: 40000,
        funded: 999999, // more than the target: every period is funded
        schedule: GoalSchedule(
          initialDate: DateTime(2026, 2, 10),
          contributionPeriod: Frequency.semiMonthly,
          termInMonths: 2,
          semiMonthlyDays: const SemiMonthlyDays(15, 31),
        ),
      ),
    )!;
    expect(schedule.contributions.map((c) => c.dueDate), [
      DateTime(2026, 2, 15),
      DateTime(2026, 2, 28),
      DateTime(2026, 3, 15),
      DateTime(2026, 3, 31),
    ]);
    expect(schedule.contributions.map((c) => c.amountFunded), everyElement(php(10000)));
  });

  test('weekly and bi-weekly counts round to the nearest whole period', () {
    GoalContributionSchedule build(Frequency cycle) => GoalContributionSchedule.forGoal(
      _goal(
        target: 100000,
        funded: 0,
        schedule: GoalSchedule(initialDate: DateTime(2026, 1, 1), contributionPeriod: cycle, termInMonths: 6),
      ),
    )!;
    expect(build(Frequency.weekly).contributions, hasLength(26));
    expect(build(Frequency.biWeekly).contributions, hasLength(13));
    expect(build(Frequency.weekly).contributions.first.dueDate, DateTime(2026, 1, 8));
  });
}
