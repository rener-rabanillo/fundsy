import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/categories/data/datasources/category_local_datasource.dart';
import 'package:fundsy/features/categories/data/repositories/category_repository_impl.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/categories/domain/usecases/add_category.dart';
import 'package:fundsy/features/categories/domain/usecases/count_category_transactions.dart';
import 'package:fundsy/features/categories/domain/usecases/delete_category.dart';
import 'package:fundsy/features/categories/domain/usecases/get_categories.dart';
import 'package:fundsy/features/categories/domain/usecases/get_category.dart';
import 'package:fundsy/features/categories/domain/usecases/hide_category.dart';
import 'package:fundsy/features/categories/domain/usecases/seed_default_categories.dart';
import 'package:fundsy/features/categories/domain/usecases/update_category.dart';
import 'package:fundsy/features/preferences/presentation/providers/preferences_providers.dart';
import 'package:fundsy/l10n/app_localizations.dart';
import 'package:fundsy/l10n/enum_labels.dart';
import 'package:fundsy/core/providers/local_data.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepositoryImpl(CategoryLocalDatasource(ref.watch(appDatabaseProvider))),
);

/// Every category, hidden ones included, sorted by type then name. Reloads
/// by itself after local writes (`reloadOnChanges`).
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  reloadOnChanges(ref, LocalTables.finance);
  // A first-time user gets the default categories before the first list.
  try {
    await ref.watch(defaultCategoriesProvider.future);
  } catch (_) {
    // The list still loads; seeding is retried on the next launch.
  }
  return GetCategories(ref.watch(categoryRepositoryProvider))();
});

/// Creates the default categories for a first-time user, named in the app's
/// language, and makes sure Earned Interest exists. Started at launch
/// (`app.dart`); runs once per app session.
final defaultCategoriesProvider = FutureProvider<void>((ref) async {
  final l10n = lookupAppLocalizations(Locale(ref.read(preferencesProvider).language.code));
  await SeedDefaultCategories(ref.watch(categoryRepositoryProvider))((category) => category.l10nName(l10n));
});

/// One category by id, or null when it doesn't exist.
final categoryProvider = FutureProvider.autoDispose.family<Category?, String>((ref, id) {
  reloadOnChanges(ref, LocalTables.finance);
  return GetCategory(ref.watch(categoryRepositoryProvider))(id);
});

final addCategoryProvider = Provider<AddCategory>((ref) => AddCategory(ref.watch(categoryRepositoryProvider)));

final updateCategoryProvider = Provider<UpdateCategory>((ref) => UpdateCategory(ref.watch(categoryRepositoryProvider)));

final hideCategoryProvider = Provider<HideCategory>((ref) => HideCategory(ref.watch(categoryRepositoryProvider)));

final countCategoryTransactionsProvider = Provider<CountCategoryTransactions>(
  (ref) => CountCategoryTransactions(ref.watch(categoryRepositoryProvider)),
);

final deleteCategoryProvider = Provider<DeleteCategory>((ref) => DeleteCategory(ref.watch(categoryRepositoryProvider)));

/// The icon keys a category can use: the `assets/icons/*.svg` file names
/// without the extension (e.g. `ic_food`), read from the asset manifest so new
/// icons show up without code changes.
final categoryIconsProvider = FutureProvider<List<String>>((ref) async {
  const folder = 'assets/icons/';
  const extension = '.svg';
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  return manifest
      .listAssets()
      .where((path) => path.startsWith(folder) && path.endsWith(extension))
      .map((path) => path.substring(folder.length, path.length - extension.length))
      .toList(growable: false)
    ..sort();
});
