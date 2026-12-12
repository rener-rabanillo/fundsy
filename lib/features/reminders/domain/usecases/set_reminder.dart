import 'package:fundsy/core/domain/id_generator.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/features/reminders/domain/repositories/reminder_repository.dart';

/// Sets (or, with a null [timing], removes) the reminder of [type] for
/// [entityId]. The daily reminder has no entity and is always on the day
/// itself.
class SetReminder {
  const SetReminder(this._repository);

  final ReminderRepository _repository;

  Future<void> call(ReminderType type, String? entityId, ReminderTiming? timing) async {
    if ((type == ReminderType.dailyLog) != (entityId == null)) {
      throw ArgumentError.value(entityId, 'entityId', 'Only the daily reminder has no record.');
    }
    if (timing == null) return _repository.deleteFor(type, entityId);
    if (timing.offsetDays < 0 || timing.offsetDays > ReminderTiming.maxOffsetDays) {
      throw ArgumentError.value(timing.offsetDays, 'offsetDays', 'Pick 0 to ${ReminderTiming.maxOffsetDays} days.');
    }
    if (type == ReminderType.dailyLog && timing.offsetDays != 0) {
      throw ArgumentError.value(timing.offsetDays, 'offsetDays', 'The daily reminder has no offset.');
    }
    final existing = await _repository.getFor(type, entityId);
    await _repository.save(
      Reminder(id: existing?.id ?? IdGenerator.newId(), type: type, entityId: entityId, timing: timing),
    );
  }
}
