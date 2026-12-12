import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/domain/repositories/scheduled_transaction_repository.dart';
import 'package:fundsy/features/scheduled_transactions/domain/validators/scheduled_transaction_validator.dart';

/// Saves a one-time (future-dated) or recurring transaction. Its next
/// occurrence is the first one at or after its start; occurrences already in
/// the past are posted by the next automation run.
class AddScheduledTransaction {
  const AddScheduledTransaction(this._repository, this._validator);

  final ScheduledTransactionRepository _repository;
  final ScheduledTransactionValidator _validator;

  Future<void> call(ScheduledTransaction schedule) async {
    await _validator.validate(schedule);
    final next = schedule.recurrence.firstOnOrAfter(schedule.startAt);
    await _repository.add(
      next == null
          ? schedule.copyWith(clearNextOccurrence: true, isActive: false)
          : schedule.copyWith(nextOccurrenceAt: next, isActive: true),
    );
  }
}
