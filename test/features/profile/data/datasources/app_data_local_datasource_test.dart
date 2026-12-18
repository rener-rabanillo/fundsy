import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/categories/domain/usecases/seed_default_categories.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/profile/data/datasources/app_data_local_datasource.dart';
import 'package:fundsy/features/profile/data/repositories/app_data_repository_impl.dart';
import 'package:fundsy/features/profile/domain/usecases/reset_app_data.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/test_database.dart';

const _goalId = '01936f4e-0000-7000-8000-0000000000b1';
const _incomeId = '01936f4e-0000-7000-8000-0000000000c1';
const _lunchId = '01936f4e-0000-7000-8000-0000000000c2';

const _financialTables = [
  'categories',
  'accounts',
  'cash_accounts',
  'credit_accounts',
  'transactions',
  'transfers',
  'monthly_budget_allocations',
  'goals',
  'scheduled_transactions',
  'reminders',
  'notifications',
];

void main() {
  late TestStore store;
  late AppDataLocalDatasource datasource;

  /// Everything a user builds up: categories, accounts, income, spending, a
  /// transfer, budget funding and a funded goal.
  Future<void> fill() async {
    await store.categories.add(food());
    await store.categories.add(salary());
    for (final account in [wallet(), bank(), card()]) {
      await store.accounts.add(account);
    }
    Transaction entry(String id, String categoryId, EntrySide side, int amount) => Transaction(
      id: id,
      accountId: walletId,
      categoryId: categoryId,
      occurredAt: DateTime(2026, 12, 5),
      description: 'Entry',
      side: side,
      amount: php(amount),
    );
    await store.transactions.add(entry(_incomeId, salaryId, EntrySide.credit, 1000000));
    await store.transactions.add(entry(_lunchId, foodId, EntrySide.debit, 25000));
    await store.transactions.addTransfer(
      Transfer(
        id: '01936f4e-0000-7000-8000-0000000000d1',
        sourceTransactionId: '01936f4e-0000-7000-8000-0000000000d2',
        destinationTransactionId: '01936f4e-0000-7000-8000-0000000000d3',
        sourceAccountId: walletId,
        destinationAccountId: bankId,
        amount: php(10000),
        occurredAt: DateTime(2026, 12, 6),
        description: 'Transfer',
      ),
    );
    await store.goals.add(
      Goal(
        id: _goalId,
        name: 'Laptop',
        icon: 'ic_savings',
        color: color,
        targetAmount: php(600000),
        amountFunded: php(0),
      ),
    );
    final december = BudgetLocation(categoryId: foodId, month: YearMonth(2026, 12));
    await store.plan.moveFunds(from: const MoneyBagLocation(), to: december, amount: php(300000));
    await store.plan.moveFunds(from: const MoneyBagLocation(), to: const GoalLocation(_goalId), amount: php(100000));
  }

  /// As if every change so far had been uploaded.
  Future<void> uploaded() async => (await store.db).delete('sync_outbox');

  setUp(() async {
    store = TestStore();
    datasource = AppDataLocalDatasource(store.appDatabase);
    await fill();
  });

  tearDown(() => store.close());

  test('erases every financial record and queues a delete for each uploaded one', () async {
    await uploaded();

    await datasource.eraseFinancialData();

    for (final table in _financialTables) {
      expect(await store.count(table), 0, reason: table);
    }
    final operations = await store.rows('sync_outbox');
    expect(operations.every((row) => row['operation_type'] == 'delete'), isTrue);
    expect(await store.pendingOperation('transaction', _lunchId), 'delete');
    expect(await store.pendingOperation('account', walletId), 'delete');
    expect(await store.pendingOperation('category', foodId), 'delete');
    expect(await store.pendingOperation('goal', _goalId), 'delete');
    expect(await store.count('sync_outbox', where: "entity_type = 'budget_allocation'"), 1);
    expect(await store.count('sync_outbox', where: "entity_type = 'transfer'"), 1);
  });

  test('records never uploaded just drop out of the outbox', () async {
    await datasource.eraseFinancialData();

    expect(await store.count('sync_outbox'), 0);
  });

  test('keeps the profile', () async {
    final before = await store.count('profile');

    await datasource.eraseFinancialData();

    expect(await store.count('profile'), before);
  });

  test('ResetAppData leaves the full default category list and nothing else', () async {
    await uploaded();
    final reset = ResetAppData(AppDataRepositoryImpl(datasource), SeedDefaultCategories(store.categories));

    await reset((category) => category.name);

    final ids = (await store.categories.getAll()).map((category) => category.id);
    expect(ids, unorderedEquals(DefaultCategory.values.map((category) => category.id)));
    expect(await store.count('accounts'), 0);
    expect(await store.count('transactions'), 0);
  });
}
