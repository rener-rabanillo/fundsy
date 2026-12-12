import 'package:money2/money2.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/services/earned_interest_calculator.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

/// Something that will post by itself: the next occurrence of a scheduled
/// transaction, or the next earned-interest payout of a demand deposit.
sealed class UpcomingTransaction {
  const UpcomingTransaction();

  /// Opens `/scheduled-transactions/:id`: the schedule's ID, or the account's
  /// ID for earned interest.
  String get id;
  DateTime get dueAt;
  String get description;
  TransactionType get type;

  /// Always positive.
  Money get amount;
  String? get categoryId;
}

final class UpcomingScheduled extends UpcomingTransaction {
  const UpcomingScheduled(this.schedule);

  final ScheduledTransaction schedule;

  @override
  String get id => schedule.id;

  @override
  DateTime get dueAt => schedule.nextOccurrenceAt!;

  @override
  String get description => schedule.description;

  @override
  TransactionType get type => schedule.type;

  @override
  Money get amount => schedule.amount;

  @override
  String? get categoryId => schedule.categoryId;
}

/// The estimate assumes the balance stays as it is until the payout.
final class UpcomingInterest extends UpcomingTransaction {
  const UpcomingInterest(this.account, this.payout);

  final CashAccount account;
  final InterestPayout payout;

  EarnedInterest get interest => account.earnedInterest!;

  @override
  String get id => account.id;

  @override
  DateTime get dueAt => payout.payoutAt;

  @override
  String get description => 'Earned interest · ${account.name}';

  @override
  TransactionType get type => TransactionType.inflow;

  @override
  Money get amount => payout.net;

  @override
  String? get categoryId => interest.categoryId;
}
