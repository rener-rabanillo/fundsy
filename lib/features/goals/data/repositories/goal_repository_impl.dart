import 'package:money2/money2.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/goals/data/datasources/goal_local_datasource.dart';
import 'package:fundsy/features/goals/data/models/goal_model.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/goals/domain/repositories/goal_repository.dart';

class GoalRepositoryImpl implements GoalRepository {
  /// [_currency] is the app-wide currency setting; stored minor units are
  /// read as Money in this currency.
  const GoalRepositoryImpl(this._localDataSource, this._currency);

  final GoalLocalDatasource _localDataSource;
  final Currency _currency;

  @override
  Future<List<Goal>> getAll() async {
    final models = await _localDataSource.getAll();
    return models.map((model) => model.toEntity(_currency)).toList(growable: false);
  }

  @override
  Future<Goal?> getById(String id) async {
    final model = await _localDataSource.getById(DbCodecs.encodeId(id));
    return model?.toEntity(_currency);
  }

  @override
  Future<void> add(Goal goal) => _localDataSource.insert(GoalModel.fromEntity(goal));

  @override
  Future<void> update(Goal goal) async {
    final updated = await _localDataSource.update(GoalModel.fromEntity(goal));
    if (!updated) throw StateError('Goal not found: ${goal.id}');
  }

  @override
  Future<void> setAchievedAt(String id, DateTime? achievedAt) async {
    final updated = await _localDataSource.setAchievedAt(DbCodecs.encodeId(id), DbCodecs.encodeDateOrNull(achievedAt));
    if (!updated) throw StateError('Goal not found: $id');
  }

  @override
  Future<void> delete(String id) async {
    final deleted = await _localDataSource.delete(DbCodecs.encodeId(id));
    if (!deleted) throw StateError('Goal not found: $id');
  }
}
