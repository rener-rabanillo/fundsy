import 'dart:typed_data';

import 'package:money2/money2.dart';

import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';

/// A transfer joined with its two legs.
class TransferModel {
  const TransferModel({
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

  final Uint8List id;
  final Uint8List sourceTransactionId;
  final Uint8List destinationTransactionId;
  final Uint8List sourceAccountId;
  final Uint8List destinationAccountId;
  final int amount;
  final String occurredAt;
  final String description;
  final String? note;
  final Uint8List? categoryId;

  factory TransferModel.fromMap(Map<String, Object?> map) => TransferModel(
    id: map['id'] as Uint8List,
    sourceTransactionId: map['source_transaction_id'] as Uint8List,
    destinationTransactionId: map['destination_transaction_id'] as Uint8List,
    sourceAccountId: map['source_account_id'] as Uint8List,
    destinationAccountId: map['destination_account_id'] as Uint8List,
    amount: map['amount'] as int,
    occurredAt: map['occurred_at'] as String,
    description: map['description'] as String,
    note: map['note'] as String?,
    categoryId: map['category_id'] as Uint8List?,
  );

  factory TransferModel.fromEntity(Transfer transfer) => TransferModel(
    id: DbCodecs.encodeId(transfer.id),
    sourceTransactionId: DbCodecs.encodeId(transfer.sourceTransactionId),
    destinationTransactionId: DbCodecs.encodeId(transfer.destinationTransactionId),
    sourceAccountId: DbCodecs.encodeId(transfer.sourceAccountId),
    destinationAccountId: DbCodecs.encodeId(transfer.destinationAccountId),
    amount: DbCodecs.encodeMoney(transfer.amount),
    occurredAt: DbCodecs.encodeLocalDateTime(transfer.occurredAt),
    description: transfer.description.trim(),
    note: transfer.note,
    categoryId: DbCodecs.encodeIdOrNull(transfer.categoryId),
  );

  Transfer toEntity(Currency currency) => Transfer(
    id: DbCodecs.decodeId(id),
    sourceTransactionId: DbCodecs.decodeId(sourceTransactionId),
    destinationTransactionId: DbCodecs.decodeId(destinationTransactionId),
    sourceAccountId: DbCodecs.decodeId(sourceAccountId),
    destinationAccountId: DbCodecs.decodeId(destinationAccountId),
    amount: DbCodecs.decodeMoney(amount, currency),
    occurredAt: DbCodecs.decodeLocalDateTime(occurredAt),
    description: description,
    note: note,
    categoryId: DbCodecs.decodeIdOrNull(categoryId),
  );

  /// The debit leg. [categoryId] is set only when the source is the
  /// on-budget side of a budget-crossing transfer.
  Map<String, Object?> sourceLeg(Uint8List? categoryId) =>
      _leg(sourceTransactionId, sourceAccountId, categoryId, debit: amount, credit: null);

  /// The credit leg.
  Map<String, Object?> destinationLeg(Uint8List? categoryId) =>
      _leg(destinationTransactionId, destinationAccountId, categoryId, debit: null, credit: amount);

  Map<String, Object?> _leg(
    Uint8List legId,
    Uint8List accountId,
    Uint8List? categoryId, {
    required int? debit,
    required int? credit,
  }) => {
    'id': legId,
    'account_id': accountId,
    'category_id': categoryId,
    'kind': 'transfer',
    'occurred_at': occurredAt,
    'description': description,
    'debit': debit,
    'credit': credit,
    'note': note,
  };
}
