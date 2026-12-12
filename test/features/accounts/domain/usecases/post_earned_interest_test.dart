import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/usecases/post_earned_interest.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/test_database.dart';

CashAccount _savings({bool enabled = true}) => CashAccount(
  id: bankId,
  name: 'Bank',
  icon: 'ic_bank',
  color: color,
  balance: php(0),
  earnedInterest: EarnedInterest(
    annualInterestRate: Fixed.parse('3.65'),
    withholdingTax: Fixed.parse('20'),
    requiredDailyBalance: php(0),
    dayCountConvention: DayCountConvention.actual365,
    payoutCycle: Frequency.monthly,
    startDate: DateTime(2026, 12, 1),
    categoryId: salaryId,
    isEnabled: enabled,
  ),
);

void main() {
  late TestStore store;
  late PostEarnedInterest postInterest;

  setUp(() async {
    store = TestStore();
    postInterest = PostEarnedInterest(store.accounts, store.transactions, currency);
    await store.categories.add(salary());
  });

  tearDown(() => store.close());

  Future<List<Transaction>> interestRows() async => [
    for (final t in await store.transactions.getAll(accountId: bankId))
      if (t.automation?.type == AutomationType.earnedInterest) t,
  ];

  test('posts each ended period once, compounding, as income-categorized credits', () async {
    await store.accounts.add(_savings(), openingBalance: php(10000000), openingDate: DateTime(2026, 12, 1));

    expect(await postInterest(DateTime(2027, 1, 15)), 1);
    expect(await postInterest(DateTime(2027, 1, 15)), 0);
    expect(await postInterest(DateTime(2027, 2, 1)), 1);

    final posted = await interestRows();
    expect(posted.map((t) => t.amount), unorderedEquals([php(24800), php(24862)]));
    expect(posted.map((t) => t.occurredAt), unorderedEquals([DateTime(2027, 1, 1), DateTime(2027, 2, 1)]));
    for (final transaction in posted) {
      expect(transaction.categoryId, salaryId);
      expect(transaction.side, EntrySide.credit);
      expect(transaction.description, earnedInterestDescription);
    }
    expect((await store.accounts.getById(bankId))!.balance, php(10000000 + 24800 + 24862));
  });

  test('nothing posts while paused or closed', () async {
    await store.accounts.add(
      _savings(enabled: false),
      openingBalance: php(10000000),
      openingDate: DateTime(2026, 12, 1),
    );
    expect(await postInterest(DateTime(2027, 2, 1)), 0);

    await store.accounts.update(_savings());
    await store.accounts.close(bankId, true);
    expect(await postInterest(DateTime(2027, 2, 1)), 0);
    expect(await interestRows(), isEmpty);
  });
}
