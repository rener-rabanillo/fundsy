/// Recurrence periods shared by interest payouts, loan payments, goal
/// contributions and scheduled transactions. Each feature accepts only a
/// subset; use the sets below to validate.
enum Frequency {
  daily('daily', 'Daily'),
  weekly('weekly', 'Weekly'),
  biWeekly('bi_weekly', 'Bi-weekly'),
  semiMonthly('semi_monthly', 'Semi-monthly'),
  monthly('monthly', 'Monthly'),
  quarterly('quarterly', 'Quarterly'),
  semiAnnually('semi_annually', 'Semi-annually'),
  annually('annually', 'Annually');

  const Frequency(this.dbValue, this.label);

  final String dbValue;
  final String label;

  /// Allowed for earned-interest payouts.
  static const Set<Frequency> payoutCycles = {daily, monthly, quarterly, semiAnnually, annually};

  /// Allowed for loan payments and goal contributions.
  static const Set<Frequency> paymentCycles = {weekly, biWeekly, semiMonthly, monthly};

  /// Allowed for scheduled transactions.
  static const Set<Frequency> postingCycles = {
    daily,
    weekly,
    biWeekly,
    semiMonthly,
    monthly,
    quarterly,
    semiAnnually,
    annually,
  };

  static Frequency fromDb(String value) => values.firstWhere(
    (frequency) => frequency.dbValue == value,
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown frequency'),
  );
}

/// The two days of the month used by a [Frequency.semiMonthly] schedule.
final class SemiMonthlyDays {
  const SemiMonthlyDays(this.first, this.second);

  final int first;
  final int second;

  /// Both days are within 1–31 and [first] comes before [second].
  bool get isValid => first >= 1 && second <= 31 && first < second;

  @override
  bool operator ==(Object other) => other is SemiMonthlyDays && other.first == first && other.second == second;

  @override
  int get hashCode => Object.hash(first, second);
}
