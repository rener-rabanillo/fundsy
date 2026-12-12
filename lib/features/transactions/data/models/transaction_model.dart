import 'dart:typed_data';

import 'package:fundsy/core/database/db_codecs.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.accountId,
    this.categoryId,
    required this.kind,
    required this.occurredAt,
    required this.description,
    this.debit,
    this.credit,
    this.note,
    this.automationType,
    this.automationFingerprint,
    this.scheduledTransactionId,
    this.importFingerprint,
  });

  final Uint8List id;
  final Uint8List accountId;
  final Uint8List? categoryId;
  final String kind;
  final String occurredAt;
  final String description;
  final int? debit;
  final int? credit;
  final String? note;
  final String? automationType;
  final String? automationFingerprint;
  final Uint8List? scheduledTransactionId;
  final String? importFingerprint;

  factory TransactionModel.fromMap(Map<String, Object?> map) => TransactionModel(
    id: map['id'] as Uint8List,
    accountId: map['account_id'] as Uint8List,
    categoryId: map['category_id'] as Uint8List?,
    kind: map['kind'] as String,
    occurredAt: map['occurred_at'] as String,
    description: map['description'] as String,
    debit: map['debit'] as int?,
    credit: map['credit'] as int?,
    note: map['note'] as String?,
    automationType: map['automation_type'] as String?,
    automationFingerprint: map['automation_fingerprint'] as String?,
    scheduledTransactionId: map['scheduled_transaction_id'] as Uint8List?,
    importFingerprint: map['import_fingerprint'] as String?,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'account_id': accountId,
    'category_id': categoryId,
    'kind': kind,
    'occurred_at': occurredAt,
    'description': description,
    'debit': debit,
    'credit': credit,
    'note': note,
    'automation_type': automationType,
    'automation_fingerprint': automationFingerprint,
    'scheduled_transaction_id': scheduledTransactionId,
    'import_fingerprint': importFingerprint,
  };

  factory TransactionModel.fromEntity(Transaction transaction) {
    final amount = DbCodecs.encodeMoney(transaction.amount);
    final automation = transaction.automation;
    return TransactionModel(
      id: DbCodecs.encodeId(transaction.id),
      accountId: DbCodecs.encodeId(transaction.accountId),
      categoryId: DbCodecs.encodeIdOrNull(transaction.categoryId),
      kind: transaction.kind.dbValue,
      occurredAt: DbCodecs.encodeLocalDateTime(transaction.occurredAt),
      description: transaction.description.trim(),
      debit: transaction.side == EntrySide.debit ? amount : null,
      credit: transaction.side == EntrySide.credit ? amount : null,
      note: transaction.note,
      automationType: automation?.type.dbValue,
      automationFingerprint: automation?.fingerprint,
      scheduledTransactionId: DbCodecs.encodeIdOrNull(automation?.scheduledTransactionId),
      importFingerprint: transaction.importFingerprint,
    );
  }

  Transaction toEntity(Currency currency) => Transaction(
    id: DbCodecs.decodeId(id),
    accountId: DbCodecs.decodeId(accountId),
    categoryId: DbCodecs.decodeIdOrNull(categoryId),
    kind: TransactionKind.fromDb(kind),
    occurredAt: DbCodecs.decodeLocalDateTime(occurredAt),
    description: description,
    side: debit != null ? EntrySide.debit : EntrySide.credit,
    amount: DbCodecs.decodeMoney(debit ?? credit, currency),
    note: note,
    automation: automationType == null
        ? null
        : TransactionAutomation(
            type: AutomationType.fromDb(automationType!),
            fingerprint: automationFingerprint!,
            scheduledTransactionId: DbCodecs.decodeIdOrNull(scheduledTransactionId),
          ),
    importFingerprint: importFingerprint,
  );
}
