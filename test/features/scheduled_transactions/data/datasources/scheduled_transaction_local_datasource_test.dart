import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/automation_fingerprint.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/core/domain/local_time.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/domain/usecases/post_due_scheduled_transactions.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/test_database.dart';

const _scheduleId = '01936f4e-0000-7000-8000-0000000000e1';

ScheduledTransaction _schedule({
  TransactionType type = TransactionType.outflow,
  String? source = walletId,
  String? destination,
  String? categoryId = foodId,
  Frequency? cycle = Frequency.monthly,
  SemiMonthlyDays? days,
  DateTime? start,
  DateTime? endDate,
}) {
  final startAt = start ?? DateTime(2026, 10, 31, 9);
  final schedule = ScheduledTransaction(
    id: _scheduleId,
    type: type,
    sourceAccountId: source,
    destinationAccountId: destination,
    categoryId: categoryId,
    description: 'Rent',
    amount: php(1500000),
    note: 'Auto',
    postingCycle: cycle,
    semiMonthlyDays: days,
    startAt: startAt,
    endDate: endDate,
  );
  return schedule.copyWith(nextOccurrenceAt: schedule.recurrence.firstOnOrAfter(startAt));
}

void main() {
  late TestStore store;
  late PostDueScheduledTransactions postDue;

  setUp(() async {
    store = TestStore();
    postDue = PostDueScheduledTransactions(store.schedules);
    for (final category in [food(), salary()]) {
      await store.categories.add(category);
    }
    for (final account in [wallet(), bank(), card(), savingsAsset()]) {
      await store.accounts.add(account);
    }
  });

  tearDown(() => store.close());

  Future<int> balanceOf(String id) async => (await store.accounts.getById(id))!.balance.minorUnits.toInt();

  test('round-trips a recurring schedule and records the outbox insert', () async {
    final schedule = _schedule(
      cycle: Frequency.semiMonthly,
      days: const SemiMonthlyDays(15, 31),
      endDate: DateTime(2027, 6, 30),
    );
    await store.schedules.add(schedule);

    final stored = (await store.schedules.getById(_scheduleId))!;
    expect(stored.type, TransactionType.outflow);
    expect(stored.amount, php(1500000));
    expect(stored.postingCycle, Frequency.semiMonthly);
    expect(stored.semiMonthlyDays, const SemiMonthlyDays(15, 31));
    expect(stored.startAt, DateTime(2026, 10, 31, 9));
    expect(stored.endDate, DateTime(2027, 6, 30));
    expect(stored.nextOccurrenceAt, DateTime(2026, 10, 31, 9));
    expect(stored.isActive, isTrue);
    expect(await store.pendingOperation('scheduled_transaction', _scheduleId), 'insert');
  });

  test('a one-time schedule round-trips without a cycle', () async {
    await store.schedules.add(_schedule(cycle: null, start: DateTime(2026, 12, 24, 18, 30)));
    final stored = (await store.schedules.getById(_scheduleId))!;
    expect(stored.postingCycle, isNull);
    expect(stored.isRecurring, isFalse);
    expect(stored.nextOccurrenceAt, DateTime(2026, 12, 24, 18, 30));
  });

  test('posts missed occurrences once each, clamped to month ends, and is idempotent', () async {
    await store.schedules.add(_schedule());
    final now = DateTime(2026, 12, 10);

    expect(await postDue(now), 2); // Oct 31 and Nov 30.
    expect(await postDue(now), 0);

    final posted = await store.transactions.getAll(accountId: walletId);
    expect(posted.map((t) => t.occurredAt), unorderedEquals([DateTime(2026, 10, 31, 9), DateTime(2026, 11, 30, 9)]));
    for (final transaction in posted) {
      expect(transaction.categoryId, foodId);
      expect(transaction.automation?.type, AutomationType.scheduledTransaction);
      expect(transaction.id, AutomationFingerprint.idFor(transaction.automation!.fingerprint));
      expect(await store.pendingOperation('transaction', transaction.id), 'insert');
    }
    expect(await balanceOf(walletId), -3000000);
    expect((await store.schedules.getById(_scheduleId))!.nextOccurrenceAt, DateTime(2026, 12, 31, 9));
  });

  test('an occurrence already posted (e.g. by another isolate) is skipped but the schedule still advances', () async {
    final schedule = _schedule();
    await store.schedules.add(schedule);
    final occurrence = DateTime(2026, 10, 31, 9);
    expect(await store.schedules.postOccurrence(schedule, occurrence, next: DateTime(2026, 11, 30, 9)), isTrue);
    expect(await store.schedules.postOccurrence(schedule, occurrence, next: DateTime(2026, 11, 30, 9)), isFalse);
    expect(await store.count('transactions'), 1);
  });

  test('a one-time schedule posts and then finishes inactive', () async {
    await store.schedules.add(
      _schedule(
        type: TransactionType.inflow,
        source: null,
        destination: bankId,
        categoryId: salaryId,
        cycle: null,
        start: DateTime(2026, 12, 1, 8),
      ),
    );
    expect(await postDue(DateTime(2026, 12, 10)), 1);
    final stored = (await store.schedules.getById(_scheduleId))!;
    expect(stored.isActive, isFalse);
    expect(stored.nextOccurrenceAt, isNull);
    expect(await balanceOf(bankId), 1500000);
    expect(await store.schedules.getDue(DateTime(2030)), isEmpty);
  });

  test('a recurring schedule stops after its end date', () async {
    await store.schedules.add(_schedule(endDate: DateTime(2026, 11, 30)));
    expect(await postDue(DateTime(2027, 3, 1)), 2);
    expect((await store.schedules.getById(_scheduleId))!.isActive, isFalse);
  });

  test('a transfer out of the budget posts two legs with the category on the on-budget leg', () async {
    await store.schedules.add(
      _schedule(
        type: TransactionType.transfer,
        destination: savingsAssetId,
        cycle: null,
        start: DateTime(2026, 12, 1, 9),
      ),
    );
    expect(await postDue(DateTime(2026, 12, 10)), 1);

    final legs = await store.rows('transactions', where: "kind = 'transfer'");
    expect(legs, hasLength(2));
    final source = legs.singleWhere((row) => row['debit'] != null);
    final destination = legs.singleWhere((row) => row['credit'] != null);
    expect(TestStore.categoryOf(source), foodId);
    expect(TestStore.categoryOf(destination), isNull);
    expect(await store.count('transfers'), 1);
    expect(await balanceOf(walletId), -1500000);
    expect(await balanceOf(savingsAssetId), 1500000);
  });

  test('a transfer between on-budget accounts is uncategorized', () async {
    await store.schedules.add(
      _schedule(
        type: TransactionType.transfer,
        destination: bankId,
        categoryId: null,
        cycle: null,
        start: DateTime(2026, 12, 1),
      ),
    );
    await postDue(DateTime(2026, 12, 10));
    final legs = await store.rows('transactions', where: "kind = 'transfer'");
    expect(legs.map(TestStore.categoryOf), [null, null]);
  });

  test('a closed account skips the occurrence, and the schedule still advances', () async {
    await store.schedules.add(_schedule(start: DateTime(2026, 12, 1, 9)));
    await store.accounts.close(walletId, true);
    expect(await postDue(DateTime(2026, 12, 10)), 0);
    expect(await store.count('transactions'), 0);
    expect((await store.schedules.getById(_scheduleId))!.nextOccurrenceAt, DateTime(2027, 1, 1, 9));
  });

  test('delete keeps posted transactions unlinked and deletes the reminder through the outbox', () async {
    await store.schedules.add(_schedule(start: DateTime(2026, 12, 1, 9)));
    await postDue(DateTime(2026, 12, 10));
    final reminder = Reminder(
      id: '01936f4e-0000-7000-8000-0000000000f1',
      type: ReminderType.scheduledTransaction,
      entityId: _scheduleId,
      timing: ReminderTiming(offsetDays: 1, time: LocalTime(9, 0)),
    );
    await store.reminders.save(reminder);
    await (await store.db).delete('sync_outbox'); // Everything so far was pushed.

    await store.schedules.delete(_scheduleId);

    expect(await store.schedules.getById(_scheduleId), isNull);
    final posted = (await store.rows('transactions')).single;
    expect(posted['scheduled_transaction_id'], isNull);
    expect(await store.count('reminders'), 0);
    expect(await store.pendingOperation('reminder', reminder.id), 'delete');
    expect(await store.pendingOperation('scheduled_transaction', _scheduleId), 'delete');
    expect(await store.pendingOperation('transaction', DbCodecs.decodeId(posted['id']! as Uint8List)), 'update');
  });
}
