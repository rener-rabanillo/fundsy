import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';

/// How many transactions use a category. A category with transactions can
/// only be deleted after moving them to another category.
class CountCategoryTransactions {
  const CountCategoryTransactions(this._repository);

  final CategoryRepository _repository;

  Future<int> call(String id) {
    if (id.trim().isEmpty) throw ArgumentError('Category ID is required.', 'id');
    return _repository.countTransactions(id);
  }
}
