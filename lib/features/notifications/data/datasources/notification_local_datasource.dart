import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/features/notifications/data/models/notification_model.dart';

/// The device-local notification inbox (`notifications`). Not synced, so no
/// outbox rows. Rows are added by `ScheduledNotificationLocalDatasource`
/// when a reminder fires.
class NotificationLocalDatasource {
  NotificationLocalDatasource(this._appDatabase);

  final AppDatabase _appDatabase;

  static const String _notExpired = "expires_at > strftime('%Y-%m-%dT%H:%M:%fZ', 'now')";

  Future<Database> get _database => _appDatabase.database;

  /// Unexpired rows, newest first.
  Future<List<NotificationModel>> getAll() async {
    final database = await _database;
    final rows = await database.query('notifications', where: _notExpired, orderBy: 'created_at DESC, id DESC');
    return rows.map(NotificationModel.fromMap).toList();
  }

  /// The number of unexpired rows with an id above [id].
  Future<int> countAfter(int id) async {
    final database = await _database;
    return Sqflite.firstIntValue(
          await database.rawQuery('SELECT COUNT(*) FROM notifications WHERE id > ? AND $_notExpired;', [id]),
        ) ??
        0;
  }

  /// The highest id so far (ids only grow: AUTOINCREMENT), or 0.
  Future<int> latestId() async {
    final database = await _database;
    return Sqflite.firstIntValue(await database.rawQuery('SELECT MAX(id) FROM notifications;')) ?? 0;
  }

  /// Returns false when no row has [id].
  Future<bool> markRead(int id) async {
    final database = await _database;
    final changed = await database.update('notifications', {'status': 'read'}, where: 'id = ?', whereArgs: [id]);
    return changed > 0;
  }
}
