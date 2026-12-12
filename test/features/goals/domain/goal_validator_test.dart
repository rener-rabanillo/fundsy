import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/goals/domain/validators/goal_validator.dart';

import '../../../helpers/fixtures.dart';

Goal goal({Money? target, GoalSchedule? schedule}) => Goal(
  id: '01936f4e-0000-7000-8000-0000000000b1',
  name: 'Trip',
  icon: 'ic_savings',
  color: color,
  targetAmount: target ?? php(1000),
  amountFunded: php(0),
  schedule: schedule,
);

void main() {
  test('accepts variable and valid fixed goals', () {
    GoalValidator.validate(goal());
    GoalValidator.validate(
      goal(
        schedule: GoalSchedule(
          initialDate: DateTime(2026, 1, 1),
          contributionPeriod: Frequency.monthly,
          termInMonths: 6,
        ),
      ),
    );
  });

  test('rejects a non-positive target', () {
    expect(() => GoalValidator.validate(goal(target: php(0))), throwsArgumentError);
  });

  test('rejects an unsupported period or a zero term', () {
    expect(
      () => GoalValidator.validate(
        goal(
          schedule: GoalSchedule(
            initialDate: DateTime(2026, 1, 1),
            contributionPeriod: Frequency.annually,
            termInMonths: 6,
          ),
        ),
      ),
      throwsArgumentError,
    );
    expect(
      () => GoalValidator.validate(
        goal(
          schedule: GoalSchedule(
            initialDate: DateTime(2026, 1, 1),
            contributionPeriod: Frequency.monthly,
            termInMonths: 0,
          ),
        ),
      ),
      throwsArgumentError,
    );
  });
}
