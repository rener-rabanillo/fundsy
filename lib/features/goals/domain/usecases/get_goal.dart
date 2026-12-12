import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/goals/domain/repositories/goal_repository.dart';

class GetGoal {
  const GetGoal(this._repository);

  final GoalRepository _repository;

  Future<Goal?> call(String id) {
    if (id.trim().isEmpty) throw ArgumentError('Goal ID is required.', 'id');
    return _repository.getById(id);
  }
}
