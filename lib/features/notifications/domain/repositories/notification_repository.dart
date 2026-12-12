import 'package:fundsy/features/notifications/domain/entities/app_notification.dart';

abstract interface class NotificationRepository {
  /// Notifications that haven't expired, newest first.
  Future<List<AppNotification>> getAll();

  /// Notifications delivered since the user last opened the notifications
  /// screen (read or not).
  Future<int> countUnseen();

  /// Marks every notification delivered so far as seen, which clears the
  /// count. It doesn't mark them read.
  Future<void> markAllSeen();

  /// Marks one notification read. Throws [StateError] when it doesn't exist.
  Future<void> markRead(int id);
}
