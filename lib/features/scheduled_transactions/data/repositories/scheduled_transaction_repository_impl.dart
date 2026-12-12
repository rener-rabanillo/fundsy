import 'package:money2/money2.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/scheduled_transactions/data/datasources/scheduled_transaction_local_datasource.dart';
import 'package:fundsy/features/scheduled_transactions/data/models/scheduled_transaction_model.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/domain/repositories/scheduled_transaction_repository.dart';

class ScheduledTransactionRepositoryImpl implements ScheduledTransactionRepository {
  const ScheduledTransactionRepositoryImpl(this._localDataSource, this._currency);

  final ScheduledTransactionLocalDatasource _localDataSource;
  final Currency _currency;

  @override
  Future<List<ScheduledTransaction>> getAll() async =>
      (await _localDataSource.getAll()).map((model) => model.toEntity(_currency)).toList(growable: false);

  @override
  Future<ScheduledTransaction?> getById(String id) async =>
      (await _localDataSource.getById(DbCodecs.encodeId(id)))?.toEntity(_currency);

  @override
  Future<void> add(ScheduledTransaction schedule) =>
      _localDataSource.insert(ScheduledTransactionModel.fromEntity(schedule));

  @override
  Future<void> update(ScheduledTransaction schedule) async {
    final updated = await _localDataSource.update(ScheduledTransactionModel.fromEntity(schedule));
    if (!updated) throw StateError('Scheduled transaction not found: ${schedule.id}');
  }

  @override
  Future<void> delete(String id) async {
    final deleted = await _localDataSource.delete(DbCodecs.encodeId(id));
    if (!deleted) throw StateError('Scheduled transaction not found: $id');
  }

  @override
  Future<List<ScheduledTransaction>> getDue(DateTime moment) async =>
      (await _localDataSource.getDue(DbCodecs.encodeLocalDateTime(moment)))
          .map((model) => model.toEntity(_currency))
          .toList(growable: false);

  @override
  Future<bool> postOccurrence(ScheduledTransaction schedule, DateTime occurrence, {DateTime? next, bool post = true}) =>
      _localDataSource.postOccurrence(
        DbCodecs.encodeId(schedule.id),
        occurrence,
        nextOccurrenceAt: next == null ? null : DbCodecs.encodeLocalDateTime(next),
        post: post,
      );
}
