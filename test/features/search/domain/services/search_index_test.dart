import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/search/domain/entities/search_result.dart';
import 'package:fundsy/features/search/domain/services/search_index.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';

import '../../../../helpers/fixtures.dart';

const _goalId = '01936f4e-0000-7000-8000-0000000000b1';

SingleEntry _transaction(
  String id, {
  required String description,
  required int amount,
  required DateTime at,
  String? categoryId = foodId,
  String accountId = walletId,
  EntrySide side = EntrySide.debit,
  String? note,
}) => SingleEntry(
  Transaction(
    id: '01936f4e-0000-7000-8000-0000000000$id',
    accountId: accountId,
    categoryId: categoryId,
    occurredAt: at,
    description: description,
    side: side,
    amount: php(amount),
    note: note,
  ),
);

void main() {
  final lunch = _transaction(
    'c1',
    description: 'Lunch at Jollibee',
    amount: 125050,
    at: DateTime(2026, 12, 8, 12, 30),
    note: 'with the team',
  );
  final groceries = _transaction('c2', description: 'Groceries', amount: 300000, at: DateTime(2026, 12, 9, 18, 5));
  final pay = _transaction(
    'c3',
    description: '',
    amount: 5000000,
    at: DateTime(2026, 11, 30, 9),
    categoryId: salaryId,
    accountId: bankId,
    side: EntrySide.credit,
  );
  final transfer = TransferEntry(
    Transfer(
      id: '01936f4e-0000-7000-8000-0000000000d1',
      sourceTransactionId: '01936f4e-0000-7000-8000-0000000000d2',
      destinationTransactionId: '01936f4e-0000-7000-8000-0000000000d3',
      sourceAccountId: bankId,
      destinationAccountId: walletId,
      amount: php(200000),
      occurredAt: DateTime(2026, 12, 1, 8),
      description: '',
    ),
  );
  final phone = Goal(
    id: _goalId,
    name: 'New Phone',
    icon: 'ic_phone',
    color: color,
    targetAmount: php(4500000),
    amountFunded: php(0),
  );

  final index = SearchIndex.build(
    accounts: [wallet(), bank(), card()],
    categories: [food(), salary()],
    goals: [phone],
    transactions: [lunch, groceries, pay, transfer],
  );

  List<String> titles(SearchResults results, SearchKind kind) => [for (final hit in results.of(kind)) hit.title];

  test('a blank query finds nothing', () {
    expect(index.search('  ').isEmpty, isTrue);
    expect(index.suggest(''), isEmpty);
  });

  test('names of accounts, categories and goals, case-insensitive', () {
    expect(titles(index.search('wALLet'), SearchKind.accounts), ['Wallet']);
    expect(titles(index.search('phone'), SearchKind.goals), ['New Phone']);
    expect(titles(index.search('salary'), SearchKind.categories), ['Salary']);
  });

  test('transactions match their description, note, category and account names', () {
    expect(titles(index.search('jollibee'), SearchKind.transactions), ['Lunch at Jollibee']);
    expect(titles(index.search('team'), SearchKind.transactions), ['Lunch at Jollibee']);
    // An untitled income is shown and found by its category.
    expect(titles(index.search('salary'), SearchKind.transactions), ['Salary']);
    // A transfer is found by either account.
    expect(titles(index.search('bank'), SearchKind.transactions), containsAll(['Transfer', 'Salary']));
  });

  test('every word must match, in any order', () {
    expect(titles(index.search('team lunch'), SearchKind.transactions), ['Lunch at Jollibee']);
    expect(index.search('lunch groceries').isEmpty, isTrue);
  });

  test('amounts with or without symbol, separators and decimals', () {
    for (final query in ['1250.50', '1,250.50', '₱1,250.50', '₱1250', '1,250']) {
      expect(titles(index.search(query), SearchKind.transactions), ['Lunch at Jollibee'], reason: query);
    }
    expect(titles(index.search('45,000'), SearchKind.goals), ['New Phone']);
  });

  test('dates and times in several spellings', () {
    for (final query in ['Dec 8', 'Dec. 8, 2026', 'December 8', '2026-12-08', '12/8/2026', '12:30', 'Tuesday']) {
      expect(titles(index.search(query), SearchKind.transactions), contains('Lunch at Jollibee'), reason: query);
    }
    expect(titles(index.search('6:05 PM'), SearchKind.transactions), ['Groceries']);
    expect(titles(index.search('november 30'), SearchKind.transactions), ['Salary']);
  });

  test('results span kinds, in kind order, best matches first', () {
    final results = index.search('food');
    expect(results.kinds, [SearchKind.categories, SearchKind.transactions]);
    // Transactions in Food, newest first.
    expect(titles(results, SearchKind.transactions), ['Groceries', 'Lunch at Jollibee']);
  });

  test('names starting with the query rank first', () {
    final index = SearchIndex.build(
      accounts: const [],
      categories: const [],
      goals: const [],
      transactions: [
        _transaction('e1', description: 'Coffee and lunch', amount: 100, at: DateTime(2026, 12, 9)),
        _transaction('e2', description: 'Lunch', amount: 100, at: DateTime(2026, 12, 1)),
      ],
    );
    expect(titles(index.search('lunch'), SearchKind.transactions), ['Lunch', 'Coffee and lunch']);
  });

  test('suggestions are distinct names, best first, with their kind', () {
    final suggestions = index.suggest('wal');
    expect(suggestions.first, const SearchSuggestion('Wallet', SearchKind.accounts));
    expect(suggestions.map((s) => s.text.toLowerCase()).toSet().length, suggestions.length);
    expect(index.suggest('o', limit: 3), hasLength(3));
  });
}
