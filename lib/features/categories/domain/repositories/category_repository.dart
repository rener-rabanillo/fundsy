import 'package:fundsy/features/categories/domain/entities/category.dart';

abstract interface class CategoryRepository {
  Future<List<Category>> getAll();

  /// Returns null when no category has [id].
  Future<Category?> getById(String id);

  Future<void> add(Category category);

  /// Adds each of [categories] whose id isn't stored yet, all in one
  /// transaction (used to seed the default categories).
  Future<void> addMissing(List<Category> categories);

  /// The type can't change.
  Future<void> update(Category category);

  Future<void> hide(String id, bool value);

  /// How many transactions use the category.
  Future<int> countTransactions(String id);

  /// Hard delete. With [replacementId] (same type), the category's
  /// transactions, scheduled transactions and budget funding move to that
  /// category first. Throws `DependencyException` when the category is still
  /// in use, and `RuleViolationException` when the replacement's type differs.
  Future<void> delete(String id, {String? replacementId});
}
