import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/goals/domain/repositories/goal_repository.dart';
import 'package:fundsy/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:fundsy/features/reminders/domain/services/reminder_planner.dart';
import 'package:fundsy/features/scheduled_transactions/domain/repositories/scheduled_transaction_repository.dart';

/// The notifications every reminder should have scheduled in
/// `(now, now + horizon]`.
class PlanReminderNotifications {
  const PlanReminderNotifications(this._reminders, this._accounts, this._goals, this._schedules, this._categories);

  final ReminderRepository _reminders;
  final AccountRepository _accounts;
  final GoalRepository _goals;
  final ScheduledTransactionRepository _schedules;
  final CategoryRepository _categories;

  Future<List<PlannedNotification>> call(
    DateTime now, {
    required ReminderTexts texts,
    Duration horizon = ReminderPlanner.defaultHorizon,
  }) async {
    final reminders = await _reminders.getAll();
    if (reminders.isEmpty) return const [];
    final sources = ReminderSources(
      accounts: await _accounts.getAll(),
      goals: await _goals.getAll(),
      scheduledTransactions: await _schedules.getAll(),
      categories: await _categories.getAll(),
    );
    return ReminderPlanner.plan(reminders, sources, now: now, texts: texts, horizon: horizon);
  }
}
