import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/categories/domain/usecases/seed_default_categories.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/profile/data/datasources/app_data_local_datasource.dart';
import 'package:fundsy/features/profile/data/repositories/app_data_repository_impl.dart';
import 'package:fundsy/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:fundsy/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:fundsy/features/profile/domain/entities/user_profile.dart';
import 'package:fundsy/features/profile/domain/repositories/profile_repository.dart';
import 'package:fundsy/features/profile/domain/usecases/get_profile.dart';
import 'package:fundsy/features/profile/domain/usecases/reset_app_data.dart';
import 'package:fundsy/features/profile/domain/usecases/update_profile_name.dart';
import 'package:fundsy/core/providers/local_data.dart';

// The profile comes from the server at sign-in, so the pre-version-2
// SharedPreferences profile (from the local-only sign-in) isn't read anymore.
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepositoryImpl(ProfileLocalDatasource(ref.watch(appDatabaseProvider))),
);

/// The signed-in user's profile. Reloads by itself when the `profile` row
/// changes (`reloadOnChanges`).
final profileProvider = FutureProvider<UserProfile?>((ref) {
  reloadOnChanges(ref, LocalTables.profile);
  return GetProfile(ref.watch(profileRepositoryProvider))();
});

final updateProfileNameProvider = Provider<UpdateProfileName>(
  (ref) => UpdateProfileName(ref.watch(profileRepositoryProvider)),
);

/// Erases every financial record (on every device, once uploaded) and
/// creates the default categories again (`/profile` → Reset data).
final resetAppDataProvider = Provider<ResetAppData>(
  (ref) => ResetAppData(
    AppDataRepositoryImpl(AppDataLocalDatasource(ref.watch(appDatabaseProvider))),
    SeedDefaultCategories(ref.watch(categoryRepositoryProvider)),
  ),
);
