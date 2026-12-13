import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:fundsy/features/reminders/data/notifications/local_notification_gateway.dart';
import 'package:fundsy/features/reminders/data/notifications/notification_art_renderer.dart';
import 'package:fundsy/features/reminders/domain/services/reminder_planner.dart';

/// [LocalNotificationGateway] over flutter_local_notifications. Reminders use
/// inexact alarms (no exact-alarm permission needed).
class FlutterNotificationGateway implements LocalNotificationGateway {
  FlutterNotificationGateway([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  static const String _channelId = 'reminders';
  static const String _channelName = 'Reminders';
  static const String _channelDescription = 'Due dates, goal funding, scheduled transactions and the daily reminder.';

  static bool _timeZoneReady = false;

  /// Sets up time zones and the plugin. Call once per isolate (the app and
  /// the background worker) before scheduling. [onTap] receives the payload
  /// of a tapped notification while the app is running.
  static Future<FlutterNotificationGateway> initialize({void Function(String? payload)? onTap}) async {
    if (!_timeZoneReady) {
      tz_data.initializeTimeZones();
      try {
        final zone = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(zone.identifier));
      } catch (_) {
        // Unknown zone name: keep UTC. Fire times shift, but nothing breaks.
      }
      _timeZoneReady = true;
    }
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      // The status-bar icon: the logo as a white silhouette (Android tints it).
      settings: const InitializationSettings(android: AndroidInitializationSettings('@drawable/ic_stat_fundsy')),
      onDidReceiveNotificationResponse: onTap == null ? null : (response) => onTap(response.payload),
    );
    return FlutterNotificationGateway(plugin);
  }

  /// The payload of the notification that launched the app, if one did.
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }

  /// Asks for the Android 13+ notification permission. Returns whether
  /// notifications are allowed.
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  @override
  Future<Set<int>> pendingIds() async => {
    for (final request in await _plugin.pendingNotificationRequests()) request.id,
  };

  @override
  Future<void> schedule(
    int id, {
    required DateTime fireAt,
    required String title,
    required String body,
    String? payload,
    NotificationArt? art,
  }) async {
    final largeIcon = art == null ? null : await NotificationArtRenderer.render(art);
    await _plugin.zonedSchedule(
      id: id,
      scheduledDate: tz.TZDateTime(tz.local, fireAt.year, fireAt.month, fireAt.day, fireAt.hour, fireAt.minute),
      title: title,
      body: body,
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          largeIcon: largeIcon == null ? null : ByteArrayAndroidBitmap(largeIcon),
        ),
      ),
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);
}
