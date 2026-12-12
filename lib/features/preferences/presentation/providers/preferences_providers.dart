import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/core/settings/currency_settings.dart';
import 'package:fundsy/features/preferences/data/datasources/preferences_local_datasource.dart';
import 'package:fundsy/features/preferences/data/datasources/preferences_sync_datasource.dart';
import 'package:fundsy/features/preferences/data/repositories/preferences_repository_impl.dart';
import 'package:fundsy/features/preferences/domain/entities/app_preferences.dart';
import 'package:fundsy/features/preferences/domain/repositories/preferences_repository.dart';
import 'package:fundsy/features/preferences/domain/usecases/update_preferences.dart';

final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => PreferencesRepositoryImpl(
    PreferencesLocalDatasource(currency: ref.watch(currencySettingsProvider)),
    PreferencesSyncDatasource(ref.watch(appDatabaseProvider)),
  ),
);

/// The preferences read before the first frame (`main` overrides it), so the
/// app starts in the right theme and language.
final initialPreferencesProvider = Provider<AppPreferences>(
  (ref) => const AppPreferences(currencyCode: CurrencySettings.defaultIsoCode),
);

/// The current preferences. Changes apply at once and are saved (and queued
/// for upload) in the background.
final preferencesProvider = NotifierProvider<PreferencesController, AppPreferences>(PreferencesController.new);

class PreferencesController extends Notifier<AppPreferences> {
  @override
  AppPreferences build() => ref.read(initialPreferencesProvider);

  /// Applies [next] and saves it. On failure the previous preferences come
  /// back and the error is rethrown.
  Future<void> update(AppPreferences next) async {
    final previous = state;
    if (next == previous) return;
    state = next;
    try {
      await UpdatePreferences(ref.read(preferencesRepositoryProvider))(next);
    } catch (_) {
      state = previous;
      rethrow;
    }
    if (next.currencyCode != previous.currencyCode) ref.invalidate(currencyProvider);
  }

  /// Reads the stored preferences again (e.g. after erasing the device).
  Future<void> reload() async {
    state = await ref.read(preferencesRepositoryProvider).get();
    ref.invalidate(currencyProvider);
  }
}

extension ThemePreferenceMode on ThemePreference {
  ThemeMode get themeMode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };
}
