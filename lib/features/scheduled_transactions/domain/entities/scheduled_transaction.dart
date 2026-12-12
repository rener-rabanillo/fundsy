import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/core/domain/recurrence.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

/// A transaction that posts itself later: once (a future-dated transaction,
/// [postingCycle] null) or on every [postingCycle] from [startAt].
///
/// Accounts by [type]:
/// - inflow: [destinationAccountId] receives the money; [categoryId] (income)
///   is required.
/// - outflow: [sourceAccountId] pays; [categoryId] (expense) is required.
/// - transfer: from [sourceAccountId] to [destinationAccountId]; [categoryId]
///   only when the money crosses the budget boundary (as for transfers).
///
/// [nextOccurrenceAt] is derived by the repository when adding or updating
/// (from [startAt] and the cycle) and advanced as occurrences post. It is null
/// once the schedule has finished.
final class ScheduledTransaction {
  const ScheduledTransaction({
    required this.id,
    required this.type,
    this.sourceAccountId,
    this.destinationAccountId,
    this.categoryId,
    required this.description,
    required this.amount,
    this.note,
    this.postingCycle,
    this.semiMonthlyDays,
    required this.startAt,
    this.endDate,
    this.nextOccurrenceAt,
    this.isActive = true,
  });

  final String id;
  final TransactionType type;
  final String? sourceAccountId;
  final String? destinationAccountId;
  final String? categoryId;
  final String description;

  /// Always positive.
  final Money amount;
  final String? note;

  /// One of [Frequency.postingCycles], or null for a one-time schedule.
  final Frequency? postingCycle;

  /// Required only when [postingCycle] is [Frequency.semiMonthly].
  final SemiMonthlyDays? semiMonthlyDays;

  /// Local wall-clock time of the first occurrence. Every occurrence keeps its
  /// time of day.
  final DateTime startAt;

  /// The last calendar day an occurrence may fall on (recurring only).
  final DateTime? endDate;
  final DateTime? nextOccurrenceAt;
  final bool isActive;

  bool get isRecurring => postingCycle != null;

  /// The account the schedule mainly affects: the payer for outflows and
  /// transfers, the receiver for inflows.
  String get primaryAccountId => (type == TransactionType.inflow ? destinationAccountId : sourceAccountId)!;

  Recurrence get recurrence =>
      Recurrence(start: startAt, cycle: postingCycle, semiMonthlyDays: semiMonthlyDays, endDate: endDate);

  ScheduledTransaction copyWith({DateTime? nextOccurrenceAt, bool clearNextOccurrence = false, bool? isActive}) =>
      ScheduledTransaction(
        id: id,
        type: type,
        sourceAccountId: sourceAccountId,
        destinationAccountId: destinationAccountId,
        categoryId: categoryId,
        description: description,
        amount: amount,
        note: note,
        postingCycle: postingCycle,
        semiMonthlyDays: semiMonthlyDays,
        startAt: startAt,
        endDate: endDate,
        nextOccurrenceAt: clearNextOccurrence ? null : (nextOccurrenceAt ?? this.nextOccurrenceAt),
        isActive: isActive ?? this.isActive,
      );
}
