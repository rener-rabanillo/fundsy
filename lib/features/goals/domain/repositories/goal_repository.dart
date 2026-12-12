import 'package:fundsy/features/goals/domain/entities/goal.dart';

abstract interface class GoalRepository {
  Future<List<Goal>> getAll();

  /// Returns null when no goal has [id].
  Future<Goal?> getById(String id);

  /// The goal starts unfunded.
  Future<void> add(Goal goal);

  /// [Goal.amountFunded] and [Goal.achievedAt] are not changed.
  Future<void> update(Goal goal);

  /// Pass null to clear the achieved state.
  Future<void> setAchievedAt(String id, DateTime? achievedAt);

  /// Hard delete. Its funding returns to the money bag.
  Future<void> delete(String id);
}
