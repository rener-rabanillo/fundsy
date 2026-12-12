import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/core/domain/payment_schedule.dart';

/// The occurrences of a schedule, as local date-times that all keep
/// [start]'s time of day.
///
/// - No [cycle]: [start] only (a one-time schedule).
/// - Daily, weekly, bi-weekly: every 1, 7 or 14 days from [start].
/// - Monthly, quarterly, semi-annually, annually: every 1, 3, 6 or 12 months
///   on [start]'s day of the month, clamped to the month's last day. Each
///   occurrence is computed from [start] (not from the previous one), so a
///   schedule starting on the 31st lands on Feb 28 and then on Mar 31.
/// - Semi-monthly: on both [semiMonthlyDays] of every month, starting with the
///   first of those days on or after [start]'s date. Day 31 means the last day
///   of the month, the same rule as loan payments and goal contributions
///   ([PaymentSchedule.clampedDate]).
///
/// Occurrences after [endDate] (a calendar day, inclusive) don't happen.
final class Recurrence {
  const Recurrence({required this.start, this.cycle, this.semiMonthlyDays, this.endDate});

  final DateTime start;
  final Frequency? cycle;

  /// Required when [cycle] is semi-monthly.
  final SemiMonthlyDays? semiMonthlyDays;
  final DateTime? endDate;

  /// The first occurrence at or after [moment], or null when there is none.
  DateTime? firstOnOrAfter(DateTime moment) => _from(moment).where((date) => !date.isBefore(moment)).firstOrNull;

  /// The first occurrence strictly after [moment], or null when there is none.
  DateTime? firstAfter(DateTime moment) => _from(moment).where((date) => date.isAfter(moment)).firstOrNull;

  /// Occurrences in `[from, to]`, in order.
  Iterable<DateTime> between(DateTime from, DateTime to) =>
      _from(from).skipWhile((date) => date.isBefore(from)).takeWhile((date) => !date.isAfter(to));

  /// The [index]-th step from [start] (0 is [start] itself) for every cycle
  /// except semi-monthly. Ignores [endDate].
  DateTime stepFromStart(int index) {
    final cycle = this.cycle;
    if (cycle == null) return start;
    if (_dayStep(cycle) case final days?) {
      return DateTime(start.year, start.month, start.day + days * index, start.hour, start.minute, start.second);
    }
    if (_monthStep(cycle) case final months?) {
      final date = PaymentSchedule.clampedDate(start.year, start.month + months * index, start.day);
      return DateTime(date.year, date.month, date.day, start.hour, start.minute, start.second);
    }
    throw ArgumentError.value(cycle, 'cycle', 'Semi-monthly occurrences have no fixed step');
  }

  /// Occurrences in order, starting at or a little before [moment] (never
  /// after it), so callers can filter cheaply even for old schedules.
  Iterable<DateTime> _from(DateTime moment) sync* {
    final cycle = this.cycle;
    final Iterable<DateTime> all;
    if (cycle == null) {
      all = [start];
    } else if (cycle == Frequency.semiMonthly) {
      all = _semiMonthlyFrom(moment);
    } else {
      final step = _dayStep(cycle) ?? _monthStep(cycle)!;
      final elapsed = _dayStep(cycle) != null ? _daysBetween(start, moment) : _monthsBetween(start, moment);
      final first = elapsed ~/ step - 1;
      all = _steps(first < 0 ? 0 : first);
    }
    for (final date in all) {
      if (_afterEnd(date)) return;
      yield date;
    }
  }

  Iterable<DateTime> _steps(int fromIndex) sync* {
    for (var index = fromIndex; ; index++) {
      yield stepFromStart(index);
    }
  }

  Iterable<DateTime> _semiMonthlyFrom(DateTime moment) sync* {
    final days = semiMonthlyDays;
    if (days == null || !days.isValid) {
      throw ArgumentError.value(days, 'semiMonthlyDays', 'A semi-monthly schedule needs two days');
    }
    final startDate = DateTime(start.year, start.month, start.day);
    final elapsed = _monthsBetween(start, moment) - 1;
    for (var month = elapsed < 0 ? 0 : elapsed; ; month++) {
      for (final day in [days.first, days.second]) {
        final date = PaymentSchedule.clampedDate(start.year, start.month + month, day);
        if (date.isBefore(startDate)) continue;
        yield DateTime(date.year, date.month, date.day, start.hour, start.minute, start.second);
      }
    }
  }

  bool _afterEnd(DateTime date) {
    final end = endDate;
    if (end == null) return false;
    return DateTime(date.year, date.month, date.day).isAfter(DateTime(end.year, end.month, end.day));
  }

  static int? _dayStep(Frequency cycle) => switch (cycle) {
    Frequency.daily => 1,
    Frequency.weekly => 7,
    Frequency.biWeekly => 14,
    _ => null,
  };

  static int? _monthStep(Frequency cycle) => switch (cycle) {
    Frequency.monthly => 1,
    Frequency.quarterly => 3,
    Frequency.semiAnnually => 6,
    Frequency.annually => 12,
    _ => null,
  };

  /// Calendar days from [from]'s date to [to]'s date (UTC dates, so daylight
  /// saving changes don't shift the count).
  static int _daysBetween(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  static int _monthsBetween(DateTime from, DateTime to) => (to.year - from.year) * 12 + to.month - from.month;
}
