import 'package:fundsy/features/preferences/domain/entities/app_preferences.dart';
import 'package:fundsy/features/preferences/domain/repositories/preferences_repository.dart';

class UpdatePreferences {
  const UpdatePreferences(this._repository);

  final PreferencesRepository _repository;

  Future<void> call(AppPreferences preferences) {
    if (preferences.currencyCode.length != 3) {
      throw ArgumentError.value(preferences.currencyCode, 'currencyCode', 'Use an ISO 4217 code.');
    }
    return _repository.save(preferences);
  }
}
