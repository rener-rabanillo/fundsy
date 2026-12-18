import 'dart:async';

import 'package:fundsy/core/providers/api_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_preferences.dart';
import 'package:fundsy/app/background/automation_runner.dart';
import 'package:fundsy/app/background/background_automation.dart';
import 'package:fundsy/core/network/connection_monitor.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/core/sync/outbox_queue.dart';
import 'package:fundsy/core/sync/sync_service.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/preferences/data/datasources/preferences_local_datasource.dart';
import 'package:fundsy/features/preferences/presentation/providers/preferences_providers.dart';
import 'package:fundsy/features/reminders/presentation/providers/reminder_providers.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/providers/scheduled_transaction_providers.dart';

/// The latest foreground automation run and upload.
final class AutomationState {
  const AutomationState({this.isRunning = false, this.lastRunAt, this.lastReport, this.lastSync});

  final bool isRunning;
  final DateTime? lastRunAt;

  /// The local steps of the last run (its `sync` is always null).
  final AutomationReport? lastReport;

  /// The result of the last sync attempt, or null before the first.
  final SyncPushResult? lastSync;

  AutomationState copyWith({
    bool? isRunning,
    DateTime? lastRunAt,
    AutomationReport? lastReport,
    SyncPushResult? lastSync,
  }) => AutomationState(
    isRunning: isRunning ?? this.isRunning,
    lastRunAt: lastRunAt ?? this.lastRunAt,
    lastReport: lastReport ?? this.lastReport,
    lastSync: lastSync ?? this.lastSync,
  );
}

/// Runs the automations while the app is in the foreground:
/// - when the app launches and every time it returns to the foreground;
/// - every 15 minutes while it stays open;
/// - when [ConnectionMonitor] finds the device back online (to sync);
/// - after data changes ([trigger], called by the screens' invalidation
///   helpers after every form submission, delete or refresh).
///
/// Each run does the local steps first (scheduled transactions, interest,
/// reminders), then syncs in the background (push, then pull), skipping it at
/// once when the monitor says the device is offline. Downloaded changes
/// reload the screens that show them. Pull-to-refresh ([runNow]) waits only
/// for the local steps, and at most [refreshTimeout].
///
/// Triggers within a short window are coalesced into one run, and a trigger
/// during a run queues exactly one follow-up run. In the background,
/// Workmanager runs the same [AutomationRunner] every 6 hours.
class AutomationController extends Notifier<AutomationState> {
  static const Duration interval = Duration(minutes: 15);
  static const Duration refreshTimeout = Duration(seconds: 8);
  static const Duration _debounce = Duration(milliseconds: 400);

  Timer? _periodic;
  Timer? _pending;
  AppLifecycleListener? _lifecycle;
  bool _running = false;
  bool _rerun = false;
  bool _pushing = false;

  @override
  AutomationState build() {
    _lifecycle = AppLifecycleListener(
      onResume: () {
        // The background task may have written while the app was away, and
        // its writes aren't on this isolate's change feed: reload what's shown.
        ref.read(appDatabaseProvider).reportExternalChanges();
        trigger();
        _startTimer();
      },
      onPause: () => _periodic?.cancel(),
    );
    // Back online: upload what was saved while offline.
    ref.listen(connectionMonitorProvider, (previous, next) {
      if (next == ConnectionStatus.online && previous == ConnectionStatus.offline) unawaited(_push());
    });
    _startTimer();
    ref.onDispose(() {
      _periodic?.cancel();
      _pending?.cancel();
      _lifecycle?.dispose();
    });
    // The launch run.
    Future.microtask(trigger);
    return const AutomationState();
  }

  void _startTimer() {
    _periodic?.cancel();
    _periodic = Timer.periodic(interval, (_) => trigger());
  }

  /// Requests a run soon. Cheap to call often.
  void trigger() {
    _pending?.cancel();
    _pending = Timer(_debounce, _run);
  }

  /// Runs the local steps now and completes when they are done, or after
  /// [refreshTimeout] at the latest (the run carries on), so a pull-to-refresh
  /// spinner never hangs.
  Future<void> runNow() async {
    _pending?.cancel();
    try {
      await _run().timeout(refreshTimeout);
    } on TimeoutException {
      // Still running; its results refresh the screens when it finishes.
    }
  }

