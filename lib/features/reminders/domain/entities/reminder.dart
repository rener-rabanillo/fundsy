import 'package:fundsy/core/domain/local_time.dart';

enum ReminderType {
  /// Every day: record your expenses. Set in app settings, no entity.
  dailyLog('daily_log', 'Daily reminder'),

  /// A credit card's billing due date (statement day + grace period).
  creditDue('credit_due', 'Credit card due date'),
  liabilityDue('liability_due', 'Liability due date'),
  loanDue('loan_due', 'Loan payment due date'),

  /// A fixed goal's contribution due dates.
  goalFunding('goal_funding', 'Goal funding date'),
  scheduledTransaction('scheduled_transaction', 'Scheduled transaction');

  const ReminderType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static ReminderType fromDb(String value) => values.firstWhere(
    (type) => type.dbValue == value,
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown reminder type'),
  );
}

/// When to notify, relative to a due date: [offsetDays] before it (0 = on the
/// due date) at [time].
final class ReminderTiming {
  const ReminderTiming({required this.offsetDays, required this.time});

  static const int maxOffsetDays = 14;

  final int offsetDays;
  final LocalTime time;

  /// The fire time for an occurrence due on [dueDate]'s calendar day.
  DateTime fireAtFor(DateTime dueDate) => time.on(DateTime(dueDate.year, dueDate.month, dueDate.day - offsetDays));

  @override
  bool operator ==(Object other) => other is ReminderTiming && other.offsetDays == offsetDays && other.time == time;

  @override
  int get hashCode => Object.hash(offsetDays, time);
}

/// A reminder the user set (synced). [entityId] is the account, goal or
/// scheduled transaction it is about; null for [ReminderType.dailyLog].
final class Reminder {
  const Reminder({required this.id, required this.type, this.entityId, this.isEnabled = true, required this.timing});

  final String id;
  final ReminderType type;
  final String? entityId;
  final bool isEnabled;
  final ReminderTiming timing;
}
