import 'package:money2/money2.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';

/// Rules for user-entered transactions and transfers.
class TransactionValidator {
  const TransactionValidator(this._accounts, this._categories);

  final AccountRepository _accounts;
  final CategoryRepository _categories;

  /// Throws [ArgumentError] for invalid input and [RuleViolationException]
  /// for rules that depend on stored data.
  Future<void> validateTransaction(Transaction transaction) async {
    _requireText(transaction.id, 'id', 'Transaction ID is required.');
    _requireText(transaction.description, 'description', 'Description is required.');
    _requirePositive(transaction.amount);

    switch (transaction.kind) {
      case TransactionKind.transfer:
        throw ArgumentError('Use a transfer to move money between accounts.', 'kind');
      case TransactionKind.standard:
        if (transaction.categoryId == null || transaction.categoryId!.trim().isEmpty) {
          throw ArgumentError('Pick a category.', 'categoryId');
        }
        await _requireCategory(transaction.categoryId!);
      case TransactionKind.openingBalance:
        if (transaction.categoryId != null) {
          throw ArgumentError('An opening balance has no category.', 'categoryId');
        }
    }

    await _requireOpenAccount(transaction.accountId);
  }

  Future<void> validateTransfer(Transfer transfer) async {
    _requireText(transfer.id, 'id', 'Transfer ID is required.');
    _requireText(transfer.sourceTransactionId, 'sourceTransactionId', 'Transaction ID is required.');
    _requireText(transfer.destinationTransactionId, 'destinationTransactionId', 'Transaction ID is required.');
    _requireText(transfer.description, 'description', 'Description is required.');
    _requirePositive(transfer.amount);
    if (transfer.sourceAccountId == transfer.destinationAccountId) {
      throw ArgumentError('Pick two different accounts.', 'destinationAccountId');
    }
    if (transfer.sourceTransactionId == transfer.destinationTransactionId) {
      throw ArgumentError('Each leg needs its own transaction ID.', 'destinationTransactionId');
    }

    final source = await _requireOpenAccount(transfer.sourceAccountId);
    final destination = await _requireOpenAccount(transfer.destinationAccountId);
    final crossesBudget = source.isOnBudget != destination.isOnBudget;
    final categoryId = transfer.categoryId;

    if (!crossesBudget) {
      if (categoryId != null) {
        throw ArgumentError(
          'Transfers between two ${source.isOnBudget ? 'on' : 'off'}-budget accounts have no category.',
          'categoryId',
        );
      }
      return;
    }

    if (categoryId == null || categoryId.trim().isEmpty) {
      throw ArgumentError('Pick a category: this transfer moves money across the budget.', 'categoryId');
    }
    final category = await _requireCategory(categoryId);
    final expected = source.isOnBudget ? CategoryType.expense : CategoryType.income;
    if (category.type != expected) {
      throw RuleViolationException(
        source.isOnBudget
            ? 'Money leaving the budget needs an expense category.'
            : 'Money entering the budget needs an income category.',
        code: source.isOnBudget ? AppErrorCode.leavingBudgetNeedsExpense : AppErrorCode.enteringBudgetNeedsIncome,
      );
    }
  }

  Future<Account> _requireOpenAccount(String accountId) async {
    _requireText(accountId, 'accountId', 'Pick an account.');
    final account = await _accounts.getById(accountId);
    if (account == null) throw StateError('Account not found: $accountId');
    if (account.isClosed) {
      throw RuleViolationException(
        '${account.name} is closed. Reopen it to record transactions.',
        code: AppErrorCode.accountClosedForTransactions,
        args: {'account': account.name},
      );
    }
    return account;
  }

  Future<Category> _requireCategory(String categoryId) async {
    final category = await _categories.getById(categoryId);
    if (category == null) throw StateError('Category not found: $categoryId');
    return category;
  }

  static void _requireText(String value, String name, String message) {
    if (value.trim().isEmpty) throw ArgumentError(message, name);
  }

  static void _requirePositive(Money amount) {
    if (!amount.isPositive) {
      throw ArgumentError.value(amount.toString(), 'amount', 'Amount must be greater than zero.');
    }
  }
}
