import 'package:fundsy/features/reminders/domain/services/reminder_planner.dart';
import 'package:fundsy/l10n/app_localizations.dart';

/// [ReminderTexts] from the app's translations.
class LocalizedReminderTexts implements ReminderTexts {
  const LocalizedReminderTexts(this._l10n);

  final AppLocalizations _l10n;

  @override
  String get dailyTitle => _l10n.reminderDailyTitle;

  @override
  String get dailyBody => _l10n.reminderDailyBody;

  @override
  String get transferTitle => _l10n.reminderTransferTitle;

  @override
  String get scheduledTransactionTitle => _l10n.reminderScheduledTransactionTitle;

  @override
  String payBody(String accountName, String date) => _l10n.reminderPayBody(accountName, date);

  @override
  String payLiabilityBody(String date) => _l10n.reminderPayLiabilityBody(date);

  @override
  String goalTitle(String goalName) => _l10n.reminderGoalTitle(goalName);

  @override
  String goalBody(String goalName, String date) => _l10n.reminderGoalBody(goalName, date);

  @override
  String formatDate(DateTime date) => formatReminderDate(date, _l10n.localeName);
}
