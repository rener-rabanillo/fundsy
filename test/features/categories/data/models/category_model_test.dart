import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/categories/data/models/category_model.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  test('round-trips through a row', () {
    final row = CategoryModel.fromEntity(food()).toMap();
    final restored = CategoryModel.fromMap(row).toEntity();

    expect(CategoryModel.fromEntity(restored).toMap(), equals(row));
    expect(restored.type, CategoryType.expense);
    expect(row['is_hidden'], 0);
  });
}
