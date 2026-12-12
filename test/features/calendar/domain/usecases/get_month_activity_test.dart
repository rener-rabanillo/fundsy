import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/calendar/domain/usecases/get_month_activity.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';

var _sequence = 0;

Transaction _tx(
  EntrySide side,
  int amount,
  DateTime at, {
  TransactionKind kind = TransactionKind.standard,
  String accountId = walletId,
}) => Transaction(
  id: '01936f4e-0000-7000-8000-${(++_sequence).toString().padLeft(12, '0')}',
  accountId: accountId,
  categoryId: kind == TransactionKind.standard ? (side == EntrySide.credit ? salaryId : foodId) : null,
  kind: kind,
  occurredAt: at,
  description: 'Entry $_sequence',
  side: side,
  amount: php(amount),
);

void main() {
  late FakeTransactionRepository transactions;
  late GetMonthActivity getMonthActivity;
  final december = YearMonth(2026, 12);

  setUp(() {
    transactions = FakeTransactionRepository();
    getMonthActivity = GetMonthActivity(transactions);
  });

  test('sums inflows and outflows per day, across accounts', () async {
    transactions.transactions.addAll([
      _tx(EntrySide.credit, 5000000, DateTime(2026, 12, 1)), // first instant of the month
      _tx(EntrySide.debit, 30000, DateTime(2026, 12, 1, 12)),
      _tx(EntrySide.debit, 20000, DateTime(2026, 12, 1, 18), accountId: cardId),
      _tx(EntrySide.debit, 9900, DateTime(2026, 12, 31, 23, 59, 59)),
    ]);

    final activity = await getMonthActivity(december, currency: currency);

    expect(activity.days.keys.toSet(), {1, 31});
    expect(activity.days[1]!.inflow, php(5000000));
    expect(activity.days[1]!.outflow, php(50000));
    expect(activity.days[31]!.inflow, php(0));
    expect(activity.days[31]!.hasInflow, isFalse);
    expect(activity.days[31]!.outflow, php(9900));
    expect(activity.totalInflow, php(5000000));
    expect(activity.totalOutflow, php(59900));
  });

  test('opening balances and both transfer legs count; other months don’t', () async {
    transactions.transactions.addAll([
      _tx(EntrySide.debit, 1000, DateTime(2026, 11, 30, 23, 59, 59)),
      _tx(EntrySide.debit, 1000, DateTime(2027, 1, 1)), // first instant of the next month
      _tx(EntrySide.credit, 100000, DateTime(2026, 12, 5), kind: TransactionKind.openingBalance),
      _tx(EntrySide.debit, 2000, DateTime(2026, 12, 6), kind: TransactionKind.transfer),
      _tx(EntrySide.credit, 2000, DateTime(2026, 12, 6), kind: TransactionKind.transfer, accountId: bankId),
    ]);

    final activity = await getMonthActivity(december, currency: currency);

    expect(activity.days.keys.toSet(), {5, 6});
    expect(activity.days[5]!.inflow, php(100000));
    expect(activity.days[5]!.hasOutflow, isFalse);
    expect(activity.days[6]!.inflow, php(2000));
    expect(activity.days[6]!.outflow, php(2000));
    expect(activity.totalInflow, php(102000));
    expect(activity.totalOutflow, php(2000));
  });

  test('a month without transactions has no days', () async {
    final activity = await getMonthActivity(december, currency: currency);
    expect(activity.days, isEmpty);
    expect(activity.totalInflow, php(0));
  });
}
