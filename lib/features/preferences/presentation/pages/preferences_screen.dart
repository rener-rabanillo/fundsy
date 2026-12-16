import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/domain/local_time.dart';
import 'package:fundsy/core/network/connection_monitor.dart';
import 'package:fundsy/core/settings/currency_settings.dart';
import 'package:fundsy/core/sync/sync_service.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_form_fields.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/preferences/domain/entities/app_preferences.dart';
import 'package:fundsy/features/preferences/presentation/providers/preferences_providers.dart';
import 'package:fundsy/features/preferences/presentation/widgets/currency_picker.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/features/reminders/presentation/providers/reminder_providers.dart';
import 'package:fundsy/features/reminders/presentation/widgets/reminder_section.dart';
import 'package:fundsy/features/transactions/presentation/widgets/transaction_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// `/preferences`: theme, language, currency, notifications and the sync
/// status. Changes apply at once.
class PreferencesScreen extends ConsumerWidget {
  const PreferencesScreen({super.key});

  static const _dailyKey = (ReminderType.dailyLog, null);
  static final _defaultDailyTime = LocalTime(20, 0);

  Future<void> _update(BuildContext context, WidgetRef ref, AppPreferences next) async {
    final previous = ref.read(preferencesProvider);
    try {
      await ref.read(preferencesProvider.notifier).update(next);
    } catch (_) {
      if (context.mounted) showCategorySnackBar(context, context.l10n.preferencesSaveFailed);
      return;
    }
    // Notifications on/off, or a new language for their text: reschedule.
    if (next.notificationsEnabled != previous.notificationsEnabled || next.language != previous.language) {
      requestAutomationRun(ref);
    }
  }

  Future<void> _saveDaily(BuildContext context, WidgetRef ref, LocalTime? time) async {
    try {
      await ref.read(setReminderProvider)(
        ReminderType.dailyLog,
        null,
        time == null ? null : ReminderTiming(offsetDays: 0, time: time),
      );
      requestAutomationRun(ref);
    } catch (_) {
      if (context.mounted) showCategorySnackBar(context, context.l10n.dailyReminderSaveFailed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final preferences = ref.watch(preferencesProvider);
    final daily = ref.watch(reminderProvider(_dailyKey));
    final dailyReminder = daily.value;
    final dailyOn = dailyReminder != null && dailyReminder.isEnabled;
    final dailyTime = dailyReminder?.timing.time ?? _defaultDailyTime;
    final notificationsOn = preferences.notificationsEnabled;
    final currency = CurrencySettings.currencyFor(preferences.currencyCode);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.drawerPreferences)),
      body: ResponsiveCenter(
        child: ListView(
          padding: AppSpacing.pagePadding,
          children: spaced([
            AppSection(
              title: l10n.preferencesAppearance,
              children: [
                Row(
                  children: [
                    for (final (index, (theme, icon, title, tooltip)) in [
                      (ThemePreference.system, Symbols.contrast_rounded, l10n.themeSystem, l10n.themeSystemDescription),
                      (ThemePreference.light, Symbols.light_mode_rounded, l10n.themeLight, null),
                      (ThemePreference.dark, Symbols.dark_mode_rounded, l10n.themeDark, null),
                    ].indexed) ...[
                      if (index > 0) const SizedBox(width: AppSpacing.listItem),
                      Expanded(
                        child: SquareRadioCard(
                          title: title,
                          icon: icon,
                          tooltip: tooltip,
                          selected: preferences.theme == theme,
                          onTap: () => _update(context, ref, preferences.copyWith(theme: theme)),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            AppSection(
              title: l10n.preferencesLanguageAndRegion,
              children: [
                LabeledDropdown<AppLanguage>(
                  label: l10n.preferencesLanguage,
                  icon: Symbols.translate_rounded,
                  value: preferences.language,
                  items: AppLanguage.values,
                  labelOf: (language) => switch (language) {
                    AppLanguage.english => l10n.languageEnglish,
                    AppLanguage.filipino => l10n.languageFilipino,
                  },
                  onChanged: (language) {
                    if (language != null) _update(context, ref, preferences.copyWith(language: language));
                  },
                ),
                PickerField(
                  label: l10n.preferencesCurrency,
                  icon: Symbols.payments_rounded,
                  text: currency == null ? preferences.currencyCode : currencyLabel(currency),
                  onTap: () async {
                    final code = await showCurrencyPicker(context, selectedCode: preferences.currencyCode);
                    if (code != null && context.mounted) {
                      await _update(context, ref, ref.read(preferencesProvider).copyWith(currencyCode: code));
                    }
                  },
                ),
              ],
            ),
            AppSection(
              title: l10n.preferencesNotifications,
              children: [
                SwitchField(
                  title: l10n.notificationsEnabled,
                  description: l10n.notificationsEnabledDescription,
                  value: notificationsOn,
                  onChanged: (on) async {
                    if (on) await requestReminderPermission(ref);
                    if (context.mounted) await _update(context, ref, preferences.copyWith(notificationsEnabled: on));
                  },
                ),
                SwitchField(
                  title: l10n.dailyReminder,
                  description: l10n.dailyReminderDescription,
                  value: dailyOn,
                  onChanged: daily.isLoading || !notificationsOn
                      ? null
                      : (on) async {
                          if (on) await requestReminderPermission(ref);
                          if (context.mounted) await _saveDaily(context, ref, on ? dailyTime : null);
                        },
                ),
                Opacity(
                  opacity: dailyOn && notificationsOn ? 1.0 : 0.5,
                  child: PickerField(
                    label: l10n.dailyReminderTime,
                    icon: Symbols.schedule_rounded,
                    text: formatReminderTime(dailyTime),
                    onTap: dailyOn && notificationsOn
                        ? () async {
                            final picked = await pickReminderTime(context, dailyTime);
                            if (picked != null && context.mounted) await _saveDaily(context, ref, picked);
                          }
                        : null,
                  ),
                ),
              ],
            ),
            AppSection(title: l10n.preferencesSync, children: const [_SyncStatus()]),
          ], AppSpacing.section),
        ),
      ),
    );
  }
}

class _SyncStatus extends ConsumerWidget {
  const _SyncStatus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final automation = ref.watch(automationControllerProvider);
    final connection = ref.watch(connectionMonitorProvider);
    final text = switch (automation.lastSync) {
      _ when connection == ConnectionStatus.offline => l10n.syncOffline,
      _ when connection == ConnectionStatus.checking => l10n.syncChecking,
      SyncPushResult.upToDate => l10n.syncUpToDate,
      SyncPushResult.offline => l10n.syncOfflinePending,
      SyncPushResult.unavailable => l10n.syncUnavailable,
      SyncPushResult.pushed => l10n.syncPushed,
      null => l10n.syncIdle,
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Symbols.cloud_sync_rounded, size: 20.0, color: context.muted),
        const SizedBox(width: 8.0),
        Expanded(
          child: Text(text, style: context.bodyText.copyWith(color: context.muted)),
        ),
      ],
    );
  }
}
