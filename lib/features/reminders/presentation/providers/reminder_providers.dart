import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/reminders/data/datasources/reminder_local_datasource.dart';
import 'package:fundsy/features/reminders/data/notifications/flutter_notification_gateway.dart';
import 'package:fundsy/features/reminders/data/repositories/reminder_repository_impl.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:fundsy/features/reminders/domain/usecases/get_reminder.dart';
import 'package:fundsy/features/reminders/domain/usecases/set_reminder.dart';
import 'package:fundsy/core/providers/local_data.dart';

/// The OS notification gateway, set up in `main` (null in tests and before
/// it is ready, in which case notifications are skipped).
final notificationGatewayProvider = Provider<FlutterNotificationGateway?>((ref) => null);

final reminderRepositoryProvider = Provider<ReminderRepository>(
  (ref) => ReminderRepositoryImpl(ReminderLocalDatasource(ref.watch(appDatabaseProvider))),
);

/// The reminder of a type for a record (null record = the daily reminder).
final reminderProvider = FutureProvider.autoDispose.family<Reminder?, (ReminderType, String?)>((ref, key) {
  reloadOnChanges(ref, LocalTables.reminders);
  return GetReminder(ref.watch(reminderRepositoryProvider))(key.$1, key.$2);
});

final setReminderProvider = Provider<SetReminder>((ref) => SetReminder(ref.watch(reminderRepositoryProvider)));
