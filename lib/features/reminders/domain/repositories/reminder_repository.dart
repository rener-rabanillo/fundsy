import 'package:fundsy/features/reminders/domain/entities/reminder.dart';

abstract interface class ReminderRepository {
  Future<List<Reminder>> getAll();

  /// The reminder of [type] for [entityId] (null for the daily reminder).
  Future<Reminder?> getFor(ReminderType type, String? entityId);

  /// Inserts, or updates the existing reminder of the same type and entity
  /// (keeping its ID).
  Future<void> save(Reminder reminder);

  /// Deletes the reminder of [type] for [entityId], if any.
  Future<void> deleteFor(ReminderType type, String? entityId);
}
