import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/test_database.dart';

const _billsId = '01936f4e-0000-7000-8000-0000000000a3';
const _giftsId = '01936f4e-0000-7000-8000-0000000000a4';

var _sequence = 0;

Transaction _tx(String accountId, String categoryId, EntrySide side, int amount, DateTime at) => Transaction(
  id: '01936f4e-0000-7000-8000-${(++_sequence).toString().padLeft(12, '0')}',
  accountId: accountId,
  categoryId: categoryId,
  occurredAt: at,
  description: 'Entry $_sequence',
  side: side,
  amount: php(amount),
);

Category _expense(String id, String name, {bool hidden = false}) =>
    Category(id: id, type: CategoryType.expense, name: name, icon: 'ic_food', color: color, isHidden: hidden);

void main() {
  late TestStore store;
  final december = YearMonth(2026, 12);

  setUp(() async {
    store = TestStore();
    for (final category in [food(), salary(), _expense(_billsId, 'Bills'), _expense(_giftsId, 'Gifts', hidden: true)]) {
      await store.categories.add(category);
    }
    for (final account in [wallet(), bank(), card(), savingsAsset()]) {
      await store.accounts.add(account);
    }
  });

  tearDown(() => store.close());

  test('spent = debits − refunds on on-budget accounts, within the month only', () async {
    await store.transactions.add(_tx(walletId, salaryId, EntrySide.credit, 5000000, DateTime(2026, 12, 1)));
    await store.transactions.add(_tx(walletId, foodId, EntrySide.debit, 30000, DateTime(2026, 12, 1))); // first instant
    await store.transactions.add(_tx(bankId, foodId, EntrySide.debit, 20000, DateTime(2026, 12, 31, 23, 59, 59)));
    await store.transactions.add(_tx(cardId, foodId, EntrySide.debit, 25000, DateTime(2026, 12, 10))); // credit: off
    await store.transactions.add(_tx(walletId, foodId, EntrySide.credit, 5000, DateTime(2026, 12, 15))); // refund
    await store.transactions.add(_tx(savingsAssetId, foodId, EntrySide.debit, 70000, DateTime(2026, 12, 15))); // off
    await store.transactions.add(_tx(walletId, foodId, EntrySide.debit, 90000, DateTime(2027, 1, 1))); // next month
    await store.transactions.add(_tx(walletId, foodId, EntrySide.debit, 80000, DateTime(2026, 11, 30, 23, 59)));
    await store.plan.moveFunds(
      from: const MoneyBagLocation(),
      to: BudgetLocation(categoryId: foodId, month: december),
      amount: php(60000),
    );
    await store.plan.createBudget(categoryId: _billsId, month: december, amount: php(0));

    final budgets = {for (final budget in await store.budgets.getForMonth(december)) budget.categoryId: budget};
    final food = budgets[foodId]!;
    expect(food.amountSpent, php(45000));
    expect(food.amountFunded, php(60000));
    expect(food.carryOver, php(0), reason: 'November was before the budget was added');
    expect(food.totalBudget, php(60000));
    expect(food.amountRemaining, php(15000));
    expect(food.isOverspent, isFalse);
    expect(budgets[_billsId]!.amountSpent, php(0));
    expect(budgets.containsKey(salaryId), isFalse, reason: 'income categories have no budget');
  });

  test('carry-over = all earlier funding − all earlier spending; later months are ignored', () async {
    Future<void> fund(YearMonth month, int amount) => store.plan.moveFunds(
      from: const MoneyBagLocation(),
      to: BudgetLocation(categoryId: foodId, month: month),
      amount: php(amount),
    );
    await store.transactions.add(_tx(walletId, salaryId, EntrySide.credit, 5000000, DateTime(2026, 9, 1)));
    await fund(YearMonth(2026, 10), 100000);
    await fund(YearMonth(2026, 11), 50000);
    await fund(YearMonth(2027, 1), 70000);
    await store.transactions.add(_tx(walletId, foodId, EntrySide.debit, 40000, DateTime(2026, 10, 5)));
    await store.transactions.add(_tx(bankId, foodId, EntrySide.debit, 30000, DateTime(2026, 11, 5)));
    await store.transactions.add(_tx(cardId, foodId, EntrySide.debit, 45000, DateTime(2026, 11, 8))); // credit: off
    await store.transactions.add(_tx(walletId, foodId, EntrySide.credit, 5000, DateTime(2026, 11, 6))); // refund
    await store.transactions.add(_tx(savingsAssetId, foodId, EntrySide.debit, 99000, DateTime(2026, 11, 7))); // off
    await store.transactions.add(_tx(walletId, foodId, EntrySide.debit, 10000, DateTime(2026, 12, 2)));

    final food = (await store.budgets.getOne(foodId, december))!;
    expect(food.amountFunded, php(0));
    expect(food.carryOver, php(85000)); // 150000 funded − 65000 spent
    expect(food.totalBudget, php(85000));
    expect(food.amountSpent, php(10000));
    expect(food.amountRemaining, php(75000));
    expect(food.isOverspent, isFalse);

    final october = (await store.budgets.getOne(foodId, YearMonth(2026, 10)))!;
    expect(october.carryOver, php(0), reason: 'the first instant of the month is not carried over');
  });

  test('a budget starts in the month it is added: earlier spending is not charged, later overspending is', () async {
    final november = YearMonth(2026, 11);
    final january = YearMonth(2027, 1);
    await store.transactions.add(_tx(walletId, foodId, EntrySide.debit, 500000, DateTime(2026, 10, 5)));
    expect((await store.budgets.getOne(foodId, december))!.carryOver, php(0), reason: 'not a budget yet');

    await store.plan.createBudget(categoryId: foodId, month: november, amount: php(0));
    await store.transactions.add(_tx(walletId, foodId, EntrySide.debit, 7000, DateTime(2026, 11, 1)));

    expect((await store.budgets.getOne(foodId, november))!.carryOver, php(0));
    expect((await store.budgets.getOne(foodId, december))!.carryOver, php(-7000));
    expect((await store.budgets.getOne(foodId, january))!.carryOver, php(-7000));
  });

  test('budgets of hidden categories stay listed, marked hidden', () async {
    for (final id in [foodId, _billsId, _giftsId]) {
      await store.plan.createBudget(categoryId: id, month: december, amount: php(0));
    }
    final listed = await store.budgets.getForMonth(december);
    expect(listed.map((budget) => budget.categoryName), ['Bills', 'Food', 'Gifts']);
    expect(listed.map((budget) => budget.categoryIsHidden), [false, false, true]);

    await store.transactions.add(_tx(walletId, _giftsId, EntrySide.debit, 1000, DateTime(2026, 12, 20)));
    final gifts = (await store.budgets.getOne(_giftsId, december))!;
    expect(gifts.amountSpent, php(1000));
    expect(await store.budgets.getOne(salaryId, december), isNull, reason: 'income categories have no budget');
  });

  test('lists only the budgets added by that month, which carry over to later months', () async {
    final november = YearMonth(2026, 11);
    expect(await store.budgets.getForMonth(december), isEmpty, reason: 'categories are not budgets by themselves');

    await store.plan.createBudget(categoryId: foodId, month: november, amount: php(0));
    await store.plan.createBudget(categoryId: _billsId, month: december, amount: php(0));

    expect((await store.budgets.getForMonth(november)).map((budget) => budget.categoryId), [foodId]);
    expect((await store.budgets.getForMonth(december)).map((budget) => budget.categoryId), [_billsId, foodId]);
    expect((await store.budgets.getForMonth(YearMonth(2027, 3))), hasLength(2));
  });
}
