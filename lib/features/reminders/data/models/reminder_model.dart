import 'dart:typed_data';

import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/local_time.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';

/// A `reminders` row.
class ReminderModel {
  const ReminderModel({
    required this.id,
    required this.reminderType,
    this.entityId,
    required this.isEnabled,
    required this.offsetDays,
    required this.timeOfDay,
  });

  final Uint8List id;
  final String reminderType;
  final Uint8List? entityId;
  final int isEnabled;
  final int offsetDays;
  final String timeOfDay;

  factory ReminderModel.fromMap(Map<String, Object?> map) => ReminderModel(
    id: map['id'] as Uint8List,
    reminderType: map['reminder_type'] as String,
    entityId: map['entity_id'] as Uint8List?,
    isEnabled: map['is_enabled'] as int,
    offsetDays: map['offset_days'] as int,
    timeOfDay: map['time_of_day'] as String,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'reminder_type': reminderType,
    'entity_id': entityId,
    'is_enabled': isEnabled,
    'offset_days': offsetDays,
    'time_of_day': timeOfDay,
  };

  factory ReminderModel.fromEntity(Reminder reminder) => ReminderModel(
    id: DbCodecs.encodeId(reminder.id),
    reminderType: reminder.type.dbValue,
    entityId: DbCodecs.encodeIdOrNull(reminder.entityId),
    isEnabled: DbCodecs.encodeBool(reminder.isEnabled),
    offsetDays: reminder.timing.offsetDays,
    timeOfDay: reminder.timing.time.toString(),
  );

  Reminder toEntity() => Reminder(
    id: DbCodecs.decodeId(id),
    type: ReminderType.fromDb(reminderType),
    entityId: DbCodecs.decodeIdOrNull(entityId),
    isEnabled: DbCodecs.decodeBool(isEnabled),
    timing: ReminderTiming(offsetDays: offsetDays, time: LocalTime.parse(timeOfDay)),
  );
}
