import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/sync/sync_outbox.dart';
import 'package:fundsy/features/goals/data/models/goal_model.dart';

class GoalLocalDatasource {
  GoalLocalDatasource(this._appDatabase, {SyncOutbox outbox = const SyncOutbox()})
    : _goals = SyncedTable('goals', SyncEntityType.goal, outbox: outbox),
      _reminders = SyncedTable('reminders', SyncEntityType.reminder, outbox: outbox);

  final AppDatabase _appDatabase;
  final SyncedTable _goals;
  final SyncedTable _reminders;

  Future<Database> get _database => _appDatabase.database;

  Future<List<GoalModel>> getAll() async {
    final database = await _database;
    final rows = await database.query('goals', orderBy: 'achieved_at IS NOT NULL, name COLLATE NOCASE ASC');
    return rows.map(GoalModel.fromMap).toList(growable: false);
  }

  Future<GoalModel?> getById(Uint8List id) async {
    final database = await _database;
    final rows = await database.query('goals', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : GoalModel.fromMap(rows.first);
  }

  /// New goals always start unfunded and not achieved.
  Future<void> insert(GoalModel model) async {
    final database = await _database;
    await database.transaction(
      (txn) => _goals.insert(txn, {...model.toMap(), 'amount_funded': 0, 'achieved_at': null}),
    );
  }

  /// Leaves `amount_funded` and `achieved_at` untouched.
  Future<bool> update(GoalModel model) async {
    final database = await _database;
    final values = model.toMap()
      ..remove('amount_funded')
      ..remove('achieved_at');
    return database.transaction((txn) => _goals.update(txn, model.id, values));
  }

  /// [achievedAt] is a local date (`YYYY-MM-DD`) or null.
  Future<bool> setAchievedAt(Uint8List id, String? achievedAt) async {
    final database = await _database;
    return database.transaction((txn) => _goals.update(txn, id, {'achieved_at': achievedAt}));
  }

  Future<bool> delete(Uint8List id) async {
    final database = await _database;
    return database.transaction((txn) async {
      if (await _goals.currentVersion(txn, id) == null) return false;
      // Its reminder goes too, through the outbox (the cleanup trigger alone
      // wouldn't be synced).
      final reminders = await txn.query('reminders', columns: ['id'], where: 'entity_id = ?', whereArgs: [id]);
      for (final row in reminders) {
        await _reminders.delete(txn, row['id'] as Uint8List);
      }
      return _goals.delete(txn, id);
    });
  }
}
