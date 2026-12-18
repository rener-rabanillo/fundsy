import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/receipts/domain/entities/receipt_interpretation.dart';
import 'package:fundsy/features/receipts/domain/repositories/receipt_repository.dart';
import 'package:fundsy/features/receipts/domain/services/receipt_text_reader.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// Reads a receipt photo on the device and keeps only the details the app
/// can use.
///
/// The text is read by [ReceiptTextReader] first (fixed rules, offline). The
/// server's AI is asked only when that misses the total or the category: its
/// details come first and the local ones fill what it left out. When the
/// server can't help (offline, unreachable, no answer), whatever was read
/// locally is used; with nothing at all, its error is thrown.
class ScanReceipt {
  const ScanReceipt(this._repository, this._transactions, this._reader);

  final ReceiptRepository _repository;
  final TransactionRepository _transactions;
  final ReceiptTextReader _reader;

  /// The longest description kept from the answer.
  static const maxDescriptionLength = 100;

  /// How far back earlier purchases are looked up for the store's category.
  static const historyLength = Duration(days: 365);

  /// Reads the photo and interprets it: [readText] then [interpret].
  Future<ReceiptInterpretation> call(
    String imagePath, {
    required List<Account> accounts,
    required List<Category> categories,
    required String languageCode,
    DateTime? now,
  }) async => interpret(
    await readText(imagePath),
    accounts: accounts,
    categories: categories,
    languageCode: languageCode,
    now: now,
  );

  /// The text printed on the receipt photo at [imagePath], read on the
  /// device. Throws `receiptNoText` when there is none.
  Future<String> readText(String imagePath) async {
    final text = (await _repository.recognizeText(imagePath)).trim();
    if (text.isEmpty) {
      throw const RuleViolationException('No text was found on the receipt.', code: AppErrorCode.receiptNoText);
    }
    return text;
  }

  /// Turns the receipt's [text] into transaction details: read on the device
  /// first, the server's AI only for what that missed.
  Future<ReceiptInterpretation> interpret(
    String text, {
    required List<Account> accounts,
    required List<Category> categories,
    required String languageCode,
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    final choices = accounts.where((account) => !account.isClosed).toList(growable: false);
    final visible = categories.where((category) => !category.isHidden).toList(growable: false);

    final local = sanitize(
      _reader.read(
        text,
        accounts: choices,
        categories: visible,
        now: at,
        history: await _transactions.getAll(from: at.subtract(historyLength)),
      ),
      accounts: choices,
      categories: visible,
      now: at,
    );
    if (local.amount != null && local.categoryId != null) return local;

    final ReceiptInterpretation server;
    try {
      server = await _repository.interpret(
        text,
        accounts: choices,
        categories: visible,
        now: at,
        languageCode: languageCode,
      );
    } on AppException {
      if (hasDetails(local)) return local;
      rethrow;
    }
    final result = sanitize(merge(server, local), accounts: choices, categories: visible, now: at);
    if (!hasDetails(result)) {
      throw const RuleViolationException('The receipt couldn’t be read.', code: AppErrorCode.receiptUnreadable);
    }
    return result;
  }

  /// True when [result] holds something besides the type (a type alone, the
  /// purchase every receipt defaults to, prefills nothing useful).
  static bool hasDetails(ReceiptInterpretation result) =>
      result.occurredAt != null ||
      result.amount != null ||
      result.description != null ||
      result.accountId != null ||
      result.categoryId != null;

  /// [first]'s details, with [fallback]'s where [first] has none. Run the
  /// result through [sanitize]: a category may not fit the merged type.
  static ReceiptInterpretation merge(ReceiptInterpretation first, ReceiptInterpretation fallback) =>
      ReceiptInterpretation(
        type: first.type ?? fallback.type,
        occurredAt: first.occurredAt ?? fallback.occurredAt,
        amount: first.amount ?? fallback.amount,
        description: first.description ?? fallback.description,
        accountId: first.accountId ?? fallback.accountId,
        categoryId: first.categoryId ?? fallback.categoryId,
      );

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
