import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Color;
import 'package:fundsy/features/categories/data/datasources/category_local_datasource.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/test_database.dart';

Transaction _income(int amount) => Transaction(
  id: '01936f4e-0000-7000-8000-0000000000c5',
  accountId: walletId,
  categoryId: salaryId,
  occurredAt: DateTime(2026, 12, 1),
  description: 'Salary',
  side: EntrySide.credit,
  amount: php(amount),
);

void main() {
  late TestStore store;

  setUp(() => store = TestStore());
  tearDown(() => store.close());

  test('round-trips and lists by type, then name ignoring case', () async {
    await store.categories.add(food());
    await store.categories.add(salary());
    await store.categories.add(
      const Category(
        id: '01936f4e-0000-7000-8000-0000000000a3',
        type: CategoryType.expense,
        name: 'bills',
        icon: 'ic_bills',
        color: color,
        isHidden: false,
      ),
    );

    final all = await store.categories.getAll();
    expect(all.map((category) => category.name), ['bills', 'Food', 'Salary']);
    final restored = (await store.categories.getById(foodId))!;
    expect((restored.type, restored.icon, restored.color), (CategoryType.expense, 'ic_food', color));
    expect(await store.pendingOperation('category', foodId), 'insert');
  });

  test('update renames, hide toggles, and the type can’t change', () async {
    await store.categories.add(food());
    await store.categories.update(
      const Category(
        id: foodId,
        type: CategoryType.expense,
        name: 'Groceries',
        icon: 'ic_food',
        color: color,
        isHidden: false,
      ),
    );
    await store.categories.hide(foodId, true);

    final updated = (await store.categories.getById(foodId))!;
    expect((updated.name, updated.isHidden), ('Groceries', true));
    await expectLater(
      () => store.categories.update(
        const Category(id: foodId, type: CategoryType.income, name: 'X', icon: 'i', color: color, isHidden: false),
      ),
      throwsA(isA<RuleViolationException>()),
    );
    await expectLater(() => store.categories.update(salary()), throwsStateError);
  });

  test('delete removes its budget allocations, returning the funds to the money bag', () async {
    await store.categories.add(food());
    await store.categories.add(salary());
    await store.accounts.add(wallet());
    await store.transactions.add(
      // Income into a cash account fills the money bag.
      _income(3000000),
    );
    await store.plan.moveFunds(
      from: const MoneyBagLocation(),
      to: BudgetLocation(categoryId: foodId, month: YearMonth(2026, 12)),
      amount: php(500000),
    );
    expect(await store.plan.getMoneyBag(), php(2500000));

    await store.categories.delete(foodId);

    expect(await store.categories.getById(foodId), isNull);
    expect(await store.count('monthly_budget_allocations'), 0);
    expect(await store.plan.getMoneyBag(), php(3000000));
  });

  test('transactions block the delete, so the category is hidden instead', () async {
    await store.categories.add(food());
    await store.categories.add(salary());
    await store.accounts.add(wallet());
    await store.transactions.add(_income(3000000));
    await store.transactions.add(
      Transaction(
        id: '01936f4e-0000-7000-8000-0000000000c6',
        accountId: walletId,
        categoryId: foodId,
        occurredAt: DateTime(2026, 12, 3),
        description: 'Lunch',
        side: EntrySide.debit,
        amount: php(25000),
      ),
    );

    expect(await store.categories.countTransactions(foodId), 1);
    await expectLater(store.categories.delete(foodId), throwsA(isA<DependencyException>()));
    expect(await store.categories.getById(foodId), isNotNull);
  });

  test('addMissing inserts only the new ids, each with an outbox row', () async {
    await store.categories.add(food());
    final renamed = food();
    final fresh = salary();

    await store.categories.addMissing([
      Category(id: renamed.id, type: renamed.type, name: 'Changed', icon: renamed.icon, color: color, isHidden: false),
      fresh,
    ]);

    expect((await store.categories.getById(foodId))!.name, 'Food', reason: 'existing rows are left alone');
    expect((await store.categories.getById(salaryId))!.name, 'Salary');
    expect(await store.pendingOperation('category', salaryId), 'insert');
    expect(await store.count('categories'), 2);
  });

  test('addMissing stamps the new rows as never edited, so any real edit wins a sync conflict', () async {
    await store.categories.addMissing([salary()]);

    final row = (await store.rows('categories')).single;
    expect(row['updated_at'], CategoryLocalDatasource.neverEdited);
    expect(row['updated_at'], '1970-01-01T00:00:00.000Z');
    final payload = (await store.rows('sync_outbox')).single['payload'] as String;
    expect(payload, contains('"updated_at":"1970-01-01T00:00:00.000Z"'));
  });

  test('addMissing records the default list version on this device only', () async {
    expect(await store.categories.defaultsVersion(), 0);

    await store.categories.addMissing([], defaultsVersion: 2);

    expect(await store.categories.defaultsVersion(), 2);
    expect(await store.count('sync_outbox'), 0);
  });

  test('restyleUntouched gives never-edited rows the new icon and keeps them never edited', () async {
    await store.categories.addMissing([salary()]);
    await store.categories.add(food()); // edited by the user: a real timestamp
    Category restyled(Category category) => Category(
      id: category.id,
      type: category.type,
      name: 'Ignored',
      icon: 'cat_salary',
      color: const Color(0xFF2E9E5B),
      isHidden: false,
    );

    await store.categories.restyleUntouched([restyled(salary()), restyled(food())]);

    final salaryRow = (await store.rows('categories')).firstWhere((row) => row['icon'] == 'cat_salary');
    expect(salaryRow['updated_at'], CategoryLocalDatasource.neverEdited);
    expect(salaryRow['name'], 'Salary', reason: 'only the icon and color change');
    expect(salaryRow['version'], 1);
    expect((await store.categories.getById(foodId))!.icon, 'ic_food');
    final payloads = [for (final row in await store.rows('sync_outbox')) row['payload'] as String];
    expect(payloads.where((payload) => payload.contains('"icon":"cat_salary"')), isNotEmpty);
  });
}
