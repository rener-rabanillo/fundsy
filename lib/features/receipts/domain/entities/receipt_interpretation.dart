import 'package:money2/money2.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

/// What the AI read from a scanned receipt, ready to prefill the new
/// transaction form. Every field is optional: whatever it couldn't tell is
/// left for the user, who always reviews the form before saving.
class ReceiptInterpretation {
  const ReceiptInterpretation({
    this.type,
    this.occurredAt,
    this.amount,
    this.description,
    this.accountId,
    this.categoryId,
  });

  /// [TransactionType.outflow] for a purchase, [TransactionType.inflow] for a
  /// refund. Never a transfer.
  final TransactionType? type;

  /// When the receipt was issued, as local wall-clock time.
  final DateTime? occurredAt;

  /// The total paid, in the app currency.
  final Money? amount;

  /// The store or a short summary of what was bought.
  final String? description;

  /// One of the user's accounts (e.g. the card named on the receipt).
  final String? accountId;

  /// One of the user's categories that fits the purchase.
  final String? categoryId;

  bool get isEmpty =>
      type == null &&
      occurredAt == null &&
      amount == null &&
      description == null &&
      accountId == null &&
      categoryId == null;
}
