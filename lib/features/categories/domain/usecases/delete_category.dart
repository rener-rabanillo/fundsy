import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';

class DeleteCategory {
  const DeleteCategory(this._repository);

  final CategoryRepository _repository;

  /// A category in use (transactions, scheduled transactions, an account's
  /// earned interest) throws `DependencyException`: it keeps its history and
  /// can be hidden instead. A protected category
  /// ([DefaultCategory.isProtected]) throws [RuleViolationException].
  Future<void> call(String id) async {
    if (id.trim().isEmpty) {
      throw ArgumentError('Category ID is required.', 'id');
    }
    if (DefaultCategory.isProtected(id)) {
      throw const RuleViolationException(
        "Fundsy needs this category, so it can't be deleted.",
        code: AppErrorCode.categoryProtectedDelete,
      );
    }
    await _repository.delete(id);
  }
}
