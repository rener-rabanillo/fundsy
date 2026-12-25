import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/core/domain/local_time.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/reminders/data/notifications/localized_reminder_texts.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/features/reminders/domain/services/reminder_planner.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

import 'package:fundsy/l10n/app_localizations.dart';

import '../../../../helpers/fixtures.dart';

const _liabilityId = '01936f4e-0000-7000-8000-000000000006';
const _scheduleId = '01936f4e-0000-7000-8000-0000000000e1';
const _reminderId = '01936f4e-0000-7000-8000-0000000000f1';

Reminder _reminder(ReminderType type, String? entityId, {int offset = 0, int hour = 8, bool enabled = true}) =>
    Reminder(
      id: _reminderId,
      type: type,
      entityId: entityId,
      isEnabled: enabled,
      timing: ReminderTiming(offsetDays: offset, time: LocalTime(hour, 0)),
    );

LiabilityAccount _liability({int balance = -500000}) => LiabilityAccount(
  id: _liabilityId,
  name: 'Tuition',
  icon: 'ic_school',
  color: color,
  balance: php(balance),
  dueDate: DateTime(2026, 12, 12),
);

ScheduledTransaction _schedule({TransactionType type = TransactionType.outflow, String? categoryId = foodId}) =>
    ScheduledTransaction(
      id: _scheduleId,
      type: type,
      sourceAccountId: walletId,
      destinationAccountId: type == TransactionType.transfer ? bankId : null,
      categoryId: categoryId,
      description: 'Groceries',
      amount: php(300000),
      postingCycle: Frequency.weekly,
      startAt: DateTime(2026, 12, 4, 9),
      nextOccurrenceAt: DateTime(2026, 12, 11, 9),
    );

void main() {
  setUpAll(initializeDateFormatting);

  final now = DateTime(2026, 12, 10, 10);

  List<PlannedNotification> plan(
    Reminder reminder, {
    List<Account>? accounts,
    List<ScheduledTransaction>? schedules,
    Duration? horizon,
  }) => ReminderPlanner.plan(
    [reminder],
    ReminderSources(
      accounts: accounts ?? [wallet(), bank(), card(), _liability()],
      goals: const [],
      scheduledTransactions: schedules ?? [_schedule()],
      categories: [food(), salary()],
    ),
    now: now,
    horizon: horizon ?? ReminderPlanner.defaultHorizon,
    texts: LocalizedReminderTexts(lookupAppLocalizations(const Locale('en'))),
  );

  test('the daily reminder fires every day in the window, with no payload or icon', () {
    final planned = plan(_reminder(ReminderType.dailyLog, null, hour: 20));
    expect(planned.map((n) => n.fireAt), [for (var day = 10; day <= 16; day++) DateTime(2026, 12, day, 20)]);
    expect(planned.first.title, 'Expenses');
    expect(planned.first.body, 'Record your expenses today');
    expect(planned.first.payload, isNull);
    expect(planned.first.art, isNull);
  });

  test('times that already passed today are skipped', () {
    expect(plan(_reminder(ReminderType.dailyLog, null, hour: 9)).first.fireAt, DateTime(2026, 12, 11, 9));
  });

  test('credit card: statement day plus grace period, offset days before', () {
    // Statement Dec 15 + 21 days = Jan 5, reminded a day before.
    final planned = plan(
      _reminder(ReminderType.creditDue, cardId, offset: 1, hour: 9),
      horizon: const Duration(days: 30),
    );
    final notification = planned.single;
    expect(notification.fireAt, DateTime(2027, 1, 4, 9));
    expect(notification.title, 'Card');
    expect(notification.body, 'Pay your Card on or before Jan. 5, 2027');
    expect(notification.payload, '/accounts/$cardId');
    expect(notification.art, const NotificationArt(icon: 'ic_creditcard', color: color));
  });

  test('liability: due date while owed; nothing once paid off or closed', () {
    final planned = plan(_reminder(ReminderType.liabilityDue, _liabilityId)).single;
    expect(planned.fireAt, DateTime(2026, 12, 12, 8));
    expect(planned.title, 'Tuition');
    expect(planned.body, 'Pay your liability on or before Dec. 12, 2026');
    expect(planned.payload, '/accounts/$_liabilityId');

    expect(plan(_reminder(ReminderType.liabilityDue, _liabilityId), accounts: [_liability(balance: 0)]), isEmpty);
  });

  test('scheduled transaction: category title, description body, category icon', () {
    final planned = plan(_reminder(ReminderType.scheduledTransaction, _scheduleId)).single;
    expect(planned.fireAt, DateTime(2026, 12, 11, 8));
    expect(planned.title, 'Food');
    expect(planned.body, 'Groceries');
    expect(planned.payload, '/scheduled-transactions/$_scheduleId');
    expect(planned.art, const NotificationArt(icon: 'ic_food', color: color));
  });

  test('an uncategorized transfer uses the transfer icon', () {
    final planned = plan(
      _reminder(ReminderType.scheduledTransaction, _scheduleId),
      schedules: [_schedule(type: TransactionType.transfer, categoryId: null)],
    ).single;
    expect(planned.title, 'Transfer');
    expect(planned.art, const NotificationArt.transfer(color));
  });

  test('a scheduled transaction on a closed account is not announced: it will not be posted', () {
    final reminder = _reminder(ReminderType.scheduledTransaction, _scheduleId);
    expect(plan(reminder, accounts: [wallet(isClosed: true), bank()]), isEmpty);

    final transfer = _schedule(type: TransactionType.transfer, categoryId: null);
    expect(plan(reminder, accounts: [wallet(), bank()], schedules: [transfer]), hasLength(1));
    expect(plan(reminder, accounts: [wallet(isClosed: true), bank()], schedules: [transfer]), isEmpty);
  });

  test('disabled reminders and missing records produce nothing', () {
    expect(plan(_reminder(ReminderType.dailyLog, null, enabled: false)), isEmpty);
    expect(plan(_reminder(ReminderType.scheduledTransaction, _scheduleId), schedules: const []), isEmpty);
    expect(plan(_reminder(ReminderType.creditDue, cardId), accounts: const []), isEmpty);
  });

  test('reminder dates abbreviate months with a period, except May', () {
    expect(formatReminderDate(DateTime(2026, 12, 31)), 'Dec. 31, 2026');
    expect(formatReminderDate(DateTime(2026, 5, 1)), 'May 1, 2026');
  });
}
