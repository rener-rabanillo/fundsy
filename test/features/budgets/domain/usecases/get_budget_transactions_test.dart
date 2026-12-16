import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/budgets/domain/usecases/get_budget_transactions.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';

void main() {
  late FakeTransactionRepository transactions;
  late FakeAccountRepository accounts;
  late GetBudgetTransactions getBudgetTransactions;

  Transaction spend(String id, String accountId, DateTime at, {String categoryId = foodId}) => Transaction(
    id: id,
    accountId: accountId,
    categoryId: categoryId,
    occurredAt: at,
    description: 'Food',
    side: EntrySide.debit,
    amount: php(10000),
  );

  setUp(() {
    transactions = FakeTransactionRepository();
    accounts = FakeAccountRepository();
    for (final account in [wallet(), card(), savingsAsset()]) {
      accounts.accounts[account.id] = account;
    }
    getBudgetTransactions = GetBudgetTransactions(transactions, accounts);
  });

  test('keeps the category’s entries in the month on on-budget accounts only', () async {
    transactions.transactions.addAll([
      spend('cash-first-instant', walletId, DateTime(2026, 12)),
      spend('cash-last-day', walletId, DateTime(2026, 12, 31, 23, 59)),
      spend('credit-card', cardId, DateTime(2026, 12, 5)),
      spend('asset', savingsAssetId, DateTime(2026, 12, 6)),
      spend('next-month', walletId, DateTime(2027)),
      spend('previous-month', walletId, DateTime(2026, 11, 30, 23, 59)),
      spend('other-category', walletId, DateTime(2026, 12, 7), categoryId: salaryId),
    ]);

    final result = await getBudgetTransactions(foodId, YearMonth(2026, 12));

    expect(result.map((transaction) => transaction.id), ['cash-last-day', 'cash-first-instant']);
  });

  test('rejects an empty category id', () {
    expect(() => getBudgetTransactions(' ', YearMonth(2026, 12)), throwsArgumentError);
  });
}
