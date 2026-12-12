import 'package:fundsy/features/categories/domain/entities/category.dart';

abstract final class CategoryValidator {
  /// Throws [ArgumentError].
  static void validate(Category category) {
    if (category.id.trim().isEmpty) throw ArgumentError('Category ID is required.', 'id');
    if (category.name.trim().isEmpty) throw ArgumentError('Category name is required.', 'name');
    if (category.icon.trim().isEmpty) throw ArgumentError('Category icon is required.', 'icon');
  }
}
