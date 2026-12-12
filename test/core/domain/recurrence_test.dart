import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/core/domain/recurrence.dart';

void main() {
  List<DateTime> first(Recurrence recurrence, int count, {DateTime? from}) =>
      recurrence.between(from ?? recurrence.start, DateTime(2100)).take(count).toList();

  test('a one-time schedule occurs once, at its start', () {
    final start = DateTime(2026, 12, 20, 9, 30);
    final once = Recurrence(start: start);
    expect(once.firstOnOrAfter(DateTime(2026, 12, 1)), start);
    expect(once.firstOnOrAfter(start), start);
    expect(once.firstAfter(start), isNull);
  });

  test('monthly dates come from the start, clamped to short months', () {
    final monthly = Recurrence(start: DateTime(2026, 1, 31, 10), cycle: Frequency.monthly);
    expect(first(monthly, 4), [
      DateTime(2026, 1, 31, 10),
      DateTime(2026, 2, 28, 10),
      DateTime(2026, 3, 31, 10),
      DateTime(2026, 4, 30, 10),
    ]);
  });

  test('quarterly, semi-annual and annual steps', () {
    expect(first(Recurrence(start: DateTime(2026, 11, 30), cycle: Frequency.quarterly), 3), [
      DateTime(2026, 11, 30),
      DateTime(2027, 2, 28),
      DateTime(2027, 5, 30),
    ]);
    expect(first(Recurrence(start: DateTime(2026, 8, 31), cycle: Frequency.semiAnnually), 2), [
      DateTime(2026, 8, 31),
      DateTime(2027, 2, 28),
    ]);
    expect(first(Recurrence(start: DateTime(2028, 2, 29), cycle: Frequency.annually), 2), [
      DateTime(2028, 2, 29),
      DateTime(2029, 2, 28),
    ]);
  });

  test('weekly and bi-weekly keep the time of day', () {
    final weekly = Recurrence(start: DateTime(2026, 12, 1, 7, 15), cycle: Frequency.weekly);
    expect(first(weekly, 3), [
      DateTime(2026, 12, 1, 7, 15),
      DateTime(2026, 12, 8, 7, 15),
      DateTime(2026, 12, 15, 7, 15),
    ]);
    final biWeekly = Recurrence(start: DateTime(2026, 12, 25), cycle: Frequency.biWeekly);
    expect(first(biWeekly, 2), [DateTime(2026, 12, 25), DateTime(2027, 1, 8)]);
  });

  test('semi-monthly starts at the first chosen day on or after the start; 31 means the last day', () {
    final recurrence = Recurrence(
      start: DateTime(2026, 12, 10, 14, 30),
      cycle: Frequency.semiMonthly,
      semiMonthlyDays: const SemiMonthlyDays(15, 31),
    );
    expect(first(recurrence, 6), [
      DateTime(2026, 12, 15, 14, 30),
      DateTime(2026, 12, 31, 14, 30),
      DateTime(2027, 1, 15, 14, 30),
      DateTime(2027, 1, 31, 14, 30),
      DateTime(2027, 2, 15, 14, 30),
      DateTime(2027, 2, 28, 14, 30),
    ]);

    final onADay = Recurrence(
      start: DateTime(2026, 12, 15, 8),
      cycle: Frequency.semiMonthly,
      semiMonthlyDays: const SemiMonthlyDays(1, 15),
    );
    expect(first(onADay, 3), [DateTime(2026, 12, 15, 8), DateTime(2027, 1, 1, 8), DateTime(2027, 1, 15, 8)]);
  });

  test('semi-monthly without days is rejected', () {
    final recurrence = Recurrence(start: DateTime(2026, 12, 1), cycle: Frequency.semiMonthly);
    expect(() => recurrence.firstOnOrAfter(DateTime(2026, 12, 1)), throwsArgumentError);
  });

  test('firstAfter and firstOnOrAfter jump straight to old schedules’ next date', () {
    final daily = Recurrence(start: DateTime(2020, 1, 1, 8), cycle: Frequency.daily);
    expect(daily.firstAfter(DateTime(2026, 12, 10, 9)), DateTime(2026, 12, 11, 8));
    expect(daily.firstOnOrAfter(DateTime(2026, 12, 10, 8)), DateTime(2026, 12, 10, 8));
    expect(daily.firstAfter(DateTime(2026, 12, 10, 8)), DateTime(2026, 12, 11, 8));

    final monthly = Recurrence(start: DateTime(2020, 3, 31), cycle: Frequency.monthly);
    expect(monthly.firstAfter(DateTime(2026, 2, 1)), DateTime(2026, 2, 28));
  });

  test('nothing occurs after the end date (inclusive)', () {
    final recurrence = Recurrence(
      start: DateTime(2026, 12, 1, 9),
      cycle: Frequency.weekly,
      endDate: DateTime(2026, 12, 15),
    );
    expect(recurrence.between(DateTime(2026, 12, 1), DateTime(2027, 12, 1)).toList(), [
      DateTime(2026, 12, 1, 9),
      DateTime(2026, 12, 8, 9),
      DateTime(2026, 12, 15, 9),
    ]);
    expect(recurrence.firstAfter(DateTime(2026, 12, 15, 9)), isNull);
  });
}
