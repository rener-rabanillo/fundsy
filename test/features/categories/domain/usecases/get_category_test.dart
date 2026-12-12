import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/categories/domain/usecases/get_category.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';

void main() {
  late FakeCategoryRepository repository;
  late GetCategory getCategory;

  setUp(() {
    repository = FakeCategoryRepository();
    getCategory = GetCategory(repository);
  });

  test('returns the category with the given id', () async {
    final category = food();
    repository.categories[category.id] = category;

    expect(await getCategory(foodId), same(category));
  });

  test('returns null when no category has the id', () async {
    expect(await getCategory(foodId), isNull);
  });

  test('throws ArgumentError for a blank id', () {
    expect(() => getCategory('  '), throwsArgumentError);
  });
}
