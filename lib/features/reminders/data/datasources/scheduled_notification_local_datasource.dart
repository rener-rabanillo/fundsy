import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/database/db_codecs.dart';

/// A row of the device-local `scheduled_notifications` table.
class ScheduledNotificationRow {
  const ScheduledNotificationRow({
    required this.notificationId,
    required this.reminderId,
    required this.fireAt,
    required this.title,
    required this.body,
    this.payload,
    this.icon,
    this.color,
  });

  factory ScheduledNotificationRow.fromMap(Map<String, Object?> map) => ScheduledNotificationRow(
    notificationId: map['notification_id'] as int,
    reminderId: map['reminder_id'] as Uint8List,
    fireAt: map['fire_at'] as String,
    title: map['title'] as String,
    body: map['body'] as String,
    payload: map['payload'] as String?,
    icon: map['icon'] as String?,
    color: map['color'] as int?,
  );

  /// The integer ID flutter_local_notifications uses.
  final int notificationId;
  final Uint8List reminderId;

  /// Local `YYYY-MM-DDTHH:MM:SS`.
  final String fireAt;
  final String title;
  final String body;
  final String? payload;

  /// The large icon's `assets/icons` key, or null (see [color]).
  final String? icon;

  /// The large icon's color as ARGB; with a null [icon], the transfer glyph.
  /// Both null: no icon.
  final int? color;
}

/// Device-local notification bookkeeping (never synced): what is scheduled
/// with the OS, and the inbox of notifications already delivered.
class ScheduledNotificationLocalDatasource {
  const ScheduledNotificationLocalDatasource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<Database> get _database => _appDatabase.database;

  Future<List<ScheduledNotificationRow>> getAll() async {
    final database = await _database;
    final rows = await database.query('scheduled_notifications', orderBy: 'fire_at, notification_id');
    return rows.map(ScheduledNotificationRow.fromMap).toList(growable: false);
  }

  /// Returns the new notification ID.
  Future<int> insert({
    required Uint8List reminderId,
    required String fireAt,
    required String title,
    required String body,
    String? payload,
    String? icon,
    int? color,
  }) async {
    final database = await _database;
    return database.insert('scheduled_notifications', {
      'reminder_id': reminderId,
      'fire_at': fireAt,
      'title': title,
      'body': body,
      'payload': payload,
      'icon': icon,
      'color': color,
    });
  }

  Future<void> updateContent(
    int notificationId, {
    required String title,
    required String body,
    String? payload,
    String? icon,
    int? color,
  }) async {
    final database = await _database;
    await database.update(
      'scheduled_notifications',
      {'title': title, 'body': body, 'payload': payload, 'icon': icon, 'color': color},
      where: 'notification_id = ?',
      whereArgs: [notificationId],
    );
  }

  Future<void> delete(int notificationId) async {
    final database = await _database;
    await database.delete('scheduled_notifications', where: 'notification_id = ?', whereArgs: [notificationId]);
  }

  /// Moves every notification whose fire time is at or before [now] (local
  /// `YYYY-MM-DDTHH:MM:SS`) into the `notifications` inbox. Returns how many.
  Future<int> moveDeliveredToInbox(String now) async {
    final database = await _database;
    return database.transaction((txn) async {
      final due = await txn.query('scheduled_notifications', where: 'fire_at <= ?', whereArgs: [now]);
      for (final row in due) {
        await txn.insert('notifications', {
          'title': row['title'],
          'body': row['body'],
          'payload': row['payload'],
          'icon': row['icon'],
          'color': row['color'],
          // Delivered when it fired, not when this run noticed.
          'created_at': DbCodecs.encodeUtc(DbCodecs.decodeLocalDateTime(row['fire_at'])),
        });
        await txn.delete('scheduled_notifications', where: 'notification_id = ?', whereArgs: [row['notification_id']]);
      }
      // Inbox entries expire after a year.
      await txn.delete('notifications', where: "expires_at < strftime('%Y-%m-%dT%H:%M:%fZ', 'now')");
      return due.length;
    });
  }
}
