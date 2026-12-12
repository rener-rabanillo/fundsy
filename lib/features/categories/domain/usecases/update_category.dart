import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/categories/domain/validators/category_validator.dart';

class UpdateCategory {
  const UpdateCategory(this._repository);

  final CategoryRepository _repository;

  /// Throws [RuleViolationException] when a protected category
  /// ([DefaultCategory.isProtected]) would get a new name or type; its icon,
  /// color and visibility can change.
  Future<void> call(Category category) async {
    CategoryValidator.validate(category);
    if (DefaultCategory.isProtected(category.id)) {
      final stored = await _repository.getById(category.id);
      if (stored != null && (stored.name != category.name || stored.type != category.type)) {
        throw const RuleViolationException(
          "Earned Interest can't be renamed.",
          code: AppErrorCode.categoryProtectedRename,
        );
      }
    }
    await _repository.update(category);
  }
}
