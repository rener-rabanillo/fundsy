/// A calendar month (e.g. a budget month), stored as `YYYY-MM`.
final class YearMonth implements Comparable<YearMonth> {
  YearMonth(this.year, this.month) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Must be between 1 and 12');
    }
    if (year < 1 || year > 9999) {
      throw ArgumentError.value(year, 'year', 'Must be between 1 and 9999');
    }
  }

  factory YearMonth.fromDateTime(DateTime dateTime) => YearMonth(dateTime.year, dateTime.month);

  /// Parses `YYYY-MM`.
  factory YearMonth.parse(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(value);
    if (match == null) {
      throw FormatException('Expected YYYY-MM', value);
    }
    return YearMonth(int.parse(match.group(1)!), int.parse(match.group(2)!));
  }

  final int year;
  final int month;

  YearMonth get next => month == 12 ? YearMonth(year + 1, 1) : YearMonth(year, month + 1);
  YearMonth get previous => month == 1 ? YearMonth(year - 1, 12) : YearMonth(year, month - 1);

  @override
  int compareTo(YearMonth other) => year != other.year ? year.compareTo(other.year) : month.compareTo(other.month);

  @override
  bool operator ==(Object other) => other is YearMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';
}
