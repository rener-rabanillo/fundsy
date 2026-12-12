import 'package:money2/money2.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';

/// What the user picks at the top of the transaction form.
enum TransactionType {
  /// Money entering one account (a credit).
  inflow('Inflow'),

  /// Money leaving one account (a debit).
  outflow('Outflow'),

  /// Money moved between two of the user's accounts.
  transfer('Transfer');

  const TransactionType(this.label);

  final String label;
}

/// One row of the transactions list: a single transaction, or a transfer
/// with its two legs merged.
sealed class TransactionEntry {
  const TransactionEntry();

  /// The transaction ID that opens this entry. For a transfer, its source
  /// leg; either leg finds the same transfer.
  String get id;
  TransactionType get type;
  DateTime get occurredAt;

  /// Always positive.
  Money get amount;
  String get description;
  String? get categoryId;
  String? get note;

  bool involvesAccount(String accountId);
}

/// An income, expense or opening balance posted to one account.
final class SingleEntry extends TransactionEntry {
  const SingleEntry(this.transaction);

  final Transaction transaction;

  @override
  String get id => transaction.id;

  @override
  TransactionType get type => transaction.side == EntrySide.credit ? TransactionType.inflow : TransactionType.outflow;

  @override
  DateTime get occurredAt => transaction.occurredAt;

  @override
  Money get amount => transaction.amount;

  @override
  String get description => transaction.description;

  @override
  String? get categoryId => transaction.categoryId;

  @override
  String? get note => transaction.note;

  @override
  bool involvesAccount(String accountId) => transaction.accountId == accountId;
}

/// Both legs of a transfer as one entry.
final class TransferEntry extends TransactionEntry {
  const TransferEntry(this.transfer);

  final Transfer transfer;

  @override
  String get id => transfer.sourceTransactionId;

  @override
  TransactionType get type => TransactionType.transfer;

  @override
  DateTime get occurredAt => transfer.occurredAt;

  @override
  Money get amount => transfer.amount;

  @override
  String get description => transfer.description;

  @override
  String? get categoryId => transfer.categoryId;

  @override
  String? get note => transfer.note;

  @override
  bool involvesAccount(String accountId) =>
      transfer.sourceAccountId == accountId || transfer.destinationAccountId == accountId;
}

/// Narrows the transactions list. Null fields don't filter.
///
/// [startDate] and [endDate] are calendar days, both inclusive.
final class TransactionFilter {
  const TransactionFilter({this.type, this.accountId, this.categoryId, this.startDate, this.endDate});

  final TransactionType? type;

  /// Matches a transfer when either of its accounts is this one.
  final String? accountId;
  final String? categoryId;
  final DateTime? startDate;
  final DateTime? endDate;

  /// How many filters are set; the date range counts as one.
  int get activeCount => [type, accountId, categoryId, startDate ?? endDate].nonNulls.length;

  bool get isEmpty => activeCount == 0;

  /// The query range: midnight of [startDate] (inclusive) up to midnight
  /// after [endDate] (exclusive).
  DateTime? get from => startDate == null ? null : DateTime(startDate!.year, startDate!.month, startDate!.day);

  DateTime? get to => endDate == null ? null : DateTime(endDate!.year, endDate!.month, endDate!.day + 1);

  bool matches(TransactionEntry entry) {
    if (type != null && entry.type != type) return false;
    if (accountId != null && !entry.involvesAccount(accountId!)) return false;
    if (categoryId != null && entry.categoryId != categoryId) return false;
    if (from != null && entry.occurredAt.isBefore(from!)) return false;
    if (to != null && !entry.occurredAt.isBefore(to!)) return false;
    return true;
  }
}

enum TransactionSort {
  newestFirst('Newest first'),
  oldestFirst('Oldest first'),
  highestAmount('Highest amount'),
  lowestAmount('Lowest amount');

  const TransactionSort(this.label);

  final String label;

  /// Date-sorted lists are grouped by [TransactionPeriod]; amount-sorted
  /// lists aren't.
  bool get isByDate => this == newestFirst || this == oldestFirst;

  /// Orders entries; amount ties fall back to newest first.
  int compare(TransactionEntry a, TransactionEntry b) {
    final newest = b.occurredAt.compareTo(a.occurredAt);
    return switch (this) {
      newestFirst => newest,
      oldestFirst => -newest,
      highestAmount => _orElse(b.amount.compareTo(a.amount), newest),
      lowestAmount => _orElse(a.amount.compareTo(b.amount), newest),
    };
  }

  static int _orElse(int first, int second) => first != 0 ? first : second;
}

/// The date groups of the transactions list. Weeks start on Monday. A
/// transaction falls in the first period that contains it, in this order, so
/// e.g. yesterday is "Yesterday" even when it was also last week.
enum TransactionPeriod {
  /// Dated after today.
  upcoming('Upcoming'),
  today('Today'),
  yesterday('Yesterday'),
  thisWeek('This week'),
  lastWeek('Last week'),
  thisMonth('This month'),
  lastMonth('Last month'),
  longAgo('A long time ago');

  const TransactionPeriod(this.label);

  final String label;

  static TransactionPeriod of(DateTime occurredAt, {required DateTime now}) {
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final thisWeek = DateTime(now.year, now.month, now.day - (now.weekday - DateTime.monday));
    final lastWeek = DateTime(thisWeek.year, thisWeek.month, thisWeek.day - 7);
    final thisMonth = DateTime(now.year, now.month);
    final lastMonth = DateTime(now.year, now.month - 1);

    bool onOrAfter(DateTime start) => !occurredAt.isBefore(start);

    if (onOrAfter(tomorrow)) return upcoming;
    if (onOrAfter(today)) return TransactionPeriod.today;
    if (onOrAfter(yesterday)) return TransactionPeriod.yesterday;
    if (onOrAfter(thisWeek)) return TransactionPeriod.thisWeek;
    if (onOrAfter(lastWeek)) return TransactionPeriod.lastWeek;
    if (onOrAfter(thisMonth)) return TransactionPeriod.thisMonth;
    if (onOrAfter(lastMonth)) return TransactionPeriod.lastMonth;
    return longAgo;
  }
}
