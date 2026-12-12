import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';

void main() {
  group('ReportRange.containing', () {
    test('a week runs Sunday to Saturday around the day', () {
      final range = ReportRange.containing(ReportPeriod.week, DateTime(2026, 12, 11, 15, 30)); // a Friday
      expect(range.start, DateTime(2026, 12, 6));
      expect(range.end, DateTime(2026, 12, 13));
      expect(range.buckets.map((bucket) => bucket.start.weekday), [7, 1, 2, 3, 4, 5, 6]);
      expect(range.buckets.first, ReportBucket(DateTime(2026, 12, 6), DateTime(2026, 12, 7)));
    });

    test('a Sunday starts its own week', () {
      final range = ReportRange.containing(ReportPeriod.week, DateTime(2026, 12, 6));
      expect(range.start, DateTime(2026, 12, 6));
    });

    test('a week can cross into the next year', () {
      final range = ReportRange.containing(ReportPeriod.week, DateTime(2026, 12, 31));
      expect(range.start, DateTime(2026, 12, 27));
      expect(range.end, DateTime(2027, 1, 3));
      expect(range.buckets.last.start, DateTime(2027, 1, 2));
    });

    test('a month is split into Sunday-to-Saturday weeks cut at its edges', () {
      // December 2026 starts on a Tuesday.
      final range = ReportRange.containing(ReportPeriod.month, DateTime(2026, 12, 11));
      expect(range.start, DateTime(2026, 12));
      expect(range.end, DateTime(2027));
      expect(
        [for (final bucket in range.buckets) (bucket.start.day, bucket.lastDay.day)],
        [(1, 5), (6, 12), (13, 19), (20, 26), (27, 31)],
      );
    });

    test('a month starting on Sunday has full first week; a one-day last week is kept', () {
      // February 2026 starts on a Sunday and has 28 days: four full weeks.
      expect(
        [
          for (final bucket in ReportRange.containing(ReportPeriod.month, DateTime(2026, 2, 3)).buckets)
            bucket.start.day,
        ],
        [1, 8, 15, 22],
      );
      // May 2027 ends on Monday the 31st (the 30th is a Sunday).
      final may = ReportRange.containing(ReportPeriod.month, DateTime(2027, 5, 1)).buckets;
      expect((may.last.start.day, may.last.lastDay.day), (30, 31));
      expect((may.first.start.day, may.first.lastDay.day), (1, 1)); // Saturday the 1st
    });

    test('a year has twelve monthly columns', () {
      final range = ReportRange.containing(ReportPeriod.year, DateTime(2026, 7, 4));
      expect(range.start, DateTime(2026));
      expect(range.end, DateTime(2027));
      expect(range.buckets, hasLength(12));
      expect(range.buckets.last, ReportBucket(DateTime(2026, 12), DateTime(2027)));
    });
  });
}
