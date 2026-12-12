part of 'account.dart';

/// An amortized debt, off-budget. Like a liability, but with the details
/// needed to compute an amortization schedule.
final class LoanAccount extends Account {
  const LoanAccount({
    required super.id,
    required super.name,
    required super.icon,
    required super.color,
    required super.balance,
    super.isClosed,
    required this.principalAmount,
    required this.initialDate,
    required this.annualContractualRate,
    required this.loanTermInMonths,
    required this.paymentCycle,
    this.semiMonthlyDays,
  }) : super(type: AccountType.loan);

  /// The original amount borrowed.
  final Money principalAmount;
  final DateTime initialDate;

  /// Percent per annum, 0–100.
  final Fixed annualContractualRate;
  final int loanTermInMonths;

  /// One of [Frequency.paymentCycles].
  final Frequency paymentCycle;

  /// Required only when [paymentCycle] is [Frequency.semiMonthly].
  final SemiMonthlyDays? semiMonthlyDays;
}
