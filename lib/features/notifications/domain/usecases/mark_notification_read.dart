import 'package:fundsy/features/notifications/domain/repositories/notification_repository.dart';

class MarkNotificationRead {
  const MarkNotificationRead(this._repository);

  final NotificationRepository _repository;

  Future<void> call(int id) => _repository.markRead(id);
}
