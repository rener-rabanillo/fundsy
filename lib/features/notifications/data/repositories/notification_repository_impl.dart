import 'package:fundsy/features/notifications/data/datasources/notification_local_datasource.dart';
import 'package:fundsy/features/notifications/data/datasources/notification_seen_store.dart';
import 'package:fundsy/features/notifications/domain/entities/app_notification.dart';
import 'package:fundsy/features/notifications/domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(this._datasource, this._seen);

  final NotificationLocalDatasource _datasource;
  final NotificationSeenStore _seen;

  @override
  Future<List<AppNotification>> getAll() async => [for (final model in await _datasource.getAll()) model.toEntity()];

  @override
  Future<int> countUnseen() async => _datasource.countAfter(await _seen.seenThroughId());

  @override
  Future<void> markAllSeen() async => _seen.setSeenThroughId(await _datasource.latestId());

  @override
  Future<void> markRead(int id) async {
    if (!await _datasource.markRead(id)) throw StateError('Notification not found: $id');
  }
}
