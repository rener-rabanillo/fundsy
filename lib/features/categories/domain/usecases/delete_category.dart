import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';

class DeleteCategory {
  const DeleteCategory(this._repository);

  final CategoryRepository _repository;

  /// With [replacementId], the category's transactions and budget funding
  /// move to that category before it is deleted. A protected category
  /// ([DefaultCategory.isProtected]) throws [RuleViolationException].
  Future<void> call(String id, {String? replacementId}) async {
    if (id.trim().isEmpty) {
      throw ArgumentError('Category ID is required.', 'id');
    }
    if (DefaultCategory.isProtected(id)) {
      throw const RuleViolationException(
        "Earned Interest can't be deleted.",
        code: AppErrorCode.categoryProtectedDelete,
      );
    }
    if (replacementId != null) {
      if (replacementId.trim().isEmpty) throw ArgumentError('Pick a category to move the data to.', 'replacementId');
      if (replacementId == id) throw ArgumentError('Pick a different category.', 'replacementId');
    }

    await _repository.delete(id, replacementId: replacementId);
  }
}
