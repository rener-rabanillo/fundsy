import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';
import 'package:fundsy/app/background/automation_preferences.dart';
import 'package:fundsy/app/background/automation_runner.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/core/network/network_status.dart';
import 'package:fundsy/core/network/token_store.dart';
import 'package:fundsy/core/sync/sync_remote_datasource.dart';
import 'package:fundsy/core/settings/currency_settings.dart';
import 'package:fundsy/core/sync/sync_service.dart';
import 'package:fundsy/features/preferences/data/datasources/preferences_local_datasource.dart';
import 'package:fundsy/features/reminders/data/notifications/flutter_notification_gateway.dart';

/// Workmanager entry point. Runs in a separate isolate, so it builds
/// everything itself (no Riverpod container).
@pragma('vm:entry-point')
void backgroundAutomationDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      final gateway = await FlutterNotificationGateway.initialize();
      final preferences = AutomationPreferences(PreferencesLocalDatasource());
      final report = await AutomationRunner(
        database: AppDatabase.instance,
        currency: await CurrencySettings().getCurrency(),
        network: DeviceNetworkStatus(),
        notifications: gateway,
        // Its own client: this isolate has no Riverpod container. The tokens
        // are shared with the app through the keystore.
        remote: ApiSyncRemoteDatasource(ApiClient(const SecureTokenStore())),
        notificationsEnabled: preferences.notificationsEnabled,
        reminderTexts: preferences.reminderTexts,
        applyPreferences: preferences.applyPulled,
      ).run(sync: true);
      if (report.sync == SyncPushResult.offline) await BackgroundAutomation.syncWhenOnline();
      return true;
    } catch (error) {
      if (kDebugMode) debugPrint('Background automation failed: $error');
      // Let WorkManager retry with backoff.
      return false;
    }
    // The database is deliberately left open: sqflite shares one native
    // connection per file across every Flutter engine in the process, so
    // closing it here would also close it under the open app.
  });
}

/// Background automation while the app isn't running.
///
/// - Every 6 hours: post scheduled transactions and earned interest, top up
///   reminder notifications, and push unsynced changes.
/// - Once, when the network comes back after a push found the device offline
///   (a one-off task with a "connected" constraint, so WorkManager starts it
///   as soon as there is a connection instead of waiting for the next 6-hour
///   run).
abstract final class BackgroundAutomation {
  static const String periodicTask = 'com.squadcore.fundsy.automation';
  static const String syncTask = 'com.squadcore.fundsy.sync-when-online';
  static const Duration interval = Duration(hours: 6);

  /// Call once at startup (before `runApp`).
  static Future<void> register() async {
    await Workmanager().initialize(backgroundAutomationDispatcher);
    await Workmanager().registerPeriodicTask(
      periodicTask,
      periodicTask,
      frequency: interval,
      // Keep the existing schedule's timing across app launches.
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      constraints: Constraints(networkType: NetworkType.notRequired),
    );
  }

  /// Runs the automation once the device is online again.
  static Future<void> syncWhenOnline() => Workmanager().registerOneOffTask(
    syncTask,
    syncTask,
    existingWorkPolicy: ExistingWorkPolicy.keep,
    constraints: Constraints(networkType: NetworkType.connected),
  );
}
