import 'package:fundsy/features/preferences/data/datasources/preferences_local_datasource.dart';
import 'package:fundsy/features/preferences/data/datasources/preferences_sync_datasource.dart';
import 'package:fundsy/features/preferences/domain/entities/app_preferences.dart';
import 'package:fundsy/features/preferences/domain/repositories/preferences_repository.dart';

class PreferencesRepositoryImpl implements PreferencesRepository {
  const PreferencesRepositoryImpl(this._local, this._sync);

  final PreferencesLocalDatasource _local;
  final PreferencesSyncDatasource _sync;

  @override
  Future<AppPreferences> get() => _local.read();

  @override
  Future<void> save(AppPreferences preferences) async {
    await _local.write(preferences);
    await _sync.queue(preferences.toSyncPayload());
  }
}
