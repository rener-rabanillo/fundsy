import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';

/// Money that came in and went out on one day.
final class DayActivity {
  const DayActivity({required this.inflow, required this.outflow});

  final Money inflow;
  final Money outflow;

  bool get hasInflow => inflow.isPositive;
  bool get hasOutflow => outflow.isPositive;
}

/// A month's inflows and outflows, per day of the month. Days without any
/// activity have no entry in [days].
final class MonthActivity {
  const MonthActivity({required this.month, required this.days, required this.totalInflow, required this.totalOutflow});

  final YearMonth month;

  /// Keyed by day of the month (1–31).
  final Map<int, DayActivity> days;
  final Money totalInflow;
  final Money totalOutflow;
}
