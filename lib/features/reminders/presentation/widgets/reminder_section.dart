import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/domain/local_time.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_form_fields.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/features/reminders/presentation/providers/reminder_providers.dart';
import 'package:fundsy/features/transactions/presentation/widgets/transaction_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';

/// A form's reminder choice before it is saved.
final class ReminderDraft {
  ReminderDraft({this.enabled = false, this.offsetDays = 1, LocalTime? time}) : time = time ?? LocalTime(9, 0);

  factory ReminderDraft.of(Reminder? reminder) => reminder == null || !reminder.isEnabled
      ? ReminderDraft()
      : ReminderDraft(enabled: true, offsetDays: reminder.timing.offsetDays, time: reminder.timing.time);

  final bool enabled;
  final int offsetDays;
  final LocalTime time;

  /// What to save: null removes the reminder.
  ReminderTiming? get timing => enabled ? ReminderTiming(offsetDays: offsetDays, time: time) : null;

  ReminderDraft copyWith({bool? enabled, int? offsetDays, LocalTime? time}) => ReminderDraft(
    enabled: enabled ?? this.enabled,
    offsetDays: offsetDays ?? this.offsetDays,
    time: time ?? this.time,
  );
}

/// "On the due date", "1 day before the due date", … "14 days before the due
/// date".
String reminderOffsetLabel(BuildContext context, int days) =>
    days == 0 ? context.l10n.onDueDate : context.l10n.daysBeforeDue(days);

/// Formats a reminder time in the device's 12/24-hour style.
String formatReminderTime(LocalTime time) => DateFormat.jm().format(time.on(DateTime(2000)));

/// Picks a time of day; returns null when cancelled.
Future<LocalTime?> pickReminderTime(BuildContext context, LocalTime initial) async {
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
    builder: (context, child) => context.pickerTheme(child),
  );
  return picked == null ? null : LocalTime(picked.hour, picked.minute);
}

/// Asks for the notification permission the first time a reminder is turned
/// on (Android 13+). Saving works either way; without the permission the
/// reminder just doesn't show.
Future<void> requestReminderPermission(WidgetRef ref) async {
  try {
    await ref.read(notificationGatewayProvider)?.requestPermission();
  } catch (_) {
    // Not supported here.
  }
}

/// The "Set a reminder" section of the credit, loan, liability, goal and
/// scheduled transaction forms: a switch, then how many days before the due
/// date and at what time, side by side.
class ReminderSection extends ConsumerWidget {
  const ReminderSection({super.key, required this.value, required this.onChanged, this.description});

  final ReminderDraft value;
  final ValueChanged<ReminderDraft>? onChanged;
  final String? description;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onChanged = this.onChanged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchField(
          title: context.l10n.setAReminder,
          description: description ?? context.l10n.reminderDefaultDescription,
          value: value.enabled,
          onChanged: onChanged == null
              ? null
              : (enabled) {
                  onChanged(value.copyWith(enabled: enabled));
                  if (enabled) requestReminderPermission(ref);
                },
        ),
        if (value.enabled) ...[
          const SizedBox(height: 16.0),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: LabeledDropdown<int>(
                  label: context.l10n.remindMe,
                  value: value.offsetDays,
                  items: [for (var days = 0; days <= ReminderTiming.maxOffsetDays; days++) days],
                  labelOf: (days) => reminderOffsetLabel(context, days),
                  icon: Symbols.notifications_rounded,
                  onChanged: onChanged == null
                      ? null
                      : (days) {
                          if (days != null) onChanged(value.copyWith(offsetDays: days));
                        },
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                flex: 2,
                child: PickerField(
                  label: context.l10n.timeLabel,
                  icon: Symbols.schedule_rounded,
                  text: formatReminderTime(value.time),
                  onTap: onChanged == null
                      ? null
                      : () async {
                          final time = await pickReminderTime(context, value.time);
                          if (time != null) onChanged(value.copyWith(time: time));
                        },
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
