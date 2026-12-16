import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' show DatabaseException;

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/test_database.dart';

const _lunchId = '01936f4e-0000-7000-8000-0000000000c1';
const _transferId = '01936f4e-0000-7000-8000-0000000000d1';
const _sourceLegId = '01936f4e-0000-7000-8000-0000000000d2';
const _destinationLegId = '01936f4e-0000-7000-8000-0000000000d3';

Transaction _lunch({int amount = 25000, EntrySide side = EntrySide.debit, String? note}) => Transaction(
  id: _lunchId,
  accountId: walletId,
  categoryId: foodId,
  occurredAt: DateTime(2026, 12, 9, 12, 30),
  description: 'Lunch',
  side: side,
  amount: php(amount),
  note: note,
);

Transfer _transfer({
  String source = walletId,
  String destination = bankId,
  String? categoryId,
  int amount = 500000,
  DateTime? at,
}) => Transfer(
  id: _transferId,
  sourceTransactionId: _sourceLegId,
  destinationTransactionId: _destinationLegId,
  sourceAccountId: source,
  destinationAccountId: destination,
  amount: php(amount),
  occurredAt: at ?? DateTime(2026, 12, 8, 9),
  description: 'Transfer',
  categoryId: categoryId,
);

void main() {
  late TestStore store;

  setUp(() async {
    store = TestStore();
    for (final category in [food(), salary()]) {
      await store.categories.add(category);
    }
    for (final account in [wallet(), bank(), card(), savingsAsset()]) {
      await store.accounts.add(account);
    }
  });

  tearDown(() => store.close());

  Future<int> balanceOf(String accountId) async =>
      (await store.accounts.getById(accountId))!.balance.minorUnits.toInt();

  group('transactions', () {
    test('round-trips a transaction and derives the account balance', () async {
      await store.transactions.add(_lunch(note: 'With the team'));

      final stored = (await store.transactions.getById(_lunchId))!;
      expect(stored.amount, php(25000));
      expect(stored.side, EntrySide.debit);
      expect(stored.categoryId, foodId);
      expect(stored.occurredAt, DateTime(2026, 12, 9, 12, 30));
      expect(stored.note, 'With the team');
      expect(await balanceOf(walletId), -25000);
      expect(await store.pendingOperation('transaction', _lunchId), 'insert');
    });

    test('addAll saves every row with its outbox entry in one transaction', () async {
      const otherId = '01936f4e-0000-7000-8000-0000000000c2';
      await store.transactions.addAll([
        _lunch(),
        Transaction(
          id: otherId,
          accountId: walletId,
          categoryId: salaryId,
          occurredAt: DateTime(2026, 12, 10, 8),
          description: 'Salary',
          side: EntrySide.credit,
          amount: php(100000),
        ),
      ]);

      expect(await balanceOf(walletId), 75000);
      expect(await store.pendingOperation('transaction', _lunchId), 'insert');
      expect(await store.pendingOperation('transaction', otherId), 'insert');
    });

    test('addAll saves nothing when one row fails', () async {
      final outboxBefore = await store.count('sync_outbox');
      final broken = Transaction(
        id: '01936f4e-0000-7000-8000-0000000000c3',
        accountId: walletId,
        categoryId: '01936f4e-0000-7000-8000-0000000000ff',
        occurredAt: DateTime(2026, 12, 10, 8),
        description: 'Unknown category',
        side: EntrySide.debit,
        amount: php(100),
      );

      await expectLater(store.transactions.addAll([_lunch(), broken]), throwsA(isA<DatabaseException>()));
      expect(await store.transactions.getById(_lunchId), isNull);
      expect(await store.count('sync_outbox'), outboxBefore);
    });

    test('addAll rejects a row whose import fingerprint is already stored, saving nothing', () async {
      Transaction imported(String id, String fingerprint) => Transaction(
        id: id,
        accountId: walletId,
        categoryId: foodId,
        occurredAt: DateTime(2026, 12, 1, 9),
        description: 'Coffee',
        side: EntrySide.debit,
        amount: php(5000),
        importFingerprint: fingerprint,
      );
      await store.transactions.addAll([imported('01936f4e-0000-7000-8000-0000000000e1', 'fp-1')]);
      final outboxBefore = await store.count('sync_outbox');

      await expectLater(
        store.transactions.addAll([
          imported('01936f4e-0000-7000-8000-0000000000e2', 'fp-2'),
          imported('01936f4e-0000-7000-8000-0000000000e3', 'fp-1'),
        ]),
        throwsA(isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.statementDuplicate)),
      );
      expect(await store.transactions.getById('01936f4e-0000-7000-8000-0000000000e2'), isNull);
      expect(await store.count('sync_outbox'), outboxBefore);
      expect(await store.transactions.findImportFingerprints(['fp-1', 'fp-2', 'fp-3']), {'fp-1'});

      final stored = (await store.transactions.getById('01936f4e-0000-7000-8000-0000000000e1'))!;
      expect(stored.importFingerprint, 'fp-1');
      await store.transactions.update(
        Transaction(
          id: stored.id,
          accountId: walletId,
          categoryId: foodId,
          occurredAt: stored.occurredAt,
          description: 'Edited',
          side: EntrySide.debit,
          amount: php(5000),
        ),
      );
      expect((await store.transactions.getById(stored.id))!.importFingerprint, 'fp-1');
    });

    test('the schema keeps import fingerprints unique and off automated rows', () async {
      final db = await store.db;
      Map<String, Object?> row(String id) => {
        'id': DbCodecs.encodeId(id),
        'account_id': DbCodecs.encodeId(walletId),
        'category_id': DbCodecs.encodeId(foodId),
        'kind': 'standard',
        'occurred_at': '2026-12-01T09:00:00',
        'description': 'X',
        'debit': 100,
        'import_fingerprint': 'same',
      };
      await db.insert('transactions', row('01936f4e-0000-7000-8000-0000000000f1'));
      await expectLater(
        db.insert('transactions', row('01936f4e-0000-7000-8000-0000000000f2')),
        throwsA(isA<DatabaseException>()),
      );
      await expectLater(
        db.insert('transactions', {
          ...row('01936f4e-0000-7000-8000-0000000000f3'),
          'import_fingerprint': 'other',
          'automation_type': 'earned_interest',
          'automation_fingerprint': 'a',
        }),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('getAll filters by account and a [from, to) range, newest first', () async {
      await store.transactions.add(_lunch());
      await store.transactions.add(
        Transaction(
          id: '01936f4e-0000-7000-8000-0000000000c2',
          accountId: bankId,
          categoryId: salaryId,
          occurredAt: DateTime(2026, 12, 10),
          description: 'Salary',
          side: EntrySide.credit,
          amount: php(3000000),
        ),
      );

      expect((await store.transactions.getAll()).map((t) => t.description), ['Salary', 'Lunch']);
      expect((await store.transactions.getAll(accountId: walletId)).map((t) => t.description), ['Lunch']);
      // The first instant of `to` is excluded, the first instant of `from` included.
      await expectLater(
        (await store.transactions.getAll(from: DateTime(2026, 12, 9, 12, 30), to: DateTime(2026, 12, 10))).length,
        1,
      );
    });

    test('update changes the amount and side, bumps the version and keeps one pending insert', () async {
      await store.transactions.add(_lunch());
      await store.transactions.update(_lunch(amount: 10000, side: EntrySide.credit));

      final row = (await store.rows('transactions')).single;
      expect(row['credit'], 10000);
      expect(row['debit'], isNull);
      expect(row['version'], 1);
      expect(await balanceOf(walletId), 10000);
      expect(await store.pendingOperation('transaction', _lunchId), 'insert');
    });

    test('update and delete of a missing transaction throw StateError', () async {
      await expectLater(() => store.transactions.update(_lunch()), throwsStateError);
      await expectLater(() => store.transactions.delete(_lunchId), throwsStateError);
    });

    test('a kind can’t change', () async {
      await store.transactions.add(_lunch());
      final asOpening = Transaction(
        id: _lunchId,
        accountId: walletId,
        kind: TransactionKind.openingBalance,
        occurredAt: DateTime(2026, 12, 9),
        description: 'Starting balance',
        side: EntrySide.credit,
        amount: php(100),
      );
      await expectLater(() => store.transactions.update(asOpening), throwsA(isA<RuleViolationException>()));
    });

    test('delete removes the row; an insert-then-delete leaves nothing to sync', () async {
      await store.transactions.add(_lunch());
      await store.transactions.delete(_lunchId);

      expect(await store.transactions.getById(_lunchId), isNull);
      expect(await store.pendingOperation('transaction', _lunchId), isNull);
    });

    test('the schema rejects a standard transaction without a category and a zero amount', () async {
      final db = await store.db;
      Map<String, Object?> row({Object? category, int? debit = 100}) => {
        'id': DbCodecs.encodeId('01936f4e-0000-7000-8000-0000000000c9'),
        'account_id': DbCodecs.encodeId(walletId),
        'category_id': category,
        'kind': 'standard',
        'occurred_at': '2026-12-09T12:00:00',
        'description': 'Raw',
        'debit': debit,
      };

      await expectLater(() => db.insert('transactions', row()), throwsA(isA<DatabaseException>()));
      await expectLater(
        () => db.insert('transactions', row(category: DbCodecs.encodeId(foodId), debit: 0)),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('a category used by a transaction can’t be deleted', () async {
      await store.transactions.add(_lunch());
      await expectLater(() => store.categories.delete(foodId), throwsA(isA<DependencyException>()));
    });
  });

  group('transfers', () {
    test('stores two legs and a transfers row in one go, uncategorized between on-budget accounts', () async {
      await store.transactions.addTransfer(_transfer());

      final source = (await store.transactions.getById(_sourceLegId))!;
      final destination = (await store.transactions.getById(_destinationLegId))!;
      expect(source.kind, TransactionKind.transfer);
      expect((source.side, source.accountId, source.categoryId), (EntrySide.debit, walletId, null));
      expect((destination.side, destination.accountId, destination.categoryId), (EntrySide.credit, bankId, null));
      expect(await store.count('transfers'), 1);
      expect(await balanceOf(walletId), -500000);
      expect(await balanceOf(bankId), 500000);
      expect(await store.pendingOperation('transfer', _transferId), 'insert');
      expect(await store.pendingOperation('transaction', _sourceLegId), 'insert');
      expect(await store.pendingOperation('transaction', _destinationLegId), 'insert');
    });

    test('puts the category on the on-budget leg when money crosses the budget', () async {
      // Leaving the budget: wallet (on) → asset (off), expense on the source leg.
      await store.transactions.addTransfer(_transfer(destination: savingsAssetId, categoryId: foodId));
      var legs = {for (final row in await store.rows('transactions')) DbCodecs.decodeId(row['id']): row};
      expect(TestStore.categoryOf(legs[_sourceLegId]!), foodId);
      expect(TestStore.categoryOf(legs[_destinationLegId]!), isNull);

      // Entering the budget: asset (off) → wallet (on), income on the destination leg.
      await store.transactions.updateTransfer(
        _transfer(source: savingsAssetId, destination: walletId, categoryId: salaryId),
      );
      legs = {for (final row in await store.rows('transactions')) DbCodecs.decodeId(row['id']): row};
      expect(TestStore.categoryOf(legs[_sourceLegId]!), isNull);
      expect(TestStore.categoryOf(legs[_destinationLegId]!), salaryId);

      final transfer = (await store.transactions.getTransfer(_transferId))!;
      expect(transfer.categoryId, salaryId);
      expect(transfer.sourceAccountId, savingsAssetId);
    });

    test('rejects a missing category across the budget and a category within it', () async {
      await expectLater(
        () => store.transactions.addTransfer(_transfer(destination: savingsAssetId)),
        throwsA(isA<RuleViolationException>()),
      );
      await expectLater(
        () => store.transactions.addTransfer(_transfer(categoryId: foodId)),
        throwsA(isA<RuleViolationException>()),
      );
      // Nothing was half-written.
      expect(await store.count('transactions'), 0);
      expect(await store.count('transfers'), 0);
    });

    test('getTransfer and getTransferByTransactionId find it from the transfer or either leg', () async {
      await store.transactions.addTransfer(_transfer());

      for (final transfer in [
        await store.transactions.getTransfer(_transferId),
        await store.transactions.getTransferByTransactionId(_sourceLegId),
        await store.transactions.getTransferByTransactionId(_destinationLegId),
      ]) {
        expect(transfer!.id, _transferId);
        expect(transfer.amount, php(500000));
        expect(transfer.sourceAccountId, walletId);
        expect(transfer.destinationAccountId, bankId);
      }
      expect(await store.transactions.getTransferByTransactionId(_lunchId), isNull);
    });

    test('getTransfers filters by a [from, to) range on the leg date, newest first', () async {
      await store.transactions.addTransfer(_transfer(at: DateTime(2026, 12, 1)));
      await store.transactions.addTransfer(
        Transfer(
          id: '01936f4e-0000-7000-8000-0000000000e1',
          sourceTransactionId: '01936f4e-0000-7000-8000-0000000000e2',
          destinationTransactionId: '01936f4e-0000-7000-8000-0000000000e3',
          sourceAccountId: bankId,
          destinationAccountId: walletId,
          amount: php(100),
          occurredAt: DateTime(2026, 12, 9),
          description: 'Back',
        ),
      );

      expect((await store.transactions.getTransfers()).map((t) => t.description), ['Back', 'Transfer']);
      await expectLater(
        (await store.transactions.getTransfers(from: DateTime(2026, 12, 1), to: DateTime(2026, 12, 9))).single.id,
        _transferId,
      );
      expect(await store.transactions.getTransfers(from: DateTime(2026, 12, 10)), isEmpty);
    });

    test('updateTransfer rewrites both legs and keeps their ids', () async {
      await store.transactions.addTransfer(_transfer());
      // Paying the credit card leaves the budget, so it takes an expense category.
      await store.transactions.updateTransfer(_transfer(destination: cardId, categoryId: foodId, amount: 120000));

      expect(await store.count('transactions'), 2);
      final destination = (await store.transactions.getById(_destinationLegId))!;
      expect((destination.accountId, destination.categoryId), (cardId, null));
      expect((await store.transactions.getById(_sourceLegId))!.categoryId, foodId);
      expect(await balanceOf(walletId), -120000);
      expect(await balanceOf(bankId), 0);
      expect(await balanceOf(cardId), 120000);
    });

    test('legs can’t be edited or deleted on their own', () async {
      await store.transactions.addTransfer(_transfer());
      final leg = (await store.transactions.getById(_sourceLegId))!;

      await expectLater(() => store.transactions.update(leg), throwsA(isA<RuleViolationException>()));
      await expectLater(() => store.transactions.delete(_sourceLegId), throwsA(isA<RuleViolationException>()));
    });

    test('deleteTransfer removes the transfer and both legs', () async {
      await store.transactions.addTransfer(_transfer());
      await store.transactions.deleteTransfer(_transferId);

      expect(await store.count('transfers'), 0);
      expect(await store.count('transactions'), 0);
      expect(await balanceOf(walletId), 0);
      await expectLater(() => store.transactions.deleteTransfer(_transferId), throwsStateError);
      await expectLater(() => store.transactions.updateTransfer(_transfer()), throwsStateError);
    });
  });
}
