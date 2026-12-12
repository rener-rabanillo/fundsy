import 'package:money2/money2.dart';

enum TransactionKind {
  /// A normal income or expense. A category is required.
  standard('standard'),

  /// The starting balance entered when an account was created. Uncategorized.
  openingBalance('opening_balance'),

  /// One leg of a Transfer. Edit it through the transfer, not directly.
  transfer('transfer');

  const TransactionKind(this.dbValue);

  final String dbValue;

  static TransactionKind fromDb(String value) => values.firstWhere(
    (kind) => kind.dbValue == value,
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown transaction kind'),
  );
}

/// From the user's point of view: [debit] is money leaving the account and
/// [credit] is money entering it. Balance = Σcredit − Σdebit.
enum EntrySide { debit, credit }

enum AutomationType {
  earnedInterest('earned_interest'),
  scheduledTransaction('scheduled_transaction');

  const AutomationType(this.dbValue);

  final String dbValue;

  static AutomationType fromDb(String value) => values.firstWhere(
    (type) => type.dbValue == value,
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown automation type'),
  );
}

/// Marks a transaction created by an automation rule.
final class TransactionAutomation {
  const TransactionAutomation({required this.type, required this.fingerprint, this.scheduledTransactionId});

  final AutomationType type;

  /// Deterministic SHA-256 hex of the rule plus its period. It is unique, so
  /// the same occurrence can't be posted twice (even from two devices).
  final String fingerprint;
  final String? scheduledTransactionId;
}

final class Transaction {
  const Transaction({
    required this.id,
    required this.accountId,
    this.categoryId,
    this.kind = TransactionKind.standard,
    required this.occurredAt,
    required this.description,
    required this.side,
    required this.amount,
    this.note,
    this.automation,
    this.importFingerprint,
  });

  final String id;
  final String accountId;
  final String? categoryId;
  final TransactionKind kind;

  /// Local wall-clock time. Stored without a timezone offset.
  final DateTime occurredAt;
  final String description;
  final EntrySide side;

  /// Always positive. [side] gives the direction.
  final Money amount;
  final String? note;
  final TransactionAutomation? automation;

  /// Set on rows imported from a bank statement: a deterministic SHA-256 hex
  /// of the statement row (see `StatementFingerprint`). It is unique, so the
  /// same row can't be imported twice. It never changes after insert.
  final String? importFingerprint;

  bool get isAutomated => automation != null;

  /// The effect on the account balance: positive for credits, negative for
  /// debits.
  Money get signedAmount => side == EntrySide.credit ? amount : -amount;
}
