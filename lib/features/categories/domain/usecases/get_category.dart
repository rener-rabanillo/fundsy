import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';

class GetCategory {
  const GetCategory(this._repository);

  final CategoryRepository _repository;

  /// Returns null when no category has [id].
  Future<Category?> call(String id) {
    if (id.trim().isEmpty) {
      throw ArgumentError('Category ID is required.', 'id');
    }
    return _repository.getById(id);
  }
}
