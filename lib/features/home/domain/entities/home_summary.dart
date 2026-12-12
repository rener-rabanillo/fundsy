import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';

/// The figures on the Home balance card. All values are derived from
/// accounts and transactions and are never stored.
final class HomeSummary {
  const HomeSummary({required this.month, required this.totalBalance, required this.received, required this.spent});

  final YearMonth month;

  /// Sum of the balances of on-budget (cash and credit) accounts. Owed credit
  /// balances are negative, so they reduce the total.
  final Money totalBalance;

  /// Income-categorized credits minus income-categorized debits in [month],
  /// on on-budget accounts.
  final Money received;

  /// Expense-categorized debits minus refunds in [month], on on-budget
  /// accounts (the same rule as budget spending).
  final Money spent;

  Money get saved => received - spent;
}
