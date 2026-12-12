import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/domain/repositories/scheduled_transaction_repository.dart';
import 'package:fundsy/features/scheduled_transactions/domain/validators/scheduled_transaction_validator.dart';

/// Replaces a schedule's details. The schedule restarts from its (new) start:
/// the next occurrence is the first one at or after it. Days already posted
/// are never posted again, because occurrences are fingerprinted by day.
class UpdateScheduledTransaction {
  const UpdateScheduledTransaction(this._repository, this._validator);

  final ScheduledTransactionRepository _repository;
  final ScheduledTransactionValidator _validator;

  Future<void> call(ScheduledTransaction schedule) async {
    await _validator.validate(schedule);
    final next = schedule.recurrence.firstOnOrAfter(schedule.startAt);
    await _repository.update(
      next == null
          ? schedule.copyWith(clearNextOccurrence: true, isActive: false)
          : schedule.copyWith(nextOccurrenceAt: next, isActive: true),
    );
  }
}
