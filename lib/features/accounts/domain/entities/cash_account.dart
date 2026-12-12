part of 'account.dart';

enum DayCountConvention {
  actual360('actual_360', 'Actual/360'),
  actual365('actual_365', 'Actual/365'),
  actualActual('actual_actual', 'Actual/Actual');

  const DayCountConvention(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static DayCountConvention fromDb(String value) => values.firstWhere(
    (convention) => convention.dbValue == value,
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown day count convention'),
  );
}

/// Interest rules for a demand deposit. While [isEnabled], earned interest is
/// computed and posted automatically as a transaction in [categoryId] (an
/// income category) on every payout cycle. Turning it off pauses posting but
/// keeps these details.
final class EarnedInterest {
  const EarnedInterest({
    required this.annualInterestRate,
    required this.withholdingTax,
    required this.requiredDailyBalance,
    required this.dayCountConvention,
    required this.payoutCycle,
    required this.startDate,
    required this.categoryId,
    this.isEnabled = true,
  });

  /// Percent per annum, 0–100.
  final Fixed annualInterestRate;

  /// Percent withheld from gross interest, 0–100.
  final Fixed withholdingTax;

  /// The minimum daily balance needed to earn interest.
  final Money requiredDailyBalance;
  final DayCountConvention dayCountConvention;

  /// One of [Frequency.payoutCycles].
  final Frequency payoutCycle;

  /// Payout periods are counted from this date.
  final DateTime startDate;
  final String categoryId;

  /// Whether interest is posted automatically.
  final bool isEnabled;

  EarnedInterest copyWith({bool? isEnabled}) => EarnedInterest(
    annualInterestRate: annualInterestRate,
    withholdingTax: withholdingTax,
    requiredDailyBalance: requiredDailyBalance,
    dayCountConvention: dayCountConvention,
    payoutCycle: payoutCycle,
    startDate: startDate,
    categoryId: categoryId,
    isEnabled: isEnabled ?? this.isEnabled,
  );
}

/// Money the user holds: either on-budget `cash` or off-budget `asset`.
/// Without [earnedInterest] it is treated as physical cash; with it, as a
/// demand deposit (even while automatic posting is turned off).
final class CashAccount extends Account {
  const CashAccount({
    required super.id,
    super.type = AccountType.cash,
    required super.name,
    required super.icon,
    required super.color,
    required super.balance,
    super.isClosed,
    this.earnedInterest,
  });

  final EarnedInterest? earnedInterest;

  bool get isDemandDeposit => earnedInterest != null;

  /// Interest is posted automatically.
  bool get earnedInterestEnabled => earnedInterest?.isEnabled ?? false;
}
