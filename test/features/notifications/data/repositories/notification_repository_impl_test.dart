import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show Color;
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/local_time.dart';
import 'package:fundsy/features/notifications/data/datasources/notification_local_datasource.dart';
import 'package:fundsy/features/notifications/data/datasources/notification_seen_store.dart';
import 'package:fundsy/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:fundsy/features/notifications/presentation/pages/notifications_screen.dart';
import 'package:fundsy/features/reminders/data/datasources/scheduled_notification_local_datasource.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';

import '../../../../helpers/test_database.dart';

const _reminderId = '01936f4e-0000-7000-8000-0000000000f1';

class _MemorySeenStore implements NotificationSeenStore {
  int value = 0;

  @override
  Future<int> seenThroughId() async => value;

  @override
  Future<void> setSeenThroughId(int id) async => value = id;
}

void main() {
  late TestStore store;
  late _MemorySeenStore seen;
  late NotificationRepositoryImpl repository;
  late ScheduledNotificationLocalDatasource scheduled;

  setUp(() async {
    store = TestStore();
    seen = _MemorySeenStore();
    repository = NotificationRepositoryImpl(NotificationLocalDatasource(store.appDatabase), seen);
    scheduled = ScheduledNotificationLocalDatasource(store.appDatabase);
    await store.reminders.save(
      Reminder(
        id: _reminderId,
        type: ReminderType.dailyLog,
        timing: ReminderTiming(offsetDays: 0, time: LocalTime(20, 0)),
      ),
    );
  });

  tearDown(() => store.close());

  /// Schedules a notification at [fireAt] and delivers it.
  Future<void> deliver(DateTime fireAt, {String title = 'Expenses', String? payload, String? icon, int? color}) async {
    await scheduled.insert(
      reminderId: DbCodecs.encodeId(_reminderId),
      fireAt: DbCodecs.encodeLocalDateTime(fireAt),
      title: title,
      body: 'Record your expenses today',
      payload: payload,
      icon: icon,
      color: color,
    );
    await scheduled.moveDeliveredToInbox(DbCodecs.encodeLocalDateTime(fireAt));
  }

  test('lists delivered notifications newest first, dated when they fired', () async {
    await deliver(DateTime(2026, 12, 8, 20), title: 'Older');
    await deliver(
      DateTime(2026, 12, 9, 20),
      title: 'Newer',
      payload: '/accounts/x',
      icon: 'ic_bank',
      color: 0xFF1C0F8A,
    );

    final all = await repository.getAll();
    expect(all.map((n) => n.title), ['Newer', 'Older']);
    expect(all.first.deliveredAt, DateTime(2026, 12, 9, 20));
    expect(all.first.payload, '/accounts/x');
    expect(all.first.icon, 'ic_bank');
    expect(all.first.color, const Color(0xFF1C0F8A));
    expect(all.last.icon, isNull);
    expect(all.last.color, isNull);
    expect(all.first.body, 'Record your expenses today');
    expect(all.every((n) => !n.isRead), isTrue);
  });

  test('the count clears when seen, read or not, and counts only newer deliveries', () async {
    await deliver(DateTime(2026, 12, 8, 20));
    await deliver(DateTime(2026, 12, 9, 20));
    expect(await repository.countUnseen(), 2);

    await repository.markAllSeen();
    expect(await repository.countUnseen(), 0);
    expect((await repository.getAll()).every((n) => !n.isRead), isTrue);

    await deliver(DateTime(2026, 12, 10, 20));
    expect(await repository.countUnseen(), 1);
  });

  test('marking one read', () async {
    await deliver(DateTime(2026, 12, 9, 20));
    final id = (await repository.getAll()).single.id;
    await repository.markRead(id);
    expect((await repository.getAll()).single.isRead, isTrue);
    expect(() => repository.markRead(id + 100), throwsStateError);
  });

  test('expired notifications are left out', () async {
    await deliver(DateTime(2026, 12, 9, 20));
    await (await store.db).update('notifications', {'expires_at': '2000-01-01T00:00:00.000Z'});
    expect(await repository.getAll(), isEmpty);
    expect(await repository.countUnseen(), 0);
  });

  test('delivery times read naturally', () {
    final now = DateTime(2026, 12, 10, 12);
    // intl separates "AM"/"PM" with a narrow no-break space.
    String clock(int hour, int minute) => DateFormat.jm().format(DateTime(2026, 1, 1, hour, minute));
    expect(formatNotificationTime(DateTime(2026, 12, 10, 9, 5), now: now), clock(9, 5));
    expect(formatNotificationTime(DateTime(2026, 12, 9, 20), now: now), 'Yesterday · ${clock(20, 0)}');
    expect(formatNotificationTime(DateTime(2026, 12, 1, 20), now: now), 'Dec 1 · ${clock(20, 0)}');
    expect(formatNotificationTime(DateTime(2025, 12, 1, 20), now: now), 'Dec 1, 2025 · ${clock(20, 0)}');
  });
}