  Future<AutomationRunner> _runner() async => AutomationRunner(
    database: ref.read(appDatabaseProvider),
    currency: await ref.read(currencyProvider.future),
    network: MonitoredNetworkStatus(ref.read(connectionMonitorProvider.notifier), ref.read(networkStatusProvider)),
    notifications: ref.read(notificationGatewayProvider),
    remote: ref.read(syncRemoteDatasourceProvider),
    notificationsEnabled: _preferences.notificationsEnabled,
    reminderTexts: _preferences.reminderTexts,
    applyPreferences: _preferences.applyPulled,
  );

  static final _preferences = AutomationPreferences(PreferencesLocalDatasource());

  Future<void> _run() async {
    if (_running) {
      _rerun = true;
      return;
    }
    _running = true;
    state = state.copyWith(isRunning: true);
    try {
      final runner = await _runner();
      final report = await runner.run(sync: false);
      if (!ref.mounted) return;
      _refresh(report);
      state = AutomationState(lastRunAt: DateTime.now(), lastReport: report, lastSync: state.lastSync);
      unawaited(_push(runner));
    } catch (_) {
      if (ref.mounted) state = state.copyWith(isRunning: false);
    } finally {
      _running = false;
      if (_rerun && ref.mounted) {
        _rerun = false;
        trigger();
      }
    }
  }

  /// Uploads the outbox now and waits for it (after any run in progress), for
  /// a log out that erases the device. Returns how many changes are still
  /// waiting to be uploaded: 0 when everything reached the server.
  Future<int> uploadNow() async {
    try {
      await (await _runner()).push();
    } catch (_) {
      // Counted below: what failed is still in the outbox.
    }
    return OutboxQueue(ref.read(appDatabaseProvider)).countUnsent();
  }

  /// Syncs without blocking anything. Returns at once when the device is
  /// known to be offline.
  Future<void> _push([AutomationRunner? runner]) async {
    if (_pushing) return;
    _pushing = true;
    try {
      final report = await (runner ?? await _runner()).push();
      if (!ref.mounted) return;
      state = state.copyWith(lastSync: report.status);
      _refreshSynced(report.entityTypes);
      _seedAfterFirstDownload(report.status);
      if (report.status == SyncPushResult.offline) {
        // Let WorkManager push as soon as there is a connection, even if the
        // app is closed by then.
        unawaited(BackgroundAutomation.syncWhenOnline().catchError((_) {}));
      }
    } catch (_) {
      // Kept in the outbox; the next run retries.
    } finally {
      _pushing = false;
    }
  }

  /// Applies pulled preferences (SharedPreferences, which the database's
  /// change feed doesn't cover). Pulled records and settled conflicts reload
  /// their screens by themselves (`reloadOnChanges`).
  void _refreshSynced(Set<String> types) {
    if (types.contains('preferences')) unawaited(ref.read(preferencesProvider.notifier).reload());
  }

  /// On a phone that hadn't downloaded the user's data yet, the default
  /// categories wait for it (`SeedDefaultCategories`): run them again once a
  /// sync reached the server (also when an earlier background sync did the
  /// download).
  void _seedAfterFirstDownload(SyncPushResult status) {
    if (status != SyncPushResult.pushed && status != SyncPushResult.upToDate) return;
    if (ref.read(defaultCategoriesProvider).value ?? false) ref.invalidate(defaultCategoriesProvider);
  }

  /// The upcoming list depends on the clock as well as the data (what's due
  /// next moves on with time), so it's refreshed after every run even when
  /// nothing was written. Writes the run made reload their screens by
  /// themselves (`reloadOnChanges`).
  void _refresh(AutomationReport report) {
    ref
      ..invalidate(upcomingTransactionsProvider)
      ..invalidate(upcomingTransactionProvider);
  }
}

final automationControllerProvider = NotifierProvider<AutomationController, AutomationState>(AutomationController.new);

/// Asks the automation controller for a run after a write. Safe to call from
/// any screen; runs are coalesced.
void requestAutomationRun(WidgetRef ref) => ref.read(automationControllerProvider.notifier).trigger();
