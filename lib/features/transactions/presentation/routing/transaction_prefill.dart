import 'package:money2/money2.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

/// Values that fill a new transaction form, carried in the route's query
/// parameters, e.g.
/// `/transactions/new?type=outflow&datetime=2026-12-11T12%3A48%3A00&account=ID&category=ID&description=Groceries&amount=1500.00`.
///
/// Anything missing or unusable is left at the form's default, and the user
/// always reviews the form before saving.
class TransactionPrefill {
  const TransactionPrefill({
    this.type,
    this.occurredAt,
    this.accountId,
    this.categoryId,
    this.description,
    this.amount,
  });

  /// Inflow or outflow (transfers aren't prefilled).
  final TransactionType? type;

  /// Local wall-clock time.
  final DateTime? occurredAt;

  final String? accountId;
  final String? categoryId;
  final String? description;

  /// A plain decimal (`1500` or `1500.00`), parsed by the form in the app
  /// currency.
  final String? amount;

  static const typeKey = 'type';
  static const dateTimeKey = 'datetime';
  static const accountKey = 'account';
  static const categoryKey = 'category';
  static const descriptionKey = 'description';
  static const amountKey = 'amount';

  /// Older links name the account `accountId`.
  static const legacyAccountKey = 'accountId';

  static final _uuid = RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$');
  static final _decimal = RegExp(r'^\d+(\.\d+)?$');

  bool get isEmpty =>
      type == null &&
      occurredAt == null &&
      accountId == null &&
      categoryId == null &&
      description == null &&
      amount == null;

  factory TransactionPrefill.fromQuery(Map<String, String> query) {
    String? text(String key) {
      final value = query[key]?.trim();
      return value == null || value.isEmpty ? null : value;
    }

    String? id(String key) {
      final value = text(key);
      return value != null && _uuid.hasMatch(value) ? value.toLowerCase() : null;
    }

    final amount = text(amountKey)?.replaceAll(',', '');
    final dateTime = text(dateTimeKey);
    final parsed = dateTime == null ? null : DateTime.tryParse(dateTime);
    return TransactionPrefill(
      type: switch (text(typeKey)) {
        'inflow' => TransactionType.inflow,
        'outflow' => TransactionType.outflow,
        _ => null,
      },
      occurredAt: parsed == null ? null : (parsed.isUtc ? parsed.toLocal() : parsed),
      accountId: id(accountKey) ?? id(legacyAccountKey),
      categoryId: id(categoryKey),
      description: text(descriptionKey),
      amount: amount != null && _decimal.hasMatch(amount) ? amount : null,
    );
  }

  Map<String, String> toQuery() => {
    if (type case final type? when type != TransactionType.transfer) typeKey: type.name,
    if (occurredAt case final at?) dateTimeKey: DbCodecs.encodeLocalDateTime(at),
    accountKey: ?accountId,
    categoryKey: ?categoryId,
    descriptionKey: ?description,
    amountKey: ?amount,
  };

  /// [money] as the plain decimal the form's amount field takes.
  static String amountText(Money money) {
    final digits = money.currency.decimalDigits;
    return money.format(digits > 0 ? '0.${'0' * digits}' : '0');
  }
}
