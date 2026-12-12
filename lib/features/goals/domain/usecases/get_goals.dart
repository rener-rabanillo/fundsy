import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/goals/domain/repositories/goal_repository.dart';

class GetGoals {
  const GetGoals(this._repository);

  final GoalRepository _repository;

  Future<List<Goal>> call() => _repository.getAll();
}
