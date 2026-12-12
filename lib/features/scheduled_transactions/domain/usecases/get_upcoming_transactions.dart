import 'package:money2/money2.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/accounts/domain/services/earned_interest_calculator.dart';
import 'package:fundsy/features/accounts/domain/usecases/post_earned_interest.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/upcoming_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/domain/repositories/scheduled_transaction_repository.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// Everything that will post by itself, soonest first: active schedules'
/// next occurrences, and the next earned-interest payout of each open demand
/// deposit with automatic posting on (skipped when it would be zero).
class GetUpcomingTransactions {
  const GetUpcomingTransactions(this._schedules, this._accounts, this._transactions, this._currency);

  final ScheduledTransactionRepository _schedules;
  final AccountRepository _accounts;
  final TransactionRepository _transactions;
  final Currency _currency;

  Future<List<UpcomingTransaction>> call(DateTime now) async {
    final upcoming = <UpcomingTransaction>[
      for (final schedule in await _schedules.getAll())
        if (schedule.isActive && schedule.nextOccurrenceAt != null) UpcomingScheduled(schedule),
    ];
    for (final account in await _accounts.getAll()) {
      final interest = await interestFor(account, now);
      if (interest != null) upcoming.add(interest);
    }
    upcoming.sort((a, b) => a.dueAt.compareTo(b.dueAt));
    return upcoming;
  }

  /// The upcoming item with [id] (a schedule or an account), or null.
  Future<UpcomingTransaction?> byId(String id, DateTime now) async {
    final schedule = await _schedules.getById(id);
    if (schedule != null) {
      return schedule.isActive && schedule.nextOccurrenceAt != null ? UpcomingScheduled(schedule) : null;
    }
    final account = await _accounts.getById(id);
    return account == null ? null : interestFor(account, now);
  }

  Future<UpcomingInterest?> interestFor(Account account, DateTime now) async {
    if (account is! CashAccount || account.isClosed || !account.earnedInterestEnabled) return null;
    final history = InterestHistory.of(await _transactions.getAll(accountId: account.id));
    final payout = EarnedInterestCalculator.nextPayout(
      account.earnedInterest!,
      history.changes,
      currency: _currency,
      paidThrough: history.paidThrough,
      now: now,
    );
    if (payout == null || !payout.net.isPositive) return null;
    return UpcomingInterest(account, payout);
  }
}
