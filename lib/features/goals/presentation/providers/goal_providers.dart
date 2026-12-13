import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/goals/data/datasources/goal_local_datasource.dart';
import 'package:fundsy/features/goals/data/repositories/goal_repository_impl.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/goals/domain/repositories/goal_repository.dart';
import 'package:fundsy/features/goals/domain/usecases/add_goal.dart';
import 'package:fundsy/features/goals/domain/usecases/delete_goal.dart';
import 'package:fundsy/features/goals/domain/usecases/get_goal.dart';
import 'package:fundsy/features/goals/domain/usecases/get_goals.dart';
import 'package:fundsy/features/goals/domain/usecases/mark_goal_achieved.dart';
import 'package:fundsy/features/goals/domain/usecases/update_goal.dart';
import 'package:fundsy/core/providers/local_data.dart';

final goalRepositoryProvider = FutureProvider<GoalRepository>((ref) async {
  final currency = await ref.watch(currencyProvider.future);
  return GoalRepositoryImpl(GoalLocalDatasource(ref.watch(appDatabaseProvider)), currency);
});

/// Every goal, unachieved first, then by name. Reloads by itself after local
/// writes (`reloadOnChanges`).
final goalsProvider = FutureProvider<List<Goal>>((ref) async {
  reloadOnChanges(ref, LocalTables.finance);
  return GetGoals(await ref.watch(goalRepositoryProvider.future))();
});

/// One goal by id, or null when it doesn't exist.
final goalProvider = FutureProvider.autoDispose.family<Goal?, String>((ref, id) async {
  reloadOnChanges(ref, LocalTables.finance);
  return GetGoal(await ref.watch(goalRepositoryProvider.future))(id);
});

final addGoalProvider = FutureProvider<AddGoal>((ref) async => AddGoal(await ref.watch(goalRepositoryProvider.future)));

final updateGoalProvider = FutureProvider<UpdateGoal>(
  (ref) async => UpdateGoal(await ref.watch(goalRepositoryProvider.future)),
);

final deleteGoalProvider = FutureProvider<DeleteGoal>(
  (ref) async => DeleteGoal(await ref.watch(goalRepositoryProvider.future)),
);

final markGoalAchievedProvider = FutureProvider<MarkGoalAchieved>(
  (ref) async => MarkGoalAchieved(await ref.watch(goalRepositoryProvider.future)),
);
