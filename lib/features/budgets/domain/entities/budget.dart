import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';

/// One expense category's plan for a month.
///
/// Only [amountFunded] is stored (assigned from the money bag). Everything
/// else is derived:
/// - [amountSpent]: that month's net spending on on-budget accounts (debits
///   minus refunds).
/// - [carryOver]: everything funded in earlier months minus everything spent
///   in them, counted from the month the budget was added. Positive is rolled over; negative is an overdraft.
/// - [totalBudget] = funded + carry-over, [amountRemaining] = total − spent.
final class Budget {
  const Budget({
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    this.categoryIsHidden = false,
    required this.month,
    required this.amountFunded,
    required this.amountSpent,
    required this.carryOver,
  });

  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final Color categoryColor;

  /// The category is hidden from forms; its budget stays listed until deleted.
  final bool categoryIsHidden;
  final YearMonth month;
  final Money amountFunded;
  final Money amountSpent;
  final Money carryOver;

  bool get isFunded => amountFunded.isPositive;

  /// True when earlier months were overspent overall.
  bool get hasOverdraft => carryOver.isNegative;

  /// The most that can be spent this month without overspending. Negative
  /// when an overdraft is bigger than this month's funding.
  Money get totalBudget => amountFunded + carryOver;

  Money get amountRemaining => totalBudget - amountSpent;

  bool get isOverspent => amountRemaining.isNegative;
}
