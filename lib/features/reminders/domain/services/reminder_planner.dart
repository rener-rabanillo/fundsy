import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show Color;
import 'package:fundsy/core/domain/payment_schedule.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/goals/domain/entities/goal_contribution_schedule.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

/// The large icon of a notification: an `assets/icons/<icon>.svg` on [color],
/// or (with no [icon]) the transfer glyph.
final class NotificationArt {
  const NotificationArt({required this.icon, required this.color});

  const NotificationArt.transfer(this.color) : icon = null;

  final String? icon;
  final Color color;

  @override
  bool operator ==(Object other) => other is NotificationArt && other.icon == icon && other.color == color;

  @override
  int get hashCode => Object.hash(icon, color);
}

/// The words of reminder notifications, in the user's language (the app
/// fills it from its translations).
abstract interface class ReminderTexts {
  String get dailyTitle;
  String get dailyBody;
  String get transferTitle;
  String get scheduledTransactionTitle;
  String payBody(String accountName, String date);
  String payLiabilityBody(String date);
  String goalTitle(String goalName);
  String goalBody(String goalName, String date);

  /// A due date in a notification (e.g. `Dec. 31, 2026`).
  String formatDate(DateTime date);
}

/// One notification to show at [fireAt] for a reminder.
final class PlannedNotification {
  const PlannedNotification({
    required this.reminderId,
    required this.fireAt,
    required this.title,
    required this.body,
    this.payload,
    this.art,
  });

  final String reminderId;

  /// Local wall-clock time.
  final DateTime fireAt;
  final String title;
  final String body;

  /// The route opened when the notification is tapped; null opens the app.
  final String? payload;
  final NotificationArt? art;
}

/// The records reminders point to.
final class ReminderSources {
  const ReminderSources({
    required this.accounts,
    required this.goals,
    required this.scheduledTransactions,
    required this.categories,
  });

  final List<Account> accounts;
  final List<Goal> goals;
  final List<ScheduledTransaction> scheduledTransactions;
  final List<Category> categories;
}

/// Turns reminders into the notifications that fire in `(now, now + horizon]`.
///
/// Due dates:
/// - daily reminder: every day at its time;
/// - credit card: the statement day of each month (clamped to the month's
///   last day) plus the grace period;
/// - loan: each amortization due date, while the loan isn't paid off;
/// - liability: its due date, while it isn't paid off;
/// - goal: each contribution of a fixed goal that isn't funded yet, until the
///   goal is achieved or fully funded;
/// - scheduled transaction: each upcoming occurrence.
///
/// Closed accounts, schedules that use one (their occurrences aren't posted),
/// inactive schedules, disabled reminders and reminders whose
/// record is gone produce nothing.
abstract final class ReminderPlanner {
  static const Duration defaultHorizon = Duration(days: 7);

