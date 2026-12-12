import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';

class HideCategory {
  const HideCategory(this._repository);

  final CategoryRepository _repository;

  Future<void> call(String id, bool value) async {
    if (id.trim().isEmpty) {
      throw ArgumentError('Category ID is required.', 'id');
    }

    await _repository.hide(id, value);
  }
}
