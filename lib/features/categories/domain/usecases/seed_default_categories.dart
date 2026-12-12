import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';

/// Gives a first-time user (no categories yet) every [DefaultCategory], and
/// makes sure the protected Earned Interest category exists on every other
/// device too. Safe to run on every launch.
class SeedDefaultCategories {
  const SeedDefaultCategories(this._repository);

  final CategoryRepository _repository;

  /// [nameOf] gives each category's name in the user's language.
  Future<void> call(String Function(DefaultCategory category) nameOf) async {
    final existing = await _repository.getAll();
    final List<DefaultCategory> missing;
    if (existing.isEmpty) {
      missing = DefaultCategory.values;
    } else if (existing.any((category) => category.id == DefaultCategory.earnedInterestId)) {
      return;
    } else {
      missing = const [DefaultCategory.earnedInterest];
    }
    await _repository.addMissing([for (final category in missing) category.toCategory(nameOf(category))]);
  }
}
