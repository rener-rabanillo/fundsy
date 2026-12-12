import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Color;
import 'package:fundsy/core/domain/local_time.dart';
import 'package:fundsy/features/reminders/data/datasources/scheduled_notification_local_datasource.dart';
import 'package:fundsy/features/reminders/data/notifications/local_notification_gateway.dart';
import 'package:fundsy/features/reminders/data/notifications/notification_scheduler.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/features/reminders/domain/services/reminder_planner.dart';

import '../../../../helpers/test_database.dart';

const _reminderId = '01936f4e-0000-7000-8000-0000000000f1';

class _FakeGateway implements LocalNotificationGateway {
  final pending = <int, String>{};
  var scheduleCalls = 0;

  @override
  Future<Set<int>> pendingIds() async => pending.keys.toSet();

  @override
  Future<void> schedule(
    int id, {
    required DateTime fireAt,
    required String title,
    required String body,
    String? payload,
    NotificationArt? art,
  }) async {
    scheduleCalls++;
    pending[id] = '$title|$body';
  }

  @override
  Future<void> cancel(int id) async => pending.remove(id);
}

PlannedNotification _daily(DateTime fireAt, {String body = 'Record your expenses today'}) =>
    PlannedNotification(reminderId: _reminderId, fireAt: fireAt, title: 'Expenses', body: body);

void main() {
  late TestStore store;
  late _FakeGateway gateway;
  late NotificationScheduler scheduler;

  setUp(() async {
    store = TestStore();
    gateway = _FakeGateway();
    scheduler = NotificationScheduler(ScheduledNotificationLocalDatasource(store.appDatabase), gateway);
    await store.reminders.save(
      Reminder(
        id: _reminderId,
        type: ReminderType.dailyLog,
        timing: ReminderTiming(offsetDays: 0, time: LocalTime(20, 0)),
      ),
    );
  });

  tearDown(() => store.close());

  final now = DateTime(2026, 12, 10, 10);
  final tonight = DateTime(2026, 12, 10, 20);
  final tomorrow = DateTime(2026, 12, 11, 20);

  test('schedules new notifications once, and stays put when nothing changed', () async {
    await scheduler.reconcile([_daily(tonight), _daily(tomorrow)], now);
    expect(gateway.pending, hasLength(2));
    expect(await store.count('scheduled_notifications'), 2);

    await scheduler.reconcile([_daily(tonight), _daily(tomorrow)], now);
    expect(gateway.scheduleCalls, 2);
  });

  test('cancels notifications that are no longer planned', () async {
    await scheduler.reconcile([_daily(tonight), _daily(tomorrow)], now);
    await scheduler.reconcile([_daily(tomorrow)], now);
    expect(gateway.pending, hasLength(1));
    expect(await store.count('scheduled_notifications'), 1);
  });

  test('reschedules what the OS lost, and updates changed text', () async {
    await scheduler.reconcile([_daily(tonight)], now);
    gateway.pending.clear();
    await scheduler.reconcile([_daily(tonight, body: 'New text')], now);
    expect(gateway.pending.values.single, 'Expenses|New text');
    expect((await store.rows('scheduled_notifications')).single['body'], 'New text');
  });

  test('stores the icon and color, delivers them to the inbox, and updates them when they change', () async {
    const color = Color(0xFF1C0F8A);
    PlannedNotification card(String icon) => PlannedNotification(
      reminderId: _reminderId,
      fireAt: tonight,
      title: 'BPI Credit Card',
      body: 'Pay your BPI Credit Card on or before Dec. 31, 2026',
      payload: '/accounts/x',
      art: NotificationArt(icon: icon, color: color),
    );
    await scheduler.reconcile([card('ic_creditcard')], now);
    var row = (await store.rows('scheduled_notifications')).single;
    expect(row['icon'], 'ic_creditcard');
    expect(row['color'], color.toARGB32());

    await scheduler.reconcile([card('ic_bank')], now);
    row = (await store.rows('scheduled_notifications')).single;
    expect(row['icon'], 'ic_bank');
    expect(gateway.scheduleCalls, 2);

    await scheduler.reconcile(const [], DateTime(2026, 12, 10, 21));
    final inbox = (await store.rows('notifications')).single;
    expect(inbox['icon'], 'ic_bank');
    expect(inbox['color'], color.toARGB32());
  });

  test('a transfer keeps only its color; the daily reminder has neither', () async {
    await scheduler.reconcile([
      PlannedNotification(
        reminderId: _reminderId,
        fireAt: tonight,
        title: 'Transfer',
        body: 'Savings',
        art: const NotificationArt.transfer(Color(0xFF98BF4E)),
      ),
      _daily(tomorrow),
    ], now);
    final rows = await store.rows('scheduled_notifications');
    expect(rows.map((row) => (row['icon'], row['color'])), [(null, 0xFF98BF4E), (null, null)]);
  });

  test('cancels OS notifications it has no record of', () async {
    gateway.pending[999] = 'stray';
    await scheduler.reconcile(const [], now);
    expect(gateway.pending, isEmpty);
  });

  test('fired notifications move into the inbox', () async {
    await scheduler.reconcile([_daily(tonight), _daily(tomorrow)], now);
    gateway.pending.remove(gateway.pending.keys.first); // the OS delivered tonight's

    await scheduler.reconcile([_daily(tomorrow)], DateTime(2026, 12, 10, 21));

    final inbox = await store.rows('notifications');
    expect(inbox.single['title'], 'Expenses');
    expect(inbox.single['status'], 'delivered');
    expect(await store.count('scheduled_notifications'), 1);
    expect(gateway.pending, hasLength(1));
  });

  test('deleting the reminder cascades to its scheduled rows, which the next run cancels', () async {
    await scheduler.reconcile([_daily(tonight)], now);
    await store.reminders.deleteFor(ReminderType.dailyLog, null);
    expect(await store.count('scheduled_notifications'), 0);
    await scheduler.reconcile(const [], now);
    expect(gateway.pending, isEmpty);
  });
}
