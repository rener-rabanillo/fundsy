import 'package:fundsy/features/notifications/domain/repositories/notification_repository.dart';

/// The number on the notifications button.
class CountUnseenNotifications {
  const CountUnseenNotifications(this._repository);

  final NotificationRepository _repository;

  Future<int> call() => _repository.countUnseen();
}
