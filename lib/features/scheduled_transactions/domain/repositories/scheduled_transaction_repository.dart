import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';

abstract interface class ScheduledTransactionRepository {
  /// Active schedules first, by next occurrence.
  Future<List<ScheduledTransaction>> getAll();

  /// Returns null when no schedule has [id].
  Future<ScheduledTransaction?> getById(String id);

  /// Stores [ScheduledTransaction.nextOccurrenceAt] as given.
  Future<void> add(ScheduledTransaction schedule);

  Future<void> update(ScheduledTransaction schedule);

  /// Hard delete. Its posted transactions stay (unlinked from it) and its
  /// reminder is deleted.
  Future<void> delete(String id);

  /// Active schedules with an occurrence at or before [moment].
  Future<List<ScheduledTransaction>> getDue(DateTime moment);

  /// Posts the occurrence at [occurrence] (unless [post] is false) and moves
  /// the schedule on to [next], or finishes it when [next] is null, in one
  /// database transaction. Posted rows carry deterministic fingerprints and
  /// IDs, so an occurrence that already exists is skipped. Returns whether
  /// anything was posted.
  Future<bool> postOccurrence(ScheduledTransaction schedule, DateTime occurrence, {DateTime? next, bool post = true});
}
