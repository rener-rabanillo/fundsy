/// A wall-clock time of day (e.g. a reminder time), stored as `HH:MM`.
final class LocalTime implements Comparable<LocalTime> {
  LocalTime(this.hour, this.minute) {
    if (hour < 0 || hour > 23) throw ArgumentError.value(hour, 'hour', 'Must be between 0 and 23');
    if (minute < 0 || minute > 59) throw ArgumentError.value(minute, 'minute', 'Must be between 0 and 59');
  }

  /// Parses `HH:MM`.
  factory LocalTime.parse(String value) {
    final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(value);
    if (match == null) throw FormatException('Expected HH:MM', value);
    return LocalTime(int.parse(match.group(1)!), int.parse(match.group(2)!));
  }

  final int hour;
  final int minute;

  /// [date]'s calendar day at this time.
  DateTime on(DateTime date) => DateTime(date.year, date.month, date.day, hour, minute);

  @override
  int compareTo(LocalTime other) => hour != other.hour ? hour.compareTo(other.hour) : minute.compareTo(other.minute);

  @override
  bool operator ==(Object other) => other is LocalTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
