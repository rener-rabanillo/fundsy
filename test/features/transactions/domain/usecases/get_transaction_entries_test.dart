import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';
import 'package:fundsy/features/transactions/domain/usecases/get_transaction_entries.dart';
import 'package:fundsy/features/transactions/domain/usecases/get_transaction_entry.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';

Transaction tx(
  String id,
  DateTime at, {
  String accountId = walletId,
  String? categoryId = foodId,
  TransactionKind kind = TransactionKind.standard,
  EntrySide side = EntrySide.debit,
  int amount = 1000,
}) => Transaction(
  id: id,
  accountId: accountId,
  categoryId: categoryId,
  kind: kind,
  occurredAt: at,
  description: id,
  side: side,
  amount: php(amount),
);

/// Adds a transfer and its two legs to [repository].
void addTransfer(FakeTransactionRepository repository, String id, DateTime at, {int amount = 5000}) {
  repository.transactions.addAll([
    tx('$id-s', at, categoryId: null, kind: TransactionKind.transfer, amount: amount),
    tx(
      '$id-d',
      at,
      accountId: bankId,
      categoryId: null,
      kind: TransactionKind.transfer,
      side: EntrySide.credit,
      amount: amount,
    ),
  ]);
  repository.transfers.add(
    Transfer(
      id: id,
      sourceTransactionId: '$id-s',
      destinationTransactionId: '$id-d',
      sourceAccountId: walletId,
      destinationAccountId: bankId,
      amount: php(amount),
      occurredAt: at,
      description: 'Transfer from Wallet to Bank',
    ),
  );
}

void main() {
  late FakeTransactionRepository repository;
  late GetTransactionEntries getEntries;

  setUp(() {
    repository = FakeTransactionRepository();
    getEntries = GetTransactionEntries(repository);
    repository.transactions.addAll([
      tx('lunch', DateTime(2026, 12, 9, 12), amount: 25000),
      tx('salary', DateTime(2026, 12, 5, 9), categoryId: salaryId, side: EntrySide.credit, amount: 3000000),
      tx('card', DateTime(2026, 11, 20, 18), accountId: cardId, amount: 120000),
    ]);
    addTransfer(repository, 'move', DateTime(2026, 12, 7, 10));
  });

  test('merges the two legs of a transfer into one entry, newest first', () async {
    final entries = await getEntries();

    expect(entries.map((entry) => entry.id), ['lunch', 'move-s', 'salary', 'card']);
    final transfer = entries[1] as TransferEntry;
    expect(transfer.type, TransactionType.transfer);
    expect(transfer.transfer.destinationAccountId, bankId);
  });

  test('filters by account, matching either side of a transfer', () async {
    final bank = await getEntries(filter: const TransactionFilter(accountId: bankId));
    expect(bank.map((entry) => entry.id), ['move-s']);

    final wallet = await getEntries(filter: const TransactionFilter(accountId: walletId));
    expect(wallet.map((entry) => entry.id), ['lunch', 'move-s', 'salary']);
  });

  test('filters by type, category and date range', () async {
    final inflows = await getEntries(filter: const TransactionFilter(type: TransactionType.inflow));
    expect(inflows.map((entry) => entry.id), ['salary']);

    final food = await getEntries(filter: const TransactionFilter(categoryId: foodId));
    expect(food.map((entry) => entry.id), ['lunch', 'card']);

    final december = await getEntries(
      filter: TransactionFilter(startDate: DateTime(2026, 12, 1), endDate: DateTime(2026, 12, 7)),
    );
    expect(december.map((entry) => entry.id), ['move-s', 'salary']);
  });

  test('sorts by amount', () async {
    final entries = await getEntries(sort: TransactionSort.highestAmount);
    expect(entries.map((entry) => entry.id), ['salary', 'card', 'lunch', 'move-s']);
  });

  test('rejects a start date after the end date', () {
    expect(
      () => getEntries(
        filter: TransactionFilter(startDate: DateTime(2026, 12, 9), endDate: DateTime(2026, 12, 1)),
      ),
      throwsArgumentError,
    );
  });

  group('GetTransactionEntry', () {
    test('returns the whole transfer for either leg', () async {
      final get = GetTransactionEntry(repository);
      final fromSource = await get('move-s');
      final fromDestination = await get('move-d');

      expect(fromSource, isA<TransferEntry>());
      expect((fromDestination as TransferEntry).transfer.id, 'move');
    });

    test('returns a single entry for a standard transaction, null when missing', () async {
      final get = GetTransactionEntry(repository);
      expect(await get('lunch'), isA<SingleEntry>());
      expect(await get('missing'), isNull);
    });
  });
}
