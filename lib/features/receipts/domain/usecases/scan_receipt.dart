import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/receipts/domain/entities/receipt_interpretation.dart';
import 'package:fundsy/features/receipts/domain/repositories/receipt_repository.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

/// Reads a receipt photo on the device, has the server's AI interpret the
/// text, and keeps only the details the app can use.
class ScanReceipt {
  const ScanReceipt(this._repository);

  final ReceiptRepository _repository;

  /// The longest description kept from the AI's answer.
  static const maxDescriptionLength = 100;

  Future<ReceiptInterpretation> call(
    String imagePath, {
    required List<Account> accounts,
    required List<Category> categories,
    required String languageCode,
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    final text = (await _repository.recognizeText(imagePath)).trim();
    if (text.isEmpty) {
      throw const RuleViolationException('No text was found on the receipt.', code: AppErrorCode.receiptNoText);
    }
    final choices = accounts.where((account) => !account.isClosed).toList(growable: false);
    final visible = categories.where((category) => !category.isHidden).toList(growable: false);
    final raw = await _repository.interpret(
      text,
      accounts: choices,
      categories: visible,
      now: at,
      languageCode: languageCode,
    );
    final result = sanitize(raw, accounts: choices, categories: visible, now: at);
    if (result.isEmpty) {
      throw const RuleViolationException('The receipt couldn’t be read.', code: AppErrorCode.receiptUnreadable);
    }
    return result;
  }

  /// Drops what the form can't take: a transfer, a date in the future, an
  /// amount that isn't positive, and accounts or categories that aren't among
  /// the user's open accounts and visible categories, or don't fit the type.
  static ReceiptInterpretation sanitize(
    ReceiptInterpretation raw, {
    required List<Account> accounts,
    required List<Category> categories,
    required DateTime now,
  }) {
    final type = raw.type == TransactionType.transfer ? null : raw.type;
    final categoryType = type == TransactionType.inflow ? CategoryType.income : CategoryType.expense;
    final occurredAt = raw.occurredAt;
    final amount = raw.amount;
    var description = raw.description?.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (description != null && description.length > maxDescriptionLength) {
      description = description.substring(0, maxDescriptionLength).trimRight();
    }
    final account = accounts.where((account) => account.id == raw.accountId && !account.isClosed).firstOrNull;
    final category = categories
        .where((category) => category.id == raw.categoryId && !category.isHidden && category.type == categoryType)
        .firstOrNull;
    return ReceiptInterpretation(
      type: type,
      occurredAt: occurredAt != null && !occurredAt.isAfter(now) && occurredAt.year >= 1970 ? occurredAt : null,
      amount: amount != null && amount.isPositive ? amount : null,
      description: description == null || description.isEmpty ? null : description,
      accountId: account?.id,
      categoryId: category?.id,
    );
  }
}
