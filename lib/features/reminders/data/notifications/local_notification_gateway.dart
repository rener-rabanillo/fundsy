import 'package:fundsy/features/reminders/domain/services/reminder_planner.dart';

/// The OS notification scheduler, behind an interface so the reconciliation
/// logic can be tested without a device.
abstract interface class LocalNotificationGateway {
  /// IDs of notifications scheduled with the OS that haven't fired yet.
  Future<Set<int>> pendingIds();

  /// Schedules (or replaces) notification [id] at the local time [fireAt].
  /// Timing may be inexact.
  Future<void> schedule(
    int id, {
    required DateTime fireAt,
    required String title,
    required String body,
    String? payload,
    NotificationArt? art,
  });

  Future<void> cancel(int id);
}
