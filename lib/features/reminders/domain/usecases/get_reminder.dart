import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/features/reminders/domain/repositories/reminder_repository.dart';

class GetReminder {
  const GetReminder(this._repository);

  final ReminderRepository _repository;

  Future<Reminder?> call(ReminderType type, String? entityId) => _repository.getFor(type, entityId);
}
