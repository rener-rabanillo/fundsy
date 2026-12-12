import 'package:fundsy/features/goals/domain/repositories/goal_repository.dart';

class DeleteGoal {
  const DeleteGoal(this._repository);

  final GoalRepository _repository;

  Future<void> call(String id) async {
    if (id.trim().isEmpty) throw ArgumentError('Goal ID is required.', 'id');
    await _repository.delete(id);
  }
}
