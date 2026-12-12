import 'package:fundsy/features/scheduled_transactions/domain/repositories/scheduled_transaction_repository.dart';

/// Posts every occurrence that is due by [now], oldest first, including ones
/// missed while the app wasn't running. Returns how many were posted.
///
/// Safe to run repeatedly and from several places at once (the foreground
/// timer and the background worker): each occurrence has a deterministic
/// fingerprint and ID, so it is posted at most once, on any device.
class PostDueScheduledTransactions {
  const PostDueScheduledTransactions(this._repository);

  final ScheduledTransactionRepository _repository;

  /// Guards against a runaway catch-up (e.g. a daily schedule far in the past).
  static const int maxOccurrencesPerSchedule = 1000;

  Future<int> call(DateTime now) async {
    var posted = 0;
    for (final schedule in await _repository.getDue(now)) {
      final recurrence = schedule.recurrence;
      DateTime? occurrence = schedule.nextOccurrenceAt;
      for (var count = 0; occurrence != null && !occurrence.isAfter(now); count++) {
        if (count >= maxOccurrencesPerSchedule) break;
        final next = recurrence.firstAfter(occurrence);
        if (await _repository.postOccurrence(schedule, occurrence, next: next)) posted++;
        occurrence = next;
      }
    }
    return posted;
  }
}
