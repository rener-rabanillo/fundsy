import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/year_month.dart';

void main() {
  test('formats and parses YYYY-MM', () {
    expect(YearMonth(2026, 3).toString(), '2026-03');
    expect(YearMonth.parse('2026-12'), YearMonth(2026, 12));
  });

  test('next and previous roll over the year', () {
    expect(YearMonth(2026, 12).next, YearMonth(2027, 1));
    expect(YearMonth(2026, 1).previous, YearMonth(2025, 12));
  });

  test('rejects invalid values', () {
    expect(() => YearMonth(2026, 13), throwsArgumentError);
    expect(() => YearMonth.parse('2026-3'), throwsFormatException);
  });

  test('orders chronologically', () {
    final months = [YearMonth(2026, 2), YearMonth(2025, 12), YearMonth(2026, 1)]..sort();
    expect(months.map((m) => m.toString()), ['2025-12', '2026-01', '2026-02']);
  });
}
