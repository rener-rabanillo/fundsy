import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_preview.dart';
import 'package:fundsy/features/statement_import/domain/services/statement_fingerprint.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:fundsy/features/transactions/domain/validators/transaction_validator.dart';

/// Saves every new record of a validated statement to [accountId] as
/// standard transactions, all or nothing. Rows already imported are skipped. Debits become expenses and credits income:
/// a record's own category wins, otherwise the default for its side. Each
/// row keeps its fingerprint (its ID is derived from it), so the next
/// preview of the same rows marks them as already imported.
class ImportStatement {
  const ImportStatement(this._transactions, this._categories, this._validator);

  final TransactionRepository _transactions;
  final CategoryRepository _categories;
  final TransactionValidator _validator;

  /// Returns the number of transactions saved (skipped rows not counted). Throws
  /// [RuleViolationException] when a record failed validation, and
  /// [ArgumentError] when a needed default category is missing or of the
  /// wrong type.
  Future<int> call(
    String accountId,
    StatementPreview preview, {
    String? expenseCategoryId,
    String? incomeCategoryId,
  }) async {
    if (!preview.allPassed || preview.newRecords.any((record) => record.fingerprint == null)) {
      throw const RuleViolationException(
        'Fix the records that failed before importing.',
        code: AppErrorCode.statementNotReady,
      );
    }
    final expense = preview.needingDefault(EntrySide.debit) == 0
        ? null
        : await _requireDefault(expenseCategoryId, CategoryType.expense, 'expenseCategoryId');
    final income = preview.needingDefault(EntrySide.credit) == 0
        ? null
        : await _requireDefault(incomeCategoryId, CategoryType.income, 'incomeCategoryId');

    final transactions = <Transaction>[
      for (final record in preview.newRecords)
        Transaction(
          id: StatementFingerprint.idFor(record.fingerprint!),
          accountId: accountId,
          categoryId: record.category?.id ?? (record.side == EntrySide.debit ? expense : income)!.id,
          occurredAt: record.occurredAt!,
          description: record.description!,
          side: record.side!,
          amount: record.amount!,
          importFingerprint: record.fingerprint,
        ),
    ];
    for (final transaction in transactions) {
      await _validator.validateTransaction(transaction);
    }
    await _transactions.addAll(transactions);
    return transactions.length;
  }

  Future<Category> _requireDefault(String? id, CategoryType type, String name) async {
    if (id == null || id.trim().isEmpty) {
      throw ArgumentError('Pick a default ${type.name} category.', name);
    }
    final category = await _categories.getById(id);
    if (category == null) throw StateError('Category not found: $id');
    if (category.type != type) {
      throw ArgumentError.value(id, name, 'The default category must be an ${type.name} category.');
    }
    return category;
  }
}
