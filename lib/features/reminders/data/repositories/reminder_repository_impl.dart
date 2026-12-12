import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/reminders/data/datasources/reminder_local_datasource.dart';
import 'package:fundsy/features/reminders/data/models/reminder_model.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/features/reminders/domain/repositories/reminder_repository.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  const ReminderRepositoryImpl(this._localDataSource);

  final ReminderLocalDatasource _localDataSource;

  @override
  Future<List<Reminder>> getAll() async =>
      (await _localDataSource.getAll()).map((model) => model.toEntity()).toList(growable: false);

  @override
  Future<Reminder?> getFor(ReminderType type, String? entityId) async =>
      (await _localDataSource.getFor(type.dbValue, DbCodecs.encodeIdOrNull(entityId)))?.toEntity();

  @override
  Future<void> save(Reminder reminder) => _localDataSource.upsert(ReminderModel.fromEntity(reminder));

  @override
  Future<void> deleteFor(ReminderType type, String? entityId) =>
      _localDataSource.deleteFor(type.dbValue, DbCodecs.encodeIdOrNull(entityId));
}
