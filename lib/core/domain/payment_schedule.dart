import 'package:fundsy/core/domain/frequency.dart';

/// Due-date math shared by loan payments and fixed-goal contributions. Both
/// use one of [Frequency.paymentCycles].
abstract final class PaymentSchedule {
  /// Periods per year for each payment cycle.
  static int periodsPerYear(Frequency cycle) => switch (cycle) {
    Frequency.weekly => 52,
    Frequency.biWeekly => 26,
    Frequency.semiMonthly => 24,
    Frequency.monthly => 12,
    _ => throw ArgumentError.value(cycle, 'cycle', 'Unsupported payment cycle'),
  };

  /// The number of periods over [termInMonths], rounded to the nearest whole
  /// period for weekly and bi-weekly cycles.
  static int periodCount(Frequency cycle, int termInMonths) {
    final perYear = periodsPerYear(cycle);
    return (termInMonths * perYear + 6) ~/ 12;
  }

  /// The [count] due dates after [initialDate].
  ///
  /// Weekly and bi-weekly dates fall every 7 or 14 days. Monthly dates fall on
  /// the initial date's day of the month (clamped to the month's last day).
  /// Semi-monthly dates fall on the two [semiMonthlyDays], starting with the
  /// first one after the initial date; day 31 means the last day of the month.
  static List<DateTime> dueDates({
    required DateTime initialDate,
    required Frequency cycle,
    required int count,
    SemiMonthlyDays? semiMonthlyDays,
  }) {
    final start = DateTime(initialDate.year, initialDate.month, initialDate.day);
    switch (cycle) {
      case Frequency.weekly || Frequency.biWeekly:
        final step = cycle == Frequency.weekly ? 7 : 14;
        return [for (var i = 1; i <= count; i++) DateTime(start.year, start.month, start.day + step * i)];
      case Frequency.monthly:
        return [for (var i = 1; i <= count; i++) clampedDate(start.year, start.month + i, start.day)];
      case Frequency.semiMonthly:
        final days = semiMonthlyDays ?? const SemiMonthlyDays(15, 31);
        final dates = <DateTime>[];
        for (var month = 0; dates.length < count; month++) {
          for (final day in [days.first, days.second]) {
            final date = clampedDate(start.year, start.month + month, day);
            if (date.isAfter(start) && dates.length < count) dates.add(date);
          }
        }
        return dates;
      default:
        throw ArgumentError.value(cycle, 'cycle', 'Unsupported payment cycle');
    }
  }

  /// [day] of the given month, or the month's last day when it is shorter.
  /// [month] may overflow past 12.
  static DateTime clampedDate(int year, int month, int day) {
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day > lastDay ? lastDay : day);
  }
}
