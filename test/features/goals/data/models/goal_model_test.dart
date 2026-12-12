import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/goals/data/models/goal_model.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';

import '../../../../helpers/fixtures.dart';

const goalId = '01936f4e-0000-7000-8000-0000000000b1';

void main() {
  test('variable goal round-trips with no schedule columns', () {
    final goal = Goal(
      id: goalId,
      name: 'Laptop',
      icon: 'ic_savings',
      color: color,
      targetAmount: php(6000000),
      amountFunded: php(0),
    );
    final row = GoalModel.fromEntity(goal).toMap();

    expect(row['type'], 'variable');
    expect(row['target_amount'], 6000000);
    expect(row['initial_date'], isNull);
    expect(GoalModel.fromEntity(GoalModel.fromMap(row).toEntity(currency)).toMap(), equals(row));
  });

  test('fixed goal round-trips its schedule and money', () {
    final goal = Goal(
      id: goalId,
      name: 'Emergency fund',
      icon: 'ic_savings',
      color: color,
      targetAmount: php(10000000),
      amountFunded: php(2500000),
      achievedAt: DateTime(2026, 11, 30),
      schedule: GoalSchedule(
        initialDate: DateTime(2026, 1, 1),
        contributionPeriod: Frequency.semiMonthly,
        termInMonths: 12,
        semiMonthlyDays: const SemiMonthlyDays(15, 30),
      ),
    );
    final row = GoalModel.fromEntity(goal).toMap();
    final restored = GoalModel.fromMap(row).toEntity(currency);

    expect(row['type'], 'fixed');
    expect(restored.type, GoalType.fixed);
    expect(restored.schedule!.semiMonthlyDays, const SemiMonthlyDays(15, 30));
    expect(restored.amountFunded, php(2500000));
    expect(restored.amountRemaining, php(7500000));
    expect(GoalModel.fromEntity(restored).toMap(), equals(row));
  });

  test('a fully funded goal has nothing remaining', () {
    final goal = Goal(id: goalId, name: 'X', icon: 'i', color: color, targetAmount: php(100), amountFunded: php(150));
    expect(goal.isFullyFunded, isTrue);
    expect(goal.amountRemaining, php(0));
  });
}
