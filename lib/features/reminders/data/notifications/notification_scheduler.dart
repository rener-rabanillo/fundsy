import 'dart:typed_data';

import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/reminders/data/datasources/scheduled_notification_local_datasource.dart';
import 'package:fundsy/features/reminders/data/notifications/local_notification_gateway.dart';
import 'package:fundsy/features/reminders/domain/services/reminder_planner.dart';

/// Keeps the OS's scheduled notifications equal to the planned ones.
///
/// Each run:
/// 1. records notifications whose time has passed in the local inbox;
/// 2. cancels scheduled notifications that are no longer planned (reminder
///    removed or changed, record deleted, goal funded…);
/// 3. reschedules planned notifications the OS no longer has pending (e.g.
///    after clearing app data or a failed schedule) or whose text or icon changed;
/// 4. schedules new ones, and cancels OS notifications we have no row for.
///
/// It is idempotent, so it can run from the foreground and the background.
class NotificationScheduler {
  const NotificationScheduler(this._store, this._gateway);

  final ScheduledNotificationLocalDatasource _store;
  final LocalNotificationGateway _gateway;

  Future<void> reconcile(List<PlannedNotification> planned, DateTime now) async {
    await _store.moveDeliveredToInbox(DbCodecs.encodeLocalDateTime(now));

    final wanted = <String, PlannedNotification>{
      for (final notification in planned)
        _key(DbCodecs.encodeId(notification.reminderId), _fireAt(notification)): notification,
    };
    final pending = await _gateway.pendingIds();
    final known = <int>{};

    for (final row in await _store.getAll()) {
      final notification = wanted.remove(_key(row.reminderId, row.fireAt));
      if (notification == null) {
        await _gateway.cancel(row.notificationId);
        await _store.delete(row.notificationId);
        continue;
      }
      known.add(row.notificationId);
      final art = notification.art;
      final changed =
          row.title != notification.title ||
          row.body != notification.body ||
          row.payload != notification.payload ||
          row.icon != art?.icon ||
          row.color != _encodeColor(art);
      if (changed) {
        await _store.updateContent(
          row.notificationId,
          title: notification.title,
          body: notification.body,
          payload: notification.payload,
          icon: art?.icon,
          color: _encodeColor(art),
        );
      }
      if (changed || !pending.contains(row.notificationId)) await _schedule(row.notificationId, notification);
    }

    for (final notification in wanted.values) {
      final id = await _store.insert(
        reminderId: DbCodecs.encodeId(notification.reminderId),
        fireAt: _fireAt(notification),
        title: notification.title,
        body: notification.body,
        payload: notification.payload,
        icon: notification.art?.icon,
        color: _encodeColor(notification.art),
      );
      known.add(id);
      await _schedule(id, notification);
    }

    for (final id in pending.difference(known)) {
      await _gateway.cancel(id);
    }
  }

  Future<void> _schedule(int id, PlannedNotification notification) => _gateway.schedule(
    id,
    fireAt: notification.fireAt,
    title: notification.title,
    body: notification.body,
    payload: notification.payload,
    art: notification.art,
  );

  static int? _encodeColor(NotificationArt? art) => art == null ? null : DbCodecs.encodeColor(art.color);

  static String _fireAt(PlannedNotification notification) => DbCodecs.encodeLocalDateTime(notification.fireAt);

  static String _key(Uint8List reminderId, String fireAt) => '${DbCodecs.decodeId(reminderId)}|$fireAt';
}
