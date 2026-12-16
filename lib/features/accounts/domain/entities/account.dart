import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/frequency.dart';

part 'cash_account.dart';
part 'credit_account.dart';
part 'liability_account.dart';
part 'loan_account.dart';

enum AccountType {
  cash('Cash'),
  credit('Credit'),
  asset('Asset'),
  liability('Liability'),
  loan('Loan');

  const AccountType(this.label);

  final String label;

  /// Only cash accounts are part of the budget. Assets (cash accounts left
  /// out of the budget), credit cards, liabilities and loans are tracked for
  /// net worth only.
  bool get isOnBudget => this == cash;
}

/// Something that holds money (assets) or represents money owed
/// (liabilities).
///
/// [balance] is derived from transactions (`Σcredit − Σdebit`) and is
/// read-only: it is ignored when adding or updating an account (pass a zero
/// `Money` for new accounts). Owed amounts
/// (credit, liability, loan) are negative.
sealed class Account {
  const Account({
    required this.id,
    required this.type,
    required this.name,
    required this.icon,
    required this.color,
    required this.balance,
    this.isClosed = false,
  });

  final String id;
  final AccountType type;
  final String name;
  final String icon;
  final Color color;
  final Money balance;
  final bool isClosed;

  bool get isOnBudget => type.isOnBudget;
}
