part of 'account.dart';

/// A credit card or credit line (on-budget). The balance is negative while
/// money is owed: purchases (debits) make it more negative, payments
/// (credits) move it toward zero. The details drive billing-due reminders.
final class CreditAccount extends Account {
  const CreditAccount({
    required super.id,
    required super.name,
    required super.icon,
    required super.color,
    required super.balance,
    super.isClosed,
    required this.creditLimit,
    required this.statementDay,
    required this.paymentGracePeriod,
  }) : super(type: AccountType.credit);

  final Money creditLimit;

  /// Day of the month the statement is generated, 1–31.
  final int statementDay;

  /// Days after the statement date that payment is due, 1–31.
  final int paymentGracePeriod;

  /// The remaining credit line. Can go negative when over the limit.
  Money get availableCredit => creditLimit + balance;
}
