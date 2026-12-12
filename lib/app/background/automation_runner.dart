import 'package:flutter/foundation.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/app/background/automation_preferences.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/network/network_status.dart';
import 'package:fundsy/core/sync/outbox_queue.dart';
import 'package:fundsy/core/sync/sync_remote_datasource.dart';
import 'package:fundsy/core/sync/sync_service.dart';
import 'package:fundsy/core/sync/sync_store.dart';
import 'package:fundsy/features/accounts/data/datasources/account_local_datasource.dart';
import 'package:fundsy/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:fundsy/features/accounts/domain/usecases/post_earned_interest.dart';
import 'package:fundsy/features/categories/data/datasources/category_local_datasource.dart';
import 'package:fundsy/features/categories/data/repositories/category_repository_impl.dart';
import 'package:fundsy/features/goals/data/datasources/goal_local_datasource.dart';
import 'package:fundsy/features/goals/data/repositories/goal_repository_impl.dart';
import 'package:fundsy/features/reminders/data/datasources/reminder_local_datasource.dart';
import 'package:fundsy/features/reminders/data/datasources/scheduled_notification_local_datasource.dart';
import 'package:fundsy/features/reminders/data/notifications/local_notification_gateway.dart';
import 'package:fundsy/features/reminders/data/notifications/notification_scheduler.dart';
import 'package:fundsy/features/reminders/data/repositories/reminder_repository_impl.dart';
import 'package:fundsy/features/reminders/domain/services/reminder_planner.dart';
import 'package:fundsy/features/reminders/domain/usecases/plan_reminder_notifications.dart';
import 'package:fundsy/features/scheduled_transactions/data/datasources/scheduled_transaction_local_datasource.dart';
import 'package:fundsy/features/scheduled_transactions/data/repositories/scheduled_transaction_repository_impl.dart';
import 'package:fundsy/features/scheduled_transactions/domain/usecases/post_due_scheduled_transactions.dart';
import 'package:fundsy/features/transactions/data/datasources/transaction_local_datasource.dart';
import 'package:fundsy/features/transactions/data/repositories/transaction_repository_impl.dart';

/// What one automation run did.
final class AutomationReport {
  const AutomationReport({
    this.scheduledPosted = 0,
    this.interestPosted = 0,
    this.syncReport,
    this.errors = const [],
  });

  final int scheduledPosted;
  final int interestPosted;

  /// Null when syncing was skipped (or failed).
  final SyncReport? syncReport;

  SyncPushResult? get sync => syncReport?.status;

  /// Steps that failed (each step runs even if an earlier one failed).
  final List<Object> errors;

  /// Whether transactions were posted (balances, lists and the Plan changed).
  bool get postedTransactions => scheduledPosted + interestPosted > 0;
}

/// Runs every automation once, in order:
/// 1. post due scheduled and recurring transactions;
/// 2. post earned interest (after step 1, so scheduled deposits earn it);
/// 3. reconcile reminder notifications with the OS (and record delivered
///    ones in the inbox); with notifications turned off in the preferences,
///    every scheduled one is cancelled instead;
/// 4. sync when the device can reach the internet: push the outbox, settle
///    conflicts, pull the server's changes (and apply pulled preferences).
///
/// The same runner serves the foreground app and the Workmanager background
/// task, so both behave identically. Every step is idempotent: running it
/// twice, or from both isolates at once, never duplicates anything.
class AutomationRunner {
  AutomationRunner({
    required this._database,
    required this._currency,
    required this._network,
    this._notifications,
    this._remote = const UnconfiguredSyncRemoteDatasource(),
    Future<bool> Function()? notificationsEnabled,
    Future<ReminderTexts> Function()? reminderTexts,
    this._applyPreferences,
  }) : _notificationsEnabled = notificationsEnabled ?? _alwaysEnabled,
       _reminderTexts = reminderTexts ?? _englishTexts;

  final AppDatabase _database;
  final Currency _currency;
  final NetworkStatus _network;
  final LocalNotificationGateway? _notifications;
  final SyncRemoteDatasource _remote;
  final Future<bool> Function() _notificationsEnabled;
  final Future<ReminderTexts> Function() _reminderTexts;

  /// Saves pulled preferences; null leaves them alone.
  final Future<bool> Function(Map<String, Object?> record)? _applyPreferences;

  static Future<bool> _alwaysEnabled() async => true;

  static Future<ReminderTexts> _englishTexts() => reminderTextsFor('en');

  /// Runs in this isolate are serialized.
  static Future<void> _queue = Future.value();

  Future<AutomationReport> run({DateTime? now, bool sync = true}) =>
      _serialized(() => _run(now ?? DateTime.now(), sync));

  /// Only step 4: syncs when the device is online. The foreground runs it
  /// after [run] (with `sync: false`) so the local steps, which
  /// pull-to-refresh waits for, never wait on the network.
  Future<SyncReport> push() => _serialized(_sync);

  Future<SyncReport> _sync() async {
    final report = await SyncService(
      OutboxQueue(_database),
      _network,
      _remote,
      store: SyncStore(_database),
    ).sync();
    final preferences = report.preferences;
    final apply = _applyPreferences;
    if (preferences == null || apply == null) return report;
    final changed = await apply(preferences);
    return changed
        ? SyncReport(report.status, entityTypes: {...report.entityTypes, 'preferences'})
        : report;
  }

  static Future<T> _serialized<T>(Future<T> Function() body) {
    final result = _queue.then((_) => body());
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<AutomationReport> _run(DateTime now, bool sync) async {
    final accounts = AccountRepositoryImpl(AccountLocalDatasource(_database), _currency);
    final transactions = TransactionRepositoryImpl(TransactionLocalDatasource(_database), _currency);
    final schedules = ScheduledTransactionRepositoryImpl(ScheduledTransactionLocalDatasource(_database), _currency);
    final errors = <Object>[];

    Future<T?> step<T>(String name, Future<T> Function() body) async {
      try {
        return await body();
      } catch (error, stackTrace) {
        errors.add(error);
        if (kDebugMode) debugPrint('Automation step "$name" failed: $error\n$stackTrace');
        return null;
      }
    }

    final scheduledPosted = await step('scheduled', () => PostDueScheduledTransactions(schedules)(now)) ?? 0;
    final interestPosted =
        await step('interest', () => PostEarnedInterest(accounts, transactions, _currency)(now)) ?? 0;

    final gateway = _notifications;
    if (gateway != null) {
      await step('notifications', () async {
        final enabled = await _notificationsEnabled();
        final planned = !enabled
            ? const <PlannedNotification>[]
            : await PlanReminderNotifications(
                ReminderRepositoryImpl(ReminderLocalDatasource(_database)),
                accounts,
                GoalRepositoryImpl(GoalLocalDatasource(_database), _currency),
                schedules,
                CategoryRepositoryImpl(CategoryLocalDatasource(_database)),
              )(now, texts: await _reminderTexts());
        await NotificationScheduler(ScheduledNotificationLocalDatasource(_database), gateway).reconcile(planned, now);
      });
    }

    final synced = sync ? await step('sync', _sync) : null;

    return AutomationReport(
      scheduledPosted: scheduledPosted,
      interestPosted: interestPosted,
      syncReport: synced,
      errors: List.unmodifiable(errors),
    );
  }
}
