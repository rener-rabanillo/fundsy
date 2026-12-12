import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/local_time.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/features/reminders/domain/usecases/set_reminder.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/test_database.dart';

void main() {
  late TestStore store;
  late SetReminder setReminder;

  setUp(() async {
    store = TestStore();
    setReminder = SetReminder(store.reminders);
    await store.accounts.add(card());
  });

  tearDown(() => store.close());

  ReminderTiming timing(int offset, [int hour = 9]) => ReminderTiming(offsetDays: offset, time: LocalTime(hour, 30));

  test('creates, updates in place and deletes one reminder per record, through the outbox', () async {
    await setReminder(ReminderType.creditDue, cardId, timing(1));
    final created = (await store.reminders.getFor(ReminderType.creditDue, cardId))!;
    expect(created.timing, timing(1));
    expect(await store.pendingOperation('reminder', created.id), 'insert');

    await setReminder(ReminderType.creditDue, cardId, timing(14, 7));
    final updated = (await store.reminders.getFor(ReminderType.creditDue, cardId))!;
    expect(updated.id, created.id);
    expect(updated.timing, timing(14, 7));
    expect(await store.count('reminders'), 1);

    await (await store.db).delete('sync_outbox');
    await setReminder(ReminderType.creditDue, cardId, null);
    expect(await store.reminders.getFor(ReminderType.creditDue, cardId), isNull);
    expect(await store.pendingOperation('reminder', created.id), 'delete');
  });

  test('the daily reminder has no record and no offset', () async {
    await setReminder(ReminderType.dailyLog, null, timing(0, 20));
    expect((await store.reminders.getFor(ReminderType.dailyLog, null))!.timing, timing(0, 20));

    expect(() => setReminder(ReminderType.dailyLog, null, timing(1)), throwsArgumentError);
    expect(() => setReminder(ReminderType.dailyLog, cardId, timing(0)), throwsArgumentError);
    expect(() => setReminder(ReminderType.creditDue, null, timing(0)), throwsArgumentError);
  });

  test('offsets are 0 to 14 days', () {
    expect(() => setReminder(ReminderType.creditDue, cardId, timing(15)), throwsArgumentError);
    expect(() => setReminder(ReminderType.creditDue, cardId, timing(-1)), throwsArgumentError);
  });
}
