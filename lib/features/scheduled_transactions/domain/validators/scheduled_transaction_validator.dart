import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/core/domain/schedule_validator.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

/// Rules for scheduled transactions. They mirror the CHECKs on
/// `scheduled_transactions` and the rules for the transactions they post.
class ScheduledTransactionValidator {
  const ScheduledTransactionValidator(this._accounts, this._categories);

  final AccountRepository _accounts;
  final CategoryRepository _categories;

  /// Throws [ArgumentError] for invalid input and [RuleViolationException]
  /// for rules that depend on stored data.
  Future<void> validate(ScheduledTransaction schedule) async {
    if (schedule.id.trim().isEmpty) throw ArgumentError('Scheduled transaction ID is required.', 'id');
    if (schedule.description.trim().isEmpty) throw ArgumentError('Description is required.', 'description');
    if (!schedule.amount.isPositive) {
      throw ArgumentError.value(schedule.amount.toString(), 'amount', 'Amount must be greater than zero.');
    }

    final cycle = schedule.postingCycle;
    if (cycle != null) {
      ScheduleValidator.validate(
        cycle,
        schedule.semiMonthlyDays,
        allowed: Frequency.postingCycles,
        name: 'postingCycle',
      );
    } else if (schedule.semiMonthlyDays != null) {
      throw ArgumentError.value(schedule.semiMonthlyDays, 'semiMonthlyDays', 'Only used with a semi-monthly cycle.');
    }
    final endDate = schedule.endDate;
    if (endDate != null) {
      if (cycle == null) throw ArgumentError('Only repeating transactions have an end date.', 'endDate');
      final start = DateTime(schedule.startAt.year, schedule.startAt.month, schedule.startAt.day);
      if (DateTime(endDate.year, endDate.month, endDate.day).isBefore(start)) {
        throw ArgumentError('The end date can’t be before the first date.', 'endDate');
      }
    }

    switch (schedule.type) {
      case TransactionType.inflow:
        if (schedule.sourceAccountId != null) {
          throw ArgumentError('An inflow has no source account.', 'sourceAccountId');
        }
        await _requireOpenAccount(schedule.destinationAccountId, 'destinationAccountId');
        await _requireCategory(schedule.categoryId, CategoryType.income);
      case TransactionType.outflow:
        if (schedule.destinationAccountId != null) {
          throw ArgumentError('An outflow has no destination account.', 'destinationAccountId');
        }
        await _requireOpenAccount(schedule.sourceAccountId, 'sourceAccountId');
        await _requireCategory(schedule.categoryId, CategoryType.expense);
      case TransactionType.transfer:
        if (schedule.sourceAccountId == schedule.destinationAccountId) {
          throw ArgumentError('Pick two different accounts.', 'destinationAccountId');
        }
        final source = await _requireOpenAccount(schedule.sourceAccountId, 'sourceAccountId');
        final destination = await _requireOpenAccount(schedule.destinationAccountId, 'destinationAccountId');
        if (source.isOnBudget == destination.isOnBudget) {
          if (schedule.categoryId != null) {
            throw ArgumentError('Transfers on one side of the budget have no category.', 'categoryId');
          }
        } else {
          await _requireCategory(schedule.categoryId, source.isOnBudget ? CategoryType.expense : CategoryType.income);
        }
    }
  }

  Future<Account> _requireOpenAccount(String? accountId, String name) async {
    if (accountId == null || accountId.trim().isEmpty) throw ArgumentError('Pick an account.', name);
    final account = await _accounts.getById(accountId);
    if (account == null) throw StateError('Account not found: $accountId');
    if (account.isClosed) {
      throw RuleViolationException(
        '${account.name} is closed. Reopen it to schedule transactions.',
        code: AppErrorCode.accountClosedForSchedules,
        args: {'account': account.name},
      );
    }
    return account;
  }

  Future<void> _requireCategory(String? categoryId, CategoryType type) async {
    if (categoryId == null || categoryId.trim().isEmpty) throw ArgumentError('Pick a category.', 'categoryId');
    final category = await _categories.getById(categoryId);
    if (category == null) throw StateError('Category not found: $categoryId');
    if (category.type != type) {
      throw RuleViolationException(
        'This needs ${type == CategoryType.income ? 'an income' : 'an expense'} category.',
        code: type == CategoryType.income
            ? AppErrorCode.scheduleNeedsIncomeCategory
            : AppErrorCode.scheduleNeedsExpenseCategory,
      );
    }
  }
}
