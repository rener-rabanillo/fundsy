import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';

/// Gives a first-time user every [DefaultCategory], makes sure the
/// [DefaultCategory.required] ones exist on every device, and brings devices
/// that seeded an older list up to [DefaultCategory.listVersion]. Safe to run
/// on every launch.
///
/// The full set waits for this device's first download of the user's data
/// ([hasDownloaded]): on a phone that hasn't downloaded yet, an empty list
/// doesn't mean a new user, and creating the defaults there would bring back
/// the ones the user deleted on another phone. The required ones can't be
/// deleted, so they are added at once.
///
/// An existing user gets each newer default once (the version is kept on the
/// device), skipping any whose name they already use for a category of the
/// same type, and the defaults they never edited take the new icons.
///
/// Returns true while the full set still waits for that first download, so
/// the caller runs this again once it's done. Once a device has its list, a
/// user who deletes defaults doesn't get them back.
class SeedDefaultCategories {
  const SeedDefaultCategories(this._repository);

  final CategoryRepository _repository;

  /// [nameOf] gives each category's name in the user's language.
  Future<bool> call(String Function(DefaultCategory category) nameOf, {required bool hasDownloaded}) async {
    final existing = await _repository.getAll();
    if (!hasDownloaded) {
      await _addMissing(existing, DefaultCategory.required, nameOf);
      return true;
    }

    final upgrading = await _repository.defaultsVersion() < DefaultCategory.listVersion;
    await _addMissing(
      existing,
      upgrading ? DefaultCategory.values : DefaultCategory.required,
      nameOf,
      defaultsVersion: upgrading ? DefaultCategory.listVersion : null,
    );

    if (upgrading) {
      final ids = {for (final category in existing) category.id};
      await _repository.restyleUntouched([
        for (final category in DefaultCategory.values)
          if (ids.contains(category.id)) category.toCategory(nameOf(category)),
      ]);
    }
    return false;
  }

  /// Adds the [wanted] defaults the user doesn't have: by id, and (except the
  /// required ones) by name within the same type, so a category the user made
  /// themselves isn't doubled.
  Future<void> _addMissing(
    List<Category> existing,
    List<DefaultCategory> wanted,
    String Function(DefaultCategory category) nameOf, {
    int? defaultsVersion,
  }) async {
    final ids = {for (final category in existing) category.id};
    final names = {for (final category in existing) _nameKey(category.type, category.name)};
    final missing = [
      for (final category in wanted)
        if (!ids.contains(category.id) &&
            (DefaultCategory.required.contains(category) || !names.contains(_nameKey(category.type, nameOf(category)))))
          category.toCategory(nameOf(category)),
    ];
    if (missing.isNotEmpty || defaultsVersion != null) {
      await _repository.addMissing(missing, defaultsVersion: defaultsVersion);
    }
  }

  static String _nameKey(CategoryType type, String name) => '${type.name}:${name.trim().toLowerCase()}';
}
