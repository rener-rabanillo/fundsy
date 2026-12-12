import 'package:fundsy/features/preferences/domain/entities/app_preferences.dart';

abstract interface class PreferencesRepository {
  Future<AppPreferences> get();

  /// Saves [preferences] on the device and queues them for upload.
  Future<void> save(AppPreferences preferences);
}
