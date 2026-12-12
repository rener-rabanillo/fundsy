import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:fundsy/features/preferences/data/datasources/preferences_local_datasource.dart';
import 'package:fundsy/features/reminders/data/notifications/localized_reminder_texts.dart';
import 'package:fundsy/features/reminders/domain/services/reminder_planner.dart';
import 'package:fundsy/l10n/app_localizations.dart';

/// Reminder text in [languageCode], with its date formats loaded (the
/// background isolate has no Flutter localizations).
Future<ReminderTexts> reminderTextsFor(String languageCode) async {
  await initializeDateFormatting(languageCode);
  return LocalizedReminderTexts(lookupAppLocalizations(Locale(languageCode)));
}

/// The preferences an automation run needs, read fresh on every run (the
/// user may have changed them since the last one).
class AutomationPreferences {
  const AutomationPreferences(this._preferences);

  final PreferencesLocalDatasource _preferences;

  Future<bool> notificationsEnabled() => _preferences.notificationsEnabled();

  Future<ReminderTexts> reminderTexts() async => reminderTextsFor((await _preferences.language()).code);

  /// Saves preferences pulled from the server. Returns whether anything
  /// changed. A currency the app doesn't know is ignored by the datasource.
  Future<bool> applyPulled(Map<String, Object?> record) async {
    final current = await _preferences.read();
    final next = current.mergeSyncPayload(record);
    if (next == current) return false;
    await _preferences.write(next);
    return true;
  }
}
