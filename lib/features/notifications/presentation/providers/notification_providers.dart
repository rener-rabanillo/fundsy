import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/notifications/data/datasources/notification_local_datasource.dart';
import 'package:fundsy/features/notifications/data/datasources/notification_seen_store.dart';
import 'package:fundsy/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:fundsy/features/notifications/domain/entities/app_notification.dart';
import 'package:fundsy/features/notifications/domain/repositories/notification_repository.dart';
import 'package:fundsy/features/notifications/domain/usecases/count_unseen_notifications.dart';
import 'package:fundsy/features/notifications/domain/usecases/get_notifications.dart';
import 'package:fundsy/features/notifications/domain/usecases/mark_notification_read.dart';
import 'package:fundsy/features/notifications/domain/usecases/mark_notifications_seen.dart';
import 'package:fundsy/core/providers/local_data.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) =>
      NotificationRepositoryImpl(NotificationLocalDatasource(ref.watch(appDatabaseProvider)), NotificationSeenStore()),
);

/// `/notifications`: every delivered notification, newest first.
final notificationsProvider = FutureProvider.autoDispose<List<AppNotification>>((ref) {
  reloadOnChanges(ref, LocalTables.notifications);
  return GetNotifications(ref.watch(notificationRepositoryProvider))();
});

/// The number on the notifications button.
final unseenNotificationCountProvider = FutureProvider<int>((ref) {
  reloadOnChanges(ref, LocalTables.notifications);
  return CountUnseenNotifications(ref.watch(notificationRepositoryProvider))();
});

final markNotificationsSeenProvider = Provider<MarkNotificationsSeen>(
  (ref) => MarkNotificationsSeen(ref.watch(notificationRepositoryProvider)),
);

final markNotificationReadProvider = Provider<MarkNotificationRead>(
  (ref) => MarkNotificationRead(ref.watch(notificationRepositoryProvider)),
);

/// Refreshes the list and the count, e.g. after reminders were delivered.
void invalidateNotifications(Ref ref) => ref
  ..invalidate(notificationsProvider)
  ..invalidate(unseenNotificationCountProvider);
