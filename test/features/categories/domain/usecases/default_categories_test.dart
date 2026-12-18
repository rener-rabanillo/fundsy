import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/app_icons.dart';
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
    Iterable<String> idsOf(Iterable<DefaultCategory> categories) => categories.map((category) => category.id);

    test('gives a first-time user every default category, named in their language', () async {
      final waiting = await SeedDefaultCategories(repository)(_name, hasDownloaded: true);

      expect(waiting, isFalse);
      expect(repository.categories.keys, unorderedEquals(idsOf(DefaultCategory.values)));
      expect(repository.seededDefaultsVersion, DefaultCategory.listVersion);
      final earned = repository.categories[DefaultCategory.earnedInterestId]!;
      expect(earned.name, 'name:earnedInterest');
      expect(earned.type, CategoryType.income);
      expect(DefaultCategory.values.where((category) => category.type == CategoryType.income), hasLength(14));
      expect(DefaultCategory.values.where((category) => category.type == CategoryType.expense), hasLength(30));
      expect(repository.categories[DefaultCategory.miscellaneousId]!.type, CategoryType.expense);
    });

    test('every default uses a catalog category icon in its color, with a unique id', () {
      for (final category in DefaultCategory.values) {
        final icon = AppIcons.of(category.icon);
        expect(icon?.group, AppIconGroup.category, reason: category.name);
        expect(category.color, icon!.color, reason: category.name);
      }
      expect(DefaultCategory.values.map((category) => category.id).toSet(), hasLength(DefaultCategory.values.length));
    });

    test('before the first download adds only the required ones and says it is waiting', () async {
      final waiting = await SeedDefaultCategories(repository)(_name, hasDownloaded: false);

      expect(waiting, isTrue);
      expect(repository.categories.keys, unorderedEquals(idsOf(DefaultCategory.required)));
      expect(repository.seededDefaultsVersion, 0);

      // Once the download brought nothing (a new user), the rest are added.
      expect(await SeedDefaultCategories(repository)(_name, hasDownloaded: true), isFalse);
      expect(repository.categories.keys, unorderedEquals(idsOf(DefaultCategory.values)));
    });

    test('an existing user gets the newer defaults once, except names they already use', () async {
      await repository.add(food()); // their own "Food", not the default
      final oldSalary = DefaultCategory.salary.toCategory('Salary');
      await repository.add(
        Category(
          id: oldSalary.id,
          type: oldSalary.type,
          name: 'Salary',
          icon: 'ic_income',
          color: color,
          isHidden: false,
        ),
      );
      final oldBills = DefaultCategory.bills.toCategory('Bills');
      await repository.add(
        Category(
          id: oldBills.id,
          type: oldBills.type,
          name: 'Bills',
          icon: 'ic_receipt',
          color: color,
          isHidden: false,
        ),
      );
      repository.edited.add(oldBills.id);
      String nameOf(DefaultCategory category) => category == DefaultCategory.food ? 'food' : _name(category);

      await SeedDefaultCategories(repository)(nameOf, hasDownloaded: true);

      expect(repository.categories.containsKey(DefaultCategory.food.id), isFalse);
      expect(repository.categories.containsKey(DefaultCategory.fuel.id), isTrue);
      expect(repository.categories, hasLength(DefaultCategory.values.length)); // their Food replaces the default
      // The untouched old default takes the new icon and color; the edited one keeps its own.
      expect(repository.categories[oldSalary.id]!.icon, DefaultCategory.salary.icon);
      expect(repository.categories[oldSalary.id]!.color, DefaultCategory.salary.color);
      expect(repository.categories[oldSalary.id]!.name, 'Salary');
      expect(repository.categories[oldBills.id]!.icon, 'ic_receipt');
      expect(repository.seededDefaultsVersion, DefaultCategory.listVersion);
    });

    test("defaults the user deleted don't come back", () async {
      await SeedDefaultCategories(repository)(_name, hasDownloaded: true);
      repository.categories.remove(DefaultCategory.fuel.id);
      repository.calls.clear();

      await SeedDefaultCategories(repository)(_name, hasDownloaded: true);

      expect(repository.categories.containsKey(DefaultCategory.fuel.id), isFalse);
      expect(repository.calls, isEmpty);
    });

    test('brings back a required one even when the list is current', () async {
      await SeedDefaultCategories(repository)(_name, hasDownloaded: true);
      repository.categories.remove(DefaultCategory.otherIncomeId);

      await SeedDefaultCategories(repository)(_name, hasDownloaded: true);

      expect(repository.categories.containsKey(DefaultCategory.otherIncomeId), isTrue);
    });
  });

  test('Other Income and Miscellaneous are protected like Earned Interest', () {
    expect(DefaultCategory.isProtected(DefaultCategory.otherIncomeId), isTrue);
    expect(DefaultCategory.isProtected(DefaultCategory.miscellaneousId), isTrue);
    expect(DefaultCategory.isProtected(DefaultCategory.salary.id), isFalse);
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
