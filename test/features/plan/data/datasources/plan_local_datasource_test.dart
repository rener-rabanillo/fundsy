import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/test_database.dart';

const _goalId = '01936f4e-0000-7000-8000-0000000000b1';
const _billsId = '01936f4e-0000-7000-8000-0000000000a3';
final _december = YearMonth(2026, 12);
final _food = BudgetLocation(categoryId: foodId, month: _december);

var _sequence = 0;

/// A standard transaction with a fresh id.
Transaction _tx(String accountId, String categoryId, EntrySide side, int amount, {DateTime? on}) => Transaction(
  id: '01936f4e-0000-7000-8000-${(++_sequence).toString().padLeft(12, '0')}',
  accountId: accountId,
  categoryId: categoryId,
  occurredAt: on ?? DateTime(2026, 12, 5),
  description: 'Entry $_sequence',
  side: side,
  amount: php(amount),
);

Future<List<Map<String, Object?>>> _allocationsByMonth(TestStore store) async =>
    [...await store.rows('monthly_budget_allocations')]
      ..sort((a, b) => (a['month']! as String).compareTo(b['month']! as String));

void main() {
  late TestStore store;

  setUp(() async {
    store = TestStore();
    await store.categories.add(food());
    await store.categories.add(salary());
    for (final account in [wallet(), bank(), card(), savingsAsset()]) {
      await store.accounts.add(account);
    }
    await store.goals.add(
      Goal(
        id: _goalId,
        name: 'Laptop',
        icon: 'ic_savings',
        color: color,
        targetAmount: php(6000000),
        amountFunded: php(0),
      ),
    );
  });

  tearDown(() => store.close());

  test('the money bag counts income and opening balances in on-budget cash accounts only', () async {
    await store.accounts.add(
      CashAccount(
        id: '01936f4e-0000-7000-8000-000000000007',
        name: 'Piggy bank',
        icon: 'ic_wallet',
        color: color,
        balance: php(0),
      ),
      openingBalance: php(100000),
    );
    await store.transactions.add(_tx(walletId, salaryId, EntrySide.credit, 3000000)); // counts
    await store.transactions.add(_tx(walletId, foodId, EntrySide.credit, 20000)); // refund: not income
    await store.transactions.add(_tx(walletId, foodId, EntrySide.debit, 50000)); // spending: budget, not bag
    await store.transactions.add(_tx(cardId, salaryId, EntrySide.credit, 70000)); // credit account: excluded
    await store.transactions.add(_tx(savingsAssetId, salaryId, EntrySide.credit, 90000)); // off-budget
    // Between two on-budget accounts: uncategorized, the bag doesn't change.
    await store.transactions.addTransfer(
      Transfer(
        id: '01936f4e-0000-7000-8000-0000000000d1',
        sourceTransactionId: '01936f4e-0000-7000-8000-0000000000d2',
        destinationTransactionId: '01936f4e-0000-7000-8000-0000000000d3',
        sourceAccountId: walletId,
        destinationAccountId: bankId,
        amount: php(400000),
        occurredAt: DateTime(2026, 12, 6),
        description: 'Transfer',
      ),
    );
    // Entering the budget from an asset: income on the cash leg, so it counts.
    await store.transactions.addTransfer(
      Transfer(
        id: '01936f4e-0000-7000-8000-0000000000e1',
        sourceTransactionId: '01936f4e-0000-7000-8000-0000000000e2',
        destinationTransactionId: '01936f4e-0000-7000-8000-0000000000e3',
        sourceAccountId: savingsAssetId,
        destinationAccountId: walletId,
        amount: php(250000),
        occurredAt: DateTime(2026, 12, 7),
        description: 'Transfer',
        categoryId: salaryId,
      ),
    );

    // 1,000.00 opening + 30,000.00 salary + 2,500.00 from the asset.
    expect(await store.plan.getMoneyBag(), php(3350000));
  });

  test('moves funds bag → budget → goal → bag, recording each step', () async {
    await store.transactions.add(_tx(walletId, salaryId, EntrySide.credit, 1000000));

    await store.plan.moveFunds(from: const MoneyBagLocation(), to: _food, amount: php(600000));
    await store.plan.moveFunds(from: const MoneyBagLocation(), to: _food, amount: php(100000));
    expect(await store.count('monthly_budget_allocations'), 1, reason: 'a second deposit tops up the same row');
    expect(await store.plan.getMoneyBag(), php(300000));

    await store.plan.moveFunds(from: _food, to: const GoalLocation(_goalId), amount: php(200000));
    expect((await store.goals.getById(_goalId))!.amountFunded, php(200000));
    expect((await store.rows('monthly_budget_allocations')).single['amount_funded'], 500000);

    await store.plan.moveFunds(from: const GoalLocation(_goalId), to: const MoneyBagLocation(), amount: php(200000));
    expect(await store.plan.getMoneyBag(), php(500000));
    expect(await store.pendingOperation('goal', _goalId), 'insert');
  });

  test('refuses to move more than a location holds', () async {
    await store.transactions.add(_tx(walletId, salaryId, EntrySide.credit, 1000));

    await expectLater(
      () => store.plan.moveFunds(from: const MoneyBagLocation(), to: _food, amount: php(1001)),
      throwsA(isA<InsufficientFundsException>()),
    );
    await expectLater(
      () => store.plan.moveFunds(from: _food, to: const MoneyBagLocation(), amount: php(1)),
      throwsA(isA<InsufficientFundsException>()),
    );
    await expectLater(
      () => store.plan.moveFunds(from: const GoalLocation(_goalId), to: _food, amount: php(1)),
      throwsA(isA<InsufficientFundsException>()),
    );
  });

  test('a failed deposit rolls back the withdrawal', () async {
    await store.transactions.add(_tx(walletId, salaryId, EntrySide.credit, 1000000));
    await store.plan.moveFunds(from: const MoneyBagLocation(), to: _food, amount: php(400000));

    await expectLater(
      () => store.plan.moveFunds(
        from: _food,
        to: BudgetLocation(categoryId: salaryId, month: _december),
        amount: php(100000),
      ),
      throwsA(isA<RuleViolationException>()),
    );
    await expectLater(
      () => store.plan.moveFunds(
        from: _food,
        to: const GoalLocation('01936f4e-0000-7000-8000-0000000000bf'),
        amount: php(100000),
      ),
      throwsStateError,
    );

    expect((await store.rows('monthly_budget_allocations')).single['amount_funded'], 400000);
    expect(await store.plan.getMoneyBag(), php(600000));
  });

  test('deleting a goal returns its funding to the money bag', () async {
    await store.transactions.add(_tx(walletId, salaryId, EntrySide.credit, 1000000));
    await store.plan.moveFunds(from: const MoneyBagLocation(), to: const GoalLocation(_goalId), amount: php(300000));
    await store.goals.delete(_goalId);

    expect(await store.plan.getMoneyBag(), php(1000000));
  });

  group('createBudget', () {
    test('starts a budget funded from the money bag, or with nothing', () async {
      await store.transactions.add(_tx(walletId, salaryId, EntrySide.credit, 100000));

      await store.plan.createBudget(categoryId: foodId, month: _december, amount: php(40000));

      final row = (await store.rows('monthly_budget_allocations')).single;
      expect(row['amount_funded'], 40000);
      expect(row['month'], '2026-12');
      expect(await store.plan.getMoneyBag(), php(60000));
      expect(await store.count('sync_outbox', where: "entity_type = 'budget_allocation'"), 1);

      await store.categories.add(
        const Category(
          id: _billsId,
          type: CategoryType.expense,
          name: 'Bills',
          icon: 'cat_bills',
          color: color,
          isHidden: false,
        ),
      );
      await store.plan.createBudget(categoryId: _billsId, month: _december, amount: php(0));
      expect(await store.count('monthly_budget_allocations'), 2);
      expect(await store.plan.getMoneyBag(), php(60000));
    });

    test('refuses more than the money bag holds, leaving nothing behind', () async {
      await store.transactions.add(_tx(walletId, salaryId, EntrySide.credit, 1000));

      await expectLater(
        store.plan.createBudget(categoryId: foodId, month: _december, amount: php(1001)),
        throwsA(isA<InsufficientFundsException>()),
      );
      expect(await store.count('monthly_budget_allocations'), 0);
    });

    test('refuses a category that already has a budget by that month, or an income category', () async {
      await store.plan.createBudget(categoryId: foodId, month: YearMonth(2026, 11), amount: php(0));

      await expectLater(
        store.plan.createBudget(categoryId: foodId, month: _december, amount: php(0)),
        throwsA(isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.budgetExists)),
      );
      await expectLater(
        store.plan.createBudget(categoryId: salaryId, month: _december, amount: php(0)),
        throwsA(isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.onlyExpenseBudgets)),
      );
      // An earlier month is still free.
      await store.plan.createBudget(categoryId: foodId, month: YearMonth(2026, 10), amount: php(0));
      expect(await store.count('monthly_budget_allocations'), 2);
    });
  });

  group('removeBudget', () {
    final october = YearMonth(2026, 10);
    final november = YearMonth(2026, 11);
    final january = YearMonth(2027, 1);

    /// Income 1,000.00; food funded 200.00 in October, 100.00 in November and
    /// 300.00 in December; 50.00 spent in October and 10.00 in November.
    Future<void> fundFood() async {
      await store.transactions.add(_tx(walletId, salaryId, EntrySide.credit, 100000));
      await store.plan.createBudget(categoryId: foodId, month: october, amount: php(20000));
      await store.plan.moveFunds(
        from: const MoneyBagLocation(),
        to: BudgetLocation(categoryId: foodId, month: november),
        amount: php(10000),
      );
      await store.plan.moveFunds(from: const MoneyBagLocation(), to: _food, amount: php(30000));
      await store.transactions.add(_tx(walletId, foodId, EntrySide.debit, 5000, on: DateTime(2026, 10, 10)));
      await store.transactions.add(_tx(walletId, foodId, EntrySide.debit, 1000, on: DateTime(2026, 11, 3)));
      expect(await store.plan.getMoneyBag(), php(40000));
    }

    test('is refused while the month has transactions', () async {
      await fundFood();

      await expectLater(
        store.plan.removeBudget(foodId, november),
        throwsA(
          isA<RuleViolationException>()
              .having((e) => e.code, 'code', AppErrorCode.budgetHasTransactions)
              .having((e) => e.args['count'], 'count', 1),
        ),
      );
      expect(await store.count('monthly_budget_allocations'), 3);
      expect(await store.plan.getMoneyBag(), php(40000));
    });

    test('ends the budget from the month on, keeps earlier months and returns the leftover', () async {
      await fundFood();

      // Carry-over into December: 300.00 funded − 60.00 spent = 240.00.
      final returned = await store.plan.removeBudget(foodId, _december);

      expect(returned, php(54000), reason: 'December’s 300.00 plus the 240.00 leftover');
      expect(await store.plan.getMoneyBag(), php(94000));
      final rows = await _allocationsByMonth(store);
      expect(rows.map((r) => r['month']), ['2026-10', '2026-11', '2026-12']);
      expect(rows.last, containsPair('ends_budget', 1));
      expect(rows.last, containsPair('amount_funded', 0));
      expect(rows.last, containsPair('amount_released', 24000));

      final novemberBudget = (await store.budgets.getForMonth(november)).single;
      expect(novemberBudget.amountFunded, php(10000));
      expect(novemberBudget.carryOver, php(15000));
      expect(await store.budgets.getForMonth(_december), isEmpty);
      expect(await store.budgets.getForMonth(january), isEmpty);
      expect(await store.categories.countTransactions(foodId), 2);
      await expectLater(store.plan.removeBudget(foodId, _december), throwsStateError);
    });

    test('adding it again later starts a fresh carry-over', () async {
      await fundFood();
      await store.plan.removeBudget(foodId, _december);

      await store.plan.createBudget(categoryId: foodId, month: january, amount: php(10000));

      final budget = (await store.budgets.getForMonth(january)).single;
      expect(budget.amountFunded, php(10000));
      expect(budget.carryOver, php(0));
      expect(await store.plan.getMoneyBag(), php(84000));
    });

    test('adding it again in the removal month reuses the end row', () async {
      await fundFood();
      await store.plan.removeBudget(foodId, _december);

      await store.plan.createBudget(categoryId: foodId, month: _december, amount: php(5000));

      expect(await store.count('monthly_budget_allocations'), 3);
      final budget = (await store.budgets.getForMonth(_december)).single;
      expect(budget.amountFunded, php(5000));
      expect(budget.carryOver, php(0), reason: 'the leftover already went back');
      expect(await store.plan.getMoneyBag(), php(89000));

      // Removing it again returns only the new funding.
      expect(await store.plan.removeBudget(foodId, _december), php(5000));
      expect(await store.plan.getMoneyBag(), php(94000));
      final end = (await _allocationsByMonth(store)).last;
      expect(end, containsPair('amount_released', 24000));
    });

    test('removing it from an earlier month takes later months too, without returning twice', () async {
      await store.transactions.add(_tx(walletId, salaryId, EntrySide.credit, 100000));
      await store.plan.createBudget(categoryId: foodId, month: october, amount: php(20000));
      await store.plan.moveFunds(
        from: const MoneyBagLocation(),
        to: BudgetLocation(categoryId: foodId, month: november),
        amount: php(10000),
      );
      await store.plan.moveFunds(from: const MoneyBagLocation(), to: _food, amount: php(30000));
      await store.transactions.add(_tx(walletId, foodId, EntrySide.debit, 5000, on: DateTime(2026, 10, 10)));

      // December: its 300.00 plus the 250.00 leftover.
      expect(await store.plan.removeBudget(foodId, _december), php(55000));
      expect(await store.plan.getMoneyBag(), php(95000));

      // November: its 100.00 and October’s 150.00 leftover were already in
      // December’s leftover, so nothing more comes back.
      expect(await store.plan.removeBudget(foodId, november), php(0));
      expect(await store.plan.getMoneyBag(), php(95000));
      final rows = await _allocationsByMonth(store);
      expect(rows.map((r) => r['month']), ['2026-10', '2026-11']);
      expect(rows.last, containsPair('ends_budget', 1));
      expect(rows.last, containsPair('amount_released', 15000));
      expect((await store.budgets.getForMonth(october)).single.amountFunded, php(20000));
      expect(await store.budgets.getForMonth(november), isEmpty);
    });

    test('a budget without earlier months goes away completely', () async {
      await store.transactions.add(_tx(walletId, salaryId, EntrySide.credit, 100000));
      await store.plan.createBudget(categoryId: foodId, month: _december, amount: php(30000));

      expect(await store.plan.removeBudget(foodId, _december), php(30000));
      expect(await store.count('monthly_budget_allocations'), 0);
      expect(await store.plan.getMoneyBag(), php(100000));
    });
  });
}
