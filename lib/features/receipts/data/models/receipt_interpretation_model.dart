import 'package:money2/money2.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/receipts/domain/entities/receipt_interpretation.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

/// The JSON exchanged with the server's receipt interpretation.
///
/// The AI answers with one object; every field may be null or missing:
///
/// ```json
/// {
///   "type": "outflow",                    // "outflow" (purchase) or "inflow" (refund)
///   "occurred_at": "2026-12-11T12:48:00", // local wall-clock time, no offset
///   "amount": "1500.00",                  // the total, in the app currency (string or number)
///   "description": "Grocery store",
///   "account_id": "<uuid from accounts>",
///   "category_id": "<uuid from categories>"
/// }
/// ```
///
/// Served by fundsy-api's `POST /ai/receipts/interpret` (`receipt.service.js`),
/// whose DeepSeek system prompt asks for exactly this object.
abstract final class ReceiptInterpretationModel {
  /// The server's limits (`receipt.service.js`): longer text, names or lists
  /// are cut here, so a scan never fails on them.
  static const maxTextLength = 8000;
  static const maxNameLength = 50;
  static const maxAccounts = 100;
  static const maxCategories = 200;

  /// A long receipt keeps its start (the merchant, the date) and its end
  /// (the totals).
  static const _textHeadLength = 3000;

  /// What the app sends: the recognized text and the choices the AI may use.
  static Map<String, Object?> request({
    required String text,
    required List<Account> accounts,
    required List<Category> categories,
    required DateTime now,
    required String currencyCode,
    required String languageCode,
  }) => {
    'text': _clip(text.trim()),
    'currency': currencyCode,
    'language': languageCode,
    'now': DbCodecs.encodeLocalDateTime(now),
    'accounts': [
      for (final account in accounts.take(maxAccounts))
        {'id': account.id, 'name': _name(account.name), 'type': account.type.name},
    ],
    'categories': [
      for (final category in categories.take(maxCategories))
        {'id': category.id, 'name': _name(category.name), 'type': category.type.name},
    ],
  };

  static String _clip(String text) {
    if (text.length <= maxTextLength) return text;
    const gap = '\n…\n';
    final tail = maxTextLength - _textHeadLength - gap.length;
    return '${text.substring(0, _textHeadLength)}$gap${text.substring(text.length - tail)}';
  }

  static String _name(String name) {
    final single = name.replaceAll(RegExp(r'\s+'), ' ').trim();
    return single.length <= maxNameLength ? single : single.substring(0, maxNameLength).trimRight();
  }

  /// Reads the AI's answer leniently: a field that is missing or can't be
  /// understood becomes null instead of failing the whole scan.
  static ReceiptInterpretation fromJson(Map<String, Object?> json, Currency currency) => ReceiptInterpretation(
    type: switch (json['type']) {
      'outflow' => TransactionType.outflow,
      'inflow' => TransactionType.inflow,
      _ => null,
    },
    occurredAt: _dateTime(json['occurred_at']),
    amount: _money(json['amount'], currency),
    description: _text(json['description']),
    accountId: _text(json['account_id']),
    categoryId: _text(json['category_id']),
  );

  static String? _text(Object? value) => value is String && value.trim().isNotEmpty ? value.trim() : null;

  static DateTime? _dateTime(Object? value) {
    if (value is! String) return null;
    final parsed = DateTime.tryParse(value.trim());
    // A time with an offset or `Z` is converted to the device's wall clock.
    return parsed == null ? null : (parsed.isUtc ? parsed.toLocal() : parsed);
  }

  static Money? _money(Object? value, Currency currency) {
    try {
      return switch (value) {
        num() when value.isFinite => Money.fromNumWithCurrency(value, currency),
        String() => Money.parseWithCurrency(value.replaceAll(RegExp(r'[^0-9.\-]'), ''), currency),
        _ => null,
      };
    } catch (_) {
      return null;
    }
  }
}
