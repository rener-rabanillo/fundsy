import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/test_database.dart';

const _goalId = '01936f4e-0000-7000-8000-0000000000b1';
final _december = YearMonth(2026, 12);
final _food = BudgetLocation(categoryId: foodId, month: _december);

var _sequence = 0;

/// A standard transaction with a fresh id.
Transaction _tx(String accountId, String categoryId, EntrySide side, int amount) => Transaction(
  id: '01936f4e-0000-7000-8000-${(++_sequence).toString().padLeft(12, '0')}',
  accountId: accountId,
  categoryId: categoryId,
  occurredAt: DateTime(2026, 12, 5),
  description: 'Entry $_sequence',
  side: side,
  amount: php(amount),
);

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
}
