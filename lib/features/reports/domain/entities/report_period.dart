/// The span a report covers, chosen with the W / M / Y selector.
enum ReportPeriod {
  week('W', '1 week'),
  month('M', '1 month'),
  year('Y', '1 year');

  const ReportPeriod(this.shortLabel, this.label);

  /// The letter on the selector button.
  final String shortLabel;
  final String label;
}

/// The calendar [period] that contains a day: the Sunday-to-Saturday week,
/// the month or the year. [start] is inclusive and [end] exclusive, both
/// local midnight.
final class ReportRange {
  const ReportRange._(this.period, this.start, this.end);

  factory ReportRange.containing(ReportPeriod period, DateTime day) {
    switch (period) {
      case ReportPeriod.week:
        // DateTime.weekday is 1 (Monday) to 7 (Sunday); weeks start on Sunday.
        final start = DateTime(day.year, day.month, day.day - day.weekday % DateTime.daysPerWeek);
        return ReportRange._(period, start, DateTime(start.year, start.month, start.day + DateTime.daysPerWeek));
      case ReportPeriod.month:
        return ReportRange._(period, DateTime(day.year, day.month), DateTime(day.year, day.month + 1));
      case ReportPeriod.year:
        return ReportRange._(period, DateTime(day.year), DateTime(day.year + 1));
    }
  }

  final ReportPeriod period;
  final DateTime start;
  final DateTime end;

  /// The chart's columns:
  /// - week: the seven days, Sunday to Saturday;
  /// - month: the calendar weeks (Sunday to Saturday), cut at the month's
  ///   first and last day, so the first and last can be shorter;
  /// - year: the twelve months.
  List<ReportBucket> get buckets => switch (period) {
    ReportPeriod.week => [
      for (var day = 0; day < DateTime.daysPerWeek; day++)
        ReportBucket(
          DateTime(start.year, start.month, start.day + day),
          DateTime(start.year, start.month, start.day + day + 1),
        ),
    ],
    ReportPeriod.month => _monthWeeks(),
    ReportPeriod.year => [
      for (var month = 1; month <= DateTime.monthsPerYear; month++)
        ReportBucket(DateTime(start.year, month), DateTime(start.year, month + 1)),
    ],
  };

  List<ReportBucket> _monthWeeks() {
    final weeks = <ReportBucket>[];
    var weekStart = start;
    while (weekStart.isBefore(end)) {
      // Up to and including the Saturday (weekday 6).
      final daysToSunday = DateTime.daysPerWeek - weekStart.weekday % DateTime.daysPerWeek;
      var weekEnd = DateTime(weekStart.year, weekStart.month, weekStart.day + daysToSunday);
      if (weekEnd.isAfter(end)) weekEnd = end;
      weeks.add(ReportBucket(weekStart, weekEnd));
      weekStart = weekEnd;
    }
    return weeks;
  }

  bool contains(DateTime moment) => !moment.isBefore(start) && moment.isBefore(end);
}

/// One chart column: [start] inclusive, [end] exclusive (local midnight).
final class ReportBucket {
  const ReportBucket(this.start, this.end);

  final DateTime start;
  final DateTime end;

  /// The column's last day.
  DateTime get lastDay => DateTime(end.year, end.month, end.day - 1);

  bool contains(DateTime moment) => !moment.isBefore(start) && moment.isBefore(end);

  @override
  bool operator ==(Object other) => other is ReportBucket && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'ReportBucket($start – $end)';
}
