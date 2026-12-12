import 'dart:typed_data';

import 'package:money2/money2.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

/// A `scheduled_transactions` row.
class ScheduledTransactionModel {
  const ScheduledTransactionModel({
    required this.id,
    required this.type,
    this.sourceAccountId,
    this.destinationAccountId,
    this.categoryId,
    required this.description,
    required this.amount,
    this.note,
    this.postingCycle,
    this.firstDayOfSemiMonthly,
    this.secondDayOfSemiMonthly,
    required this.startAt,
    this.endDate,
    this.nextOccurrenceAt,
    required this.isActive,
  });

  final Uint8List id;
  final String type;
  final Uint8List? sourceAccountId;
  final Uint8List? destinationAccountId;
  final Uint8List? categoryId;
  final String description;
  final int amount;
  final String? note;
  final String? postingCycle;
  final int? firstDayOfSemiMonthly;
  final int? secondDayOfSemiMonthly;
  final String startAt;
  final String? endDate;
  final String? nextOccurrenceAt;
  final int isActive;

  factory ScheduledTransactionModel.fromMap(Map<String, Object?> map) => ScheduledTransactionModel(
    id: map['id'] as Uint8List,
    type: map['type'] as String,
    sourceAccountId: map['source_account_id'] as Uint8List?,
    destinationAccountId: map['destination_account_id'] as Uint8List?,
    categoryId: map['category_id'] as Uint8List?,
    description: map['description'] as String,
    amount: map['amount'] as int,
    note: map['note'] as String?,
    postingCycle: map['posting_cycle'] as String?,
    firstDayOfSemiMonthly: map['first_day_of_semi_monthly'] as int?,
    secondDayOfSemiMonthly: map['second_day_of_semi_monthly'] as int?,
    startAt: map['start_at'] as String,
    endDate: map['end_date'] as String?,
    nextOccurrenceAt: map['next_occurrence_at'] as String?,
    isActive: map['is_active'] as int,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'type': type,
    'source_account_id': sourceAccountId,
    'destination_account_id': destinationAccountId,
    'category_id': categoryId,
    'description': description,
    'amount': amount,
    'note': note,
    'posting_cycle': postingCycle,
    'first_day_of_semi_monthly': firstDayOfSemiMonthly,
    'second_day_of_semi_monthly': secondDayOfSemiMonthly,
    'start_at': startAt,
    'end_date': endDate,
    'next_occurrence_at': nextOccurrenceAt,
    'is_active': isActive,
  };

  factory ScheduledTransactionModel.fromEntity(ScheduledTransaction schedule) => ScheduledTransactionModel(
    id: DbCodecs.encodeId(schedule.id),
    type: schedule.type.name,
    sourceAccountId: DbCodecs.encodeIdOrNull(schedule.sourceAccountId),
    destinationAccountId: DbCodecs.encodeIdOrNull(schedule.destinationAccountId),
    categoryId: DbCodecs.encodeIdOrNull(schedule.categoryId),
    description: schedule.description.trim(),
    amount: DbCodecs.encodeMoney(schedule.amount),
    note: schedule.note,
    postingCycle: DbCodecs.encodeFrequencyOrNull(schedule.postingCycle),
    firstDayOfSemiMonthly: schedule.semiMonthlyDays?.first,
    secondDayOfSemiMonthly: schedule.semiMonthlyDays?.second,
    startAt: DbCodecs.encodeLocalDateTime(schedule.startAt),
    endDate: DbCodecs.encodeDateOrNull(schedule.endDate),
    nextOccurrenceAt: schedule.nextOccurrenceAt == null
        ? null
        : DbCodecs.encodeLocalDateTime(schedule.nextOccurrenceAt!),
    isActive: DbCodecs.encodeBool(schedule.isActive),
  );

  ScheduledTransaction toEntity(Currency currency) => ScheduledTransaction(
    id: DbCodecs.decodeId(id),
    type: TransactionType.values.byName(type),
    sourceAccountId: DbCodecs.decodeIdOrNull(sourceAccountId),
    destinationAccountId: DbCodecs.decodeIdOrNull(destinationAccountId),
    categoryId: DbCodecs.decodeIdOrNull(categoryId),
    description: description,
    amount: DbCodecs.decodeMoney(amount, currency),
    note: note,
    postingCycle: DbCodecs.decodeFrequencyOrNull(postingCycle),
    semiMonthlyDays: firstDayOfSemiMonthly == null
        ? null
        : SemiMonthlyDays(firstDayOfSemiMonthly!, secondDayOfSemiMonthly!),
    startAt: DbCodecs.decodeLocalDateTime(startAt),
    endDate: DbCodecs.decodeDateOrNull(endDate),
    nextOccurrenceAt: nextOccurrenceAt == null ? null : DbCodecs.decodeLocalDateTime(nextOccurrenceAt),
    isActive: DbCodecs.decodeBool(isActive),
  );
}
