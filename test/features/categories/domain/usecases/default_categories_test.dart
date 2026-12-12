import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/usecases/delete_category.dart';
import 'package:fundsy/features/categories/domain/usecases/seed_default_categories.dart';
import 'package:fundsy/features/categories/domain/usecases/update_category.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';

String _name(DefaultCategory category) => 'name:${category.name}';

void main() {
  late FakeCategoryRepository repository;

  setUp(() => repository = FakeCategoryRepository());

  group('SeedDefaultCategories', () {
    test('gives a first-time user every default category, named in their language', () async {
      await SeedDefaultCategories(repository)(_name);

      expect(repository.categories.keys, unorderedEquals(DefaultCategory.values.map((category) => category.id)));
      final earned = repository.categories[DefaultCategory.earnedInterestId]!;
      expect(earned.name, 'name:earnedInterest');
      expect(earned.type, CategoryType.income);
      expect(DefaultCategory.values.where((category) => category.type == CategoryType.income), [
        DefaultCategory.earnedInterest,
        DefaultCategory.commission,
        DefaultCategory.salary,
        DefaultCategory.freelanceWork,
      ]);
      expect(DefaultCategory.values.where((category) => category.type == CategoryType.expense), hasLength(7));
    });

    test('adds only Earned Interest when the user already has categories', () async {
      await repository.add(food());

      await SeedDefaultCategories(repository)(_name);

      expect(repository.categories.keys, unorderedEquals([foodId, DefaultCategory.earnedInterestId]));
    });

    test('does nothing once Earned Interest exists', () async {
      await SeedDefaultCategories(repository)(_name);
      repository.calls.clear();

      await SeedDefaultCategories(repository)(_name);

      expect(repository.calls, isEmpty);
    });
  });

  group('Earned Interest is protected', () {
    final earned = DefaultCategory.earnedInterest.toCategory('Earned Interest');

    setUp(() => repository.categories[earned.id] = earned);

    test("can't be deleted", () async {
      await expectLater(
        DeleteCategory(repository)(earned.id),
        throwsA(isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.categoryProtectedDelete)),
      );
      expect(repository.calls, isNot(contains('delete')));
    });

    test("can't be renamed", () async {
      final renamed = Category(
        id: earned.id,
        type: earned.type,
        name: 'Interest',
        icon: earned.icon,
        color: earned.color,
        isHidden: false,
      );
      await expectLater(
        UpdateCategory(repository)(renamed),
        throwsA(isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.categoryProtectedRename)),
      );
    });

    test('can change its icon and color', () async {
      final restyled = Category(
        id: earned.id,
        type: earned.type,
        name: earned.name,
        icon: 'ic_coins',
        color: color,
        isHidden: false,
      );

      await UpdateCategory(repository)(restyled);

      expect(repository.categories[earned.id]!.icon, 'ic_coins');
    });

    test('other default categories can be deleted', () async {
      await DeleteCategory(repository)(DefaultCategory.food.id);

      expect(repository.calls, contains('delete'));
    });
  });
}
