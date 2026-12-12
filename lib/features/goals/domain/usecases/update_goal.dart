import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/goals/domain/repositories/goal_repository.dart';
import 'package:fundsy/features/goals/domain/validators/goal_validator.dart';

class UpdateGoal {
  const UpdateGoal(this._repository);

  final GoalRepository _repository;

  Future<void> call(Goal goal) async {
    GoalValidator.validate(goal);
    await _repository.update(goal);
  }
}
