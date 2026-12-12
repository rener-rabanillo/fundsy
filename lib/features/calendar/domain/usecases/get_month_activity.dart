import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/calendar/domain/entities/month_activity.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// Sums each day's inflows (credits) and outflows (debits) for the calendar,
/// across every account.
///
/// Every row in the transactions table counts: standard transactions,
/// opening balances and both legs of a transfer (its debit leg is an outflow
/// and its credit leg an inflow).
class GetMonthActivity {
  const GetMonthActivity(this._transactions);

  final TransactionRepository _transactions;

  Future<MonthActivity> call(YearMonth month, {required Currency currency}) async {
    final transactions = await _transactions.getAll(
      from: DateTime(month.year, month.month),
      to: DateTime(month.next.year, month.next.month),
    );

    final zero = Money.fromIntWithCurrency(0, currency);
    final inflows = <int, Money>{};
    final outflows = <int, Money>{};
    var totalInflow = zero;
    var totalOutflow = zero;

    for (final transaction in transactions) {
      final day = transaction.occurredAt.day;
      switch (transaction.side) {
        case EntrySide.credit:
          inflows[day] = (inflows[day] ?? zero) + transaction.amount;
          totalInflow += transaction.amount;
        case EntrySide.debit:
          outflows[day] = (outflows[day] ?? zero) + transaction.amount;
          totalOutflow += transaction.amount;
      }
    }

    final days = {
      for (final day in {...inflows.keys, ...outflows.keys})
        day: DayActivity(inflow: inflows[day] ?? zero, outflow: outflows[day] ?? zero),
    };
    return MonthActivity(month: month, days: days, totalInflow: totalInflow, totalOutflow: totalOutflow);
  }
}
