import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';

import '../../../../helpers/fixtures.dart';

SingleEntry single(String id, DateTime at, {EntrySide side = EntrySide.debit, int amount = 100, String? category}) =>
    SingleEntry(
      Transaction(
        id: id,
        accountId: walletId,
        categoryId: category,
        occurredAt: at,
        description: id,
        side: side,
        amount: php(amount),
      ),
    );

TransferEntry transfer(String id, DateTime at) => TransferEntry(
  Transfer(
    id: id,
    sourceTransactionId: '$id-s',
    destinationTransactionId: '$id-d',
    sourceAccountId: walletId,
    destinationAccountId: savingsAssetId,
    amount: php(500),
    occurredAt: at,
    description: 'Transfer',
  ),
);

void main() {
  group('TransactionPeriod.of', () {
    // Wednesday, 9 December 2026. The week started on Monday the 7th.
    final now = DateTime(2026, 12, 9, 15, 30);
    TransactionPeriod of(DateTime date) => TransactionPeriod.of(date, now: now);

    test('groups by the first period that contains the date', () {
      expect(of(DateTime(2026, 12, 10)), TransactionPeriod.upcoming);
      expect(of(DateTime(2026, 12, 9, 23, 59)), TransactionPeriod.today, reason: 'later today is still today');
      expect(of(DateTime(2026, 12, 9)), TransactionPeriod.today);
      expect(of(DateTime(2026, 12, 8, 23, 59)), TransactionPeriod.yesterday);
      expect(of(DateTime(2026, 12, 7)), TransactionPeriod.thisWeek);
      expect(of(DateTime(2026, 12, 6, 23, 59)), TransactionPeriod.lastWeek);
      expect(of(DateTime(2026, 11, 30)), TransactionPeriod.lastWeek);
      expect(of(DateTime(2026, 11, 29)), TransactionPeriod.lastMonth);
      expect(of(DateTime(2026, 11, 1)), TransactionPeriod.lastMonth);
      expect(of(DateTime(2026, 10, 31, 23, 59)), TransactionPeriod.longAgo);
    });

    test('uses "This month" for earlier days of the month outside the last two weeks', () {
      final lateInMonth = DateTime(2026, 12, 23, 9); // Wednesday; last week starts on the 14th.
      expect(TransactionPeriod.of(DateTime(2026, 12, 13), now: lateInMonth), TransactionPeriod.thisMonth);
      expect(TransactionPeriod.of(DateTime(2026, 12, 1), now: lateInMonth), TransactionPeriod.thisMonth);
    });

    test('on a Monday, yesterday wins over last week', () {
      final monday = DateTime(2026, 12, 7, 8);
      expect(TransactionPeriod.of(DateTime(2026, 12, 6, 12), now: monday), TransactionPeriod.yesterday);
      expect(TransactionPeriod.of(DateTime(2026, 12, 5, 12), now: monday), TransactionPeriod.lastWeek);
    });

    test('in January, last month is December of the previous year', () {
      final january = DateTime(2027, 1, 20);
      expect(TransactionPeriod.of(DateTime(2026, 12, 15), now: january), TransactionPeriod.lastMonth);
      expect(TransactionPeriod.of(DateTime(2026, 11, 30), now: january), TransactionPeriod.longAgo);
    });
  });

  group('TransactionFilter', () {
    test('counts the date range once', () {
      final filter = TransactionFilter(
        type: TransactionType.outflow,
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 9),
      );
      expect(filter.activeCount, 2);
      expect(const TransactionFilter().isEmpty, isTrue);
    });

    test('includes the whole end day', () {
      final filter = TransactionFilter(startDate: DateTime(2026, 12, 1), endDate: DateTime(2026, 12, 9));
      expect(filter.matches(single('a', DateTime(2026, 12, 9, 23, 59))), isTrue);
      expect(filter.matches(single('b', DateTime(2026, 12, 10))), isFalse);
      expect(filter.matches(single('c', DateTime(2026, 11, 30, 23, 59))), isFalse);
    });

    test('matches a transfer by either account and by type', () {
      final entry = transfer('t', DateTime(2026, 12, 9));
      expect(const TransactionFilter(accountId: savingsAssetId).matches(entry), isTrue);
      expect(const TransactionFilter(accountId: walletId).matches(entry), isTrue);
      expect(const TransactionFilter(accountId: cardId).matches(entry), isFalse);
      expect(const TransactionFilter(type: TransactionType.transfer).matches(entry), isTrue);
      expect(const TransactionFilter(type: TransactionType.outflow).matches(entry), isFalse);
    });

    test('derives inflow and outflow from the side', () {
      final inflow = single('in', DateTime(2026, 12, 9), side: EntrySide.credit);
      expect(const TransactionFilter(type: TransactionType.inflow).matches(inflow), isTrue);
      expect(const TransactionFilter(type: TransactionType.outflow).matches(inflow), isFalse);
    });
  });

  group('TransactionSort', () {
    final older = single('older', DateTime(2026, 12, 1), amount: 900);
    final newer = single('newer', DateTime(2026, 12, 9), amount: 100);
    final newerSameAmount = single('newer-same', DateTime(2026, 12, 8), amount: 900);

    List<String> sorted(TransactionSort sort) =>
        ([older, newer, newerSameAmount]..sort(sort.compare)).map((entry) => entry.id).toList();

    test('orders by date', () {
      expect(sorted(TransactionSort.newestFirst), ['newer', 'newer-same', 'older']);
      expect(sorted(TransactionSort.oldestFirst), ['older', 'newer-same', 'newer']);
    });

    test('orders by amount, ties newest first', () {
      expect(sorted(TransactionSort.highestAmount), ['newer-same', 'older', 'newer']);
      expect(sorted(TransactionSort.lowestAmount), ['newer', 'newer-same', 'older']);
    });
  });
}
