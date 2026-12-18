import 'package:fundsy/features/categories/domain/entities/category.dart';

abstract interface class CategoryRepository {
  Future<List<Category>> getAll();

  /// Returns null when no category has [id].
  Future<Category?> getById(String id);

  Future<void> add(Category category);

  /// Adds each of [categories] whose id isn't stored yet, all in one
  /// transaction (used to seed the default categories). With
  /// [defaultsVersion], also records that this device has seeded that version
  /// of the default list.
  Future<void> addMissing(List<Category> categories, {int? defaultsVersion});

  /// The version of the default category list this device has seeded (0 if
  /// none). Kept on this device only.
  Future<int> defaultsVersion();

  /// Gives each stored category in [categories] (the defaults) that icon and
  /// color, unless the user has edited it.
  Future<void> restyleUntouched(List<Category> categories);

  /// The type can't change.
  Future<void> update(Category category);

  Future<void> hide(String id, bool value);

  /// How many transactions use the category.
  Future<int> countTransactions(String id);

  /// Hard delete. Throws `DependencyException` while transactions, scheduled
  /// transactions or an account's earned interest use the category (it can be
  /// hidden instead); its budget funding returns to the money bag.
  Future<void> delete(String id);
}
