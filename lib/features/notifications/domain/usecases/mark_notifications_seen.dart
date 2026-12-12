import 'package:fundsy/features/notifications/domain/repositories/notification_repository.dart';

/// Clears the number on the notifications button (when it is tapped),
/// whether or not the notifications get read.
class MarkNotificationsSeen {
  const MarkNotificationsSeen(this._repository);

  final NotificationRepository _repository;

  Future<void> call() => _repository.markAllSeen();
}
