import 'package:fundsy/core/domain/frequency.dart';

abstract final class ScheduleValidator {
  /// Checks [frequency] against [allowed] and requires [semiMonthlyDays]
  /// exactly when the frequency is semi-monthly. Throws [ArgumentError].
  static void validate(
    Frequency frequency,
    SemiMonthlyDays? semiMonthlyDays, {
    required Set<Frequency> allowed,
    required String name,
  }) {
    if (!allowed.contains(frequency)) {
      throw ArgumentError.value(frequency, name, 'Unsupported cycle');
    }
    if (frequency == Frequency.semiMonthly) {
      if (semiMonthlyDays == null || !semiMonthlyDays.isValid) {
        throw ArgumentError.value(
          semiMonthlyDays,
          'semiMonthlyDays',
          'Pick two different days between 1 and 31, in order.',
        );
      }
    } else if (semiMonthlyDays != null) {
      throw ArgumentError.value(semiMonthlyDays, 'semiMonthlyDays', 'Only used with a semi-monthly cycle.');
    }
  }
}
