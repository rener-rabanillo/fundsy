import 'package:money2/money2.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';

/// What was received and spent in one chart column.
final class IncomeExpenseBucket {
  const IncomeExpenseBucket({required this.bucket, required this.received, required this.spent});

  final ReportBucket bucket;

  /// Income-categorized credits minus debits (negative when refunds of
  /// income exceed it).
  final Money received;

  /// Expense-categorized debits minus credits (refunds), like budget spent.
  final Money spent;
}

/// Incomes vs Expenses for one week, month or year, column by column.
final class IncomeExpenseReport {
  const IncomeExpenseReport({
    required this.range,
    required this.buckets,
    required this.totalReceived,
    required this.totalSpent,
  });

  final ReportRange range;
  final List<IncomeExpenseBucket> buckets;
  final Money totalReceived;
  final Money totalSpent;

  bool get isEmpty => buckets.every((bucket) => bucket.received.isZero && bucket.spent.isZero);
}
