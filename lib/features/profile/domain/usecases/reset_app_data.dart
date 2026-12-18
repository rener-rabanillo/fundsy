import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/categories/domain/usecases/seed_default_categories.dart';
import 'package:fundsy/features/profile/domain/repositories/app_data_repository.dart';

/// Takes the user back to where a new account starts: every financial record
/// is deleted (on every device, once uploaded) and the default categories are
/// created again. The user stays signed in; their name and settings stay.
class ResetAppData {
  const ResetAppData(this._appData, this._seedCategories);

  final AppDataRepository _appData;
  final SeedDefaultCategories _seedCategories;

  /// [nameOf] names the default categories in the user's language.
  Future<void> call(String Function(DefaultCategory category) nameOf) async {
    await _appData.eraseFinancialData();
    // Nothing is left to download: the deletes are this device's own.
    await _seedCategories(nameOf, hasDownloaded: true);
  }
}
