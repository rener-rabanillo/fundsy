import 'package:money2/money2.dart';

/// Money moved from [sourceAccountId] to [destinationAccountId], stored as a
/// debit leg and a credit leg.
///
/// [categoryId] is used only when the transfer crosses the budget boundary:
/// - on-budget → off-budget: an expense category (money leaves the budget)
/// - off-budget → on-budget: an income category (money enters the money bag)
/// - both on-budget or both off-budget: null (budget and money bag unchanged)
final class Transfer {
  const Transfer({
    required this.id,
    required this.sourceTransactionId,
    required this.destinationTransactionId,
    required this.sourceAccountId,
    required this.destinationAccountId,
    required this.amount,
    required this.occurredAt,
    required this.description,
    this.note,
    this.categoryId,
  });

  final String id;
  final String sourceTransactionId;
  final String destinationTransactionId;
  final String sourceAccountId;
  final String destinationAccountId;

  /// Always positive.
  final Money amount;

  /// Local wall-clock time.
  final DateTime occurredAt;
  final String description;
  final String? note;
  final String? categoryId;
}
