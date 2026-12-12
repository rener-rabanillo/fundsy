import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/automation_fingerprint.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/accounts/domain/services/earned_interest_calculator.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// Description of posted interest rows.
const String earnedInterestDescription = 'Earned interest';

/// The balance changes and payout progress of one interest-earning account.
final class InterestHistory {
  const InterestHistory(this.changes, this.paidThrough);

  final List<BalanceChange> changes;

  /// The end of the last period already paid, or null.
  final DateTime? paidThrough;

  static InterestHistory of(List<Transaction> transactions) {
    DateTime? paidThrough;
    for (final transaction in transactions) {
      if (transaction.automation?.type != AutomationType.earnedInterest) continue;
      if (paidThrough == null || transaction.occurredAt.isAfter(paidThrough)) paidThrough = transaction.occurredAt;
    }
    return InterestHistory([
      for (final transaction in transactions) BalanceChange(transaction.occurredAt, transaction.signedAmount),
    ], paidThrough);
  }
}

/// Credits the earned interest of every open demand deposit with automatic
/// posting on, for each payout period that ended by [now] and hasn't been
/// paid (periods after the last posted payout). Payouts of zero are skipped.
/// Returns how many were posted.
///
/// Each payout is fingerprinted by account and period end, and its ID is
/// derived from that, so a period is paid at most once on any device.
class PostEarnedInterest {
  const PostEarnedInterest(this._accounts, this._transactions, this._currency);

  final AccountRepository _accounts;
  final TransactionRepository _transactions;
  final Currency _currency;

  Future<int> call(DateTime now) async {
    var posted = 0;
    for (final account in await _accounts.getAll()) {
      if (account is! CashAccount || account.isClosed || !account.earnedInterestEnabled) continue;
      final interest = account.earnedInterest!;
      final history = InterestHistory.of(await _transactions.getAll(accountId: account.id));
      final payouts = EarnedInterestCalculator.payoutsThrough(
        interest,
        history.changes,
        currency: _currency,
        paidThrough: history.paidThrough,
        until: now,
      );
      for (final payout in payouts) {
        if (!payout.net.isPositive) continue;
        final fingerprint = AutomationFingerprint.earnedInterest(account.id, payout.periodEnd);
        final inserted = await _transactions.addAutomated(
          Transaction(
            id: AutomationFingerprint.idFor(fingerprint),
            accountId: account.id,
            categoryId: interest.categoryId,
            occurredAt: payout.payoutAt,
            description: earnedInterestDescription,
            side: EntrySide.credit,
            amount: payout.net,
            automation: TransactionAutomation(type: AutomationType.earnedInterest, fingerprint: fingerprint),
          ),
        );
        if (inserted) posted++;
      }
    }
    return posted;
  }
}
