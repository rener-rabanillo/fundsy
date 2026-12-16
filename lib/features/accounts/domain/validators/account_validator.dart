import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/core/domain/schedule_validator.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';

/// Business rules shared by AddAccount and UpdateAccount. They mirror the
/// CHECK constraints in the schema so users get a readable message instead of
/// a SQLite error. Throws [ArgumentError].
abstract final class AccountValidator {
  static final Fixed _hundred = Fixed.fromInt(100, decimalDigits: 0);

  static void validate(Account account) {
    _requireText(account.id, 'id', 'Account ID is required.');
    _requireText(account.name, 'name', 'Account name is required.');
    _requireText(account.icon, 'icon', 'Account icon is required.');

    switch (account) {
      case CashAccount(:final type, :final earnedInterest):
        if (type != AccountType.cash && type != AccountType.asset) {
          throw ArgumentError.value(type, 'type', 'Must be cash or asset');
        }
        if (earnedInterest != null) _validateEarnedInterest(earnedInterest);
      case CreditAccount():
        if (!account.creditLimit.isPositive) {
          throw ArgumentError.value(
            account.creditLimit.toString(),
            'creditLimit',
            'Credit limit must be greater than zero.',
          );
        }
        _requireDayOfMonth(account.statementDay, 'statementDay');
        _requireDayOfMonth(account.paymentGracePeriod, 'paymentGracePeriod');
      case LiabilityAccount():
        break;
      case LoanAccount():
        if (!account.principalAmount.isPositive) {
          throw ArgumentError.value(
            account.principalAmount.toString(),
            'principalAmount',
            'Principal amount must be greater than zero.',
          );
        }
        _requirePercent(account.annualContractualRate, 'annualContractualRate');
        if (account.loanTermInMonths <= 0) {
          throw ArgumentError.value(
            account.loanTermInMonths,
            'loanTermInMonths',
            'Loan term must be at least one month.',
          );
        }
        ScheduleValidator.validate(
          account.paymentCycle,
          account.semiMonthlyDays,
          allowed: Frequency.paymentCycles,
          name: 'paymentCycle',
        );
    }
  }

  /// Cash and asset accounts can't start negative. Liabilities and loans
  /// can't start positive. Credit accounts may start either way (an
  /// overpayment leaves a positive balance).
  static void validateOpeningBalance(AccountType type, Money openingBalance) {
    final valid = switch (type) {
      AccountType.cash || AccountType.asset => !openingBalance.isNegative,
      AccountType.liability || AccountType.loan => !openingBalance.isPositive,
      AccountType.credit => true,
    };
    if (!valid) {
      throw ArgumentError.value(
        openingBalance.toString(),
        'openingBalance',
        type == AccountType.cash || type == AccountType.asset
            ? 'Opening balance can’t be negative.'
            : 'Amount owed must be entered as a negative balance.',
      );
    }
  }

  static void _validateEarnedInterest(EarnedInterest interest) {
    _requirePercent(interest.annualInterestRate, 'annualInterestRate');
    _requirePercent(interest.withholdingTax, 'withholdingTax');
    if (interest.requiredDailyBalance.isNegative) {
      throw ArgumentError.value(
        interest.requiredDailyBalance.toString(),
        'requiredDailyBalance',
        'Required daily balance can’t be negative.',
      );
    }
    if (!Frequency.payoutCycles.contains(interest.payoutCycle)) {
      throw ArgumentError.value(interest.payoutCycle, 'payoutCycle', 'Unsupported payout cycle');
    }
    _requireText(interest.categoryId, 'categoryId', 'Pick an income category for earned interest.');
  }

  static void _requireText(String value, String name, String message) {
    if (value.trim().isEmpty) throw ArgumentError(message, name);
  }

  static void _requireDayOfMonth(int value, String name) {
    if (value < 1 || value > 31) {
      throw ArgumentError.value(value, name, 'Must be between 1 and 31.');
    }
  }

  static void _requirePercent(Fixed value, String name) {
    if (value < Fixed.zero || value > _hundred) {
      throw ArgumentError.value(value.toString(), name, 'Must be between 0 and 100.');
    }
  }
}