  static List<PlannedNotification> plan(
    List<Reminder> reminders,
    ReminderSources sources, {
    required DateTime now,
    required ReminderTexts texts,
    Duration horizon = defaultHorizon,
  }) {
    final until = now.add(horizon);
    final accounts = {for (final account in sources.accounts) account.id: account};
    final goals = {for (final goal in sources.goals) goal.id: goal};
    final schedules = {for (final schedule in sources.scheduledTransactions) schedule.id: schedule};
    final categories = {for (final category in sources.categories) category.id: category};

    final planned = <PlannedNotification>[];
    for (final reminder in reminders) {
      if (!reminder.isEnabled) continue;
      final timing = reminder.timing;
      // Due dates whose fire time can fall in the window.
      final windowStart = DateTime(now.year, now.month, now.day + timing.offsetDays - 1);
      final windowEnd = DateTime(until.year, until.month, until.day + timing.offsetDays + 1);
      bool inWindow(DateTime due) => !due.isBefore(windowStart) && !due.isAfter(windowEnd);

      void add(DateTime due, String title, String body, {String? payload, NotificationArt? art}) {
        final fireAt = timing.fireAtFor(due);
        if (!fireAt.isAfter(now) || fireAt.isAfter(until)) return;
        planned.add(
          PlannedNotification(
            reminderId: reminder.id,
            fireAt: fireAt,
            title: title,
            body: body,
            payload: payload,
            art: art,
          ),
        );
      }

      switch (reminder.type) {
        case ReminderType.dailyLog:
          for (var day = DateTime(now.year, now.month, now.day); !day.isAfter(until); day = _nextDay(day)) {
            add(day, texts.dailyTitle, texts.dailyBody);
          }
        case ReminderType.creditDue || ReminderType.loanDue || ReminderType.liabilityDue:
          final account = accounts[reminder.entityId];
          if (account == null || account.isClosed) continue;
          final art = NotificationArt(icon: account.icon, color: account.color);
          final payload = '/accounts/${account.id}';
          String body(DateTime due) => switch (account) {
            LiabilityAccount() => texts.payLiabilityBody(texts.formatDate(due)),
            _ => texts.payBody(account.name, texts.formatDate(due)),
          };
          for (final due in _accountDueDates(account, reminder.type, now).where(inWindow)) {
            add(due, account.name, body(due), payload: payload, art: art);
          }
        case ReminderType.goalFunding:
          final goal = goals[reminder.entityId];
          if (goal == null || goal.isAchieved || goal.isFullyFunded) continue;
          final schedule = GoalContributionSchedule.forGoal(goal);
          if (schedule == null) continue;
          for (final contribution in schedule.contributions) {
            if (contribution.isFunded || !inWindow(contribution.dueDate)) continue;
            add(
              contribution.dueDate,
              texts.goalTitle(goal.name),
              texts.goalBody(goal.name, texts.formatDate(contribution.dueDate)),
              payload: '/plan/goals/${goal.id}',
              art: NotificationArt(icon: goal.icon, color: goal.color),
            );
          }
        case ReminderType.scheduledTransaction:
          final schedule = schedules[reminder.entityId];
          final next = schedule?.nextOccurrenceAt;
          if (schedule == null || !schedule.isActive || next == null) continue;
          if ([schedule.sourceAccountId, schedule.destinationAccountId].any((id) => accounts[id]?.isClosed ?? false)) {
            continue;
          }
          final category = categories[schedule.categoryId];
          final transfer = schedule.type == TransactionType.transfer;
          final art = category != null
              ? NotificationArt(icon: category.icon, color: category.color)
              : (transfer && accounts[schedule.sourceAccountId] != null
                    ? NotificationArt.transfer(accounts[schedule.sourceAccountId]!.color)
                    : null);
          for (final occurrence in schedule.recurrence.between(next, windowEnd)) {
            if (!inWindow(occurrence)) continue;
            add(
              occurrence,
              category?.name ?? (transfer ? texts.transferTitle : texts.scheduledTransactionTitle),
              schedule.description,
              payload: '/scheduled-transactions/${schedule.id}',
              art: art,
            );
          }
      }
    }
    planned.sort((a, b) => a.fireAt.compareTo(b.fireAt));
    return planned;
  }

  static Iterable<DateTime> _accountDueDates(Account account, ReminderType type, DateTime today) sync* {
    switch ((account, type)) {
      case (CreditAccount card, ReminderType.creditDue):
        for (var month = -2; month <= 2; month++) {
          final statement = PaymentSchedule.clampedDate(today.year, today.month + month, card.statementDay);
          yield DateTime(statement.year, statement.month, statement.day + card.paymentGracePeriod);
        }
      case (LoanAccount loan, ReminderType.loanDue):
        if (!loan.balance.isNegative) return;
        yield* PaymentSchedule.dueDates(
          initialDate: loan.initialDate,
          cycle: loan.paymentCycle,
          count: PaymentSchedule.periodCount(loan.paymentCycle, loan.loanTermInMonths),
          semiMonthlyDays: loan.semiMonthlyDays,
        );
      case (LiabilityAccount liability, ReminderType.liabilityDue):
        final due = liability.dueDate;
        if (due != null && liability.balance.isNegative) yield due;
      default:
        return;
    }
  }

  static DateTime _nextDay(DateTime day) => DateTime(day.year, day.month, day.day + 1);
}

/// A due date for reminder text. English: "Dec. 31, 2026" (abbreviated months
/// take a period; full short names like "May" don't). Other languages use
/// their own medium date.
String formatReminderDate(DateTime date, [String locale = 'en']) {
  if (!locale.startsWith('en')) return DateFormat.yMMMd(locale).format(date);
  final month = DateFormat.MMMM(locale).format(date);
  final short = DateFormat.MMM(locale).format(date);
  return '${short == month ? short : '$short.'} ${date.day}, ${date.year}';
}
