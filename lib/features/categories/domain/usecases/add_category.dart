import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';
import 'package:fundsy/features/categories/domain/validators/category_validator.dart';

class AddCategory {
  const AddCategory(this._repository);

  final CategoryRepository _repository;

  Future<void> call(Category category) async {
    CategoryValidator.validate(category);
    await _repository.add(category);
  }
}
