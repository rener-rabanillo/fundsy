import 'package:flutter_test/flutter_test.dart';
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

  group('delete with a replacement', () {
    const groceriesId = '01936f4e-0000-7000-8000-0000000000b1';
    final december = YearMonth(2026, 12);
    final november = YearMonth(2026, 11);
    const groceries = Category(
      id: groceriesId,
      type: CategoryType.expense,
      name: 'Groceries',
      icon: 'ic_food',
      color: color,
      isHidden: false,
    );
    final spend = Transaction(
      id: '01936f4e-0000-7000-8000-0000000000c6',
      accountId: walletId,
      categoryId: foodId,
      occurredAt: DateTime(2026, 12, 3),
      description: 'Lunch',
      side: EntrySide.debit,
      amount: php(25000),
    );

    setUp(() async {
      for (final category in [food(), salary(), groceries]) {
        await store.categories.add(category);
      }
      await store.accounts.add(wallet());
      await store.transactions.add(_income(3000000));
      await store.transactions.add(spend);
    });

    Future<void> fund(String categoryId, YearMonth month, int amount) => store.plan.moveFunds(
      from: const MoneyBagLocation(),
      to: BudgetLocation(categoryId: categoryId, month: month),
      amount: php(amount),
    );

    test('without one, transactions block the delete', () async {
      expect(await store.categories.countTransactions(foodId), 1);
      await expectLater(store.categories.delete(foodId), throwsA(isA<DependencyException>()));
      expect(await store.categories.getById(foodId), isNotNull);
    });

    test('moves transactions and adds funding to the replacement month by month', () async {
      await fund(foodId, december, 500000);
      await fund(foodId, november, 100000);
      await fund(groceriesId, december, 200000);
      final bagBefore = await store.plan.getMoneyBag();

      await store.categories.delete(foodId, replacementId: groceriesId);

      expect(await store.categories.getById(foodId), isNull);
      expect((await store.transactions.getById(spend.id))!.categoryId, groceriesId);
      expect(await store.pendingOperation('transaction', spend.id), 'insert');
      expect((await store.budgets.getOne(groceriesId, december))!.amountFunded, php(700000));
      expect((await store.budgets.getOne(groceriesId, november))!.amountFunded, php(100000));
      expect(await store.count('monthly_budget_allocations'), 2);
      expect(await store.plan.getMoneyBag(), bagBefore, reason: 'funding moved, not released');
    });

    test('the replacement must be the same type', () async {
      await expectLater(
        store.categories.delete(foodId, replacementId: salaryId),
        throwsA(isA<RuleViolationException>()),
      );
      expect((await store.transactions.getById(spend.id))!.categoryId, foodId, reason: 'rolled back');
    });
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
}
