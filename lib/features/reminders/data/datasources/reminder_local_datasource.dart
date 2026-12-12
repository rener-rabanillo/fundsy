import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/sync/sync_outbox.dart';
import 'package:fundsy/features/reminders/data/models/reminder_model.dart';

/// Reminder preferences (synced through the outbox). The notifications they
/// produce are device-local (see `NotificationScheduler`).
class ReminderLocalDatasource {
  ReminderLocalDatasource(this._appDatabase, {SyncOutbox outbox = const SyncOutbox()})
    : _reminders = SyncedTable('reminders', SyncEntityType.reminder, outbox: outbox);

  final AppDatabase _appDatabase;
  final SyncedTable _reminders;

  Future<Database> get _database => _appDatabase.database;

  Future<List<ReminderModel>> getAll() async {
    final database = await _database;
    final rows = await database.query('reminders', orderBy: 'reminder_type, id');
    return rows.map(ReminderModel.fromMap).toList(growable: false);
  }

  Future<ReminderModel?> getFor(String type, Uint8List? entityId) async {
    final database = await _database;
    final rows = await _find(database, type, entityId);
    return rows.isEmpty ? null : ReminderModel.fromMap(rows.first);
  }

  /// Inserts the reminder, or updates the one with the same type and entity.
  Future<void> upsert(ReminderModel model) async {
    final database = await _database;
    await database.transaction((txn) async {
      final existing = await _find(txn, model.reminderType, model.entityId);
      if (existing.isEmpty) {
        await _reminders.insert(txn, model.toMap());
      } else {
        await _reminders.update(txn, existing.first['id'] as Uint8List, model.toMap()..remove('id'));
      }
    });
  }

  Future<void> deleteFor(String type, Uint8List? entityId) async {
    final database = await _database;
    await database.transaction((txn) async {
      for (final row in await _find(txn, type, entityId)) {
        await _reminders.delete(txn, row['id'] as Uint8List);
      }
    });
  }

  Future<List<Map<String, Object?>>> _find(DatabaseExecutor db, String type, Uint8List? entityId) => entityId == null
      ? db.query('reminders', where: 'reminder_type = ? AND entity_id IS NULL', whereArgs: [type])
      : db.query('reminders', where: 'reminder_type = ? AND entity_id = ?', whereArgs: [type, entityId]);
}
