import 'package:fundsy/features/goals/domain/repositories/goal_repository.dart';

class MarkGoalAchieved {
  const MarkGoalAchieved(this._repository);

  final GoalRepository _repository;

  /// [achieved] false clears the achieved state.
  Future<void> call(String id, {bool achieved = true, DateTime? at}) async {
    if (id.trim().isEmpty) throw ArgumentError('Goal ID is required.', 'id');
    await _repository.setAchievedAt(id, achieved ? (at ?? DateTime.now()) : null);
  }
}
