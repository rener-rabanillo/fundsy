import 'package:fundsy/features/notifications/domain/entities/app_notification.dart';
import 'package:fundsy/features/notifications/domain/repositories/notification_repository.dart';

class GetNotifications {
  const GetNotifications(this._repository);

  final NotificationRepository _repository;

  Future<List<AppNotification>> call() => _repository.getAll();
}
