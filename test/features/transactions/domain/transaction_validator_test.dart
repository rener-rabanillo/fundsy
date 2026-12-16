import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';
import 'package:fundsy/features/transactions/domain/validators/transaction_validator.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/fixtures.dart';

const txId = '01936f4e-0000-7000-8000-0000000000c1';
const txId2 = '01936f4e-0000-7000-8000-0000000000c2';

Transaction expense({
  String accountId = walletId,
  String? categoryId = foodId,
  TransactionKind kind = TransactionKind.standard,
  Money? amount,
}) => Transaction(
  id: txId,
  accountId: accountId,
  categoryId: categoryId,
  kind: kind,
  occurredAt: DateTime(2026, 12, 9, 12),
  description: 'Lunch',
  side: EntrySide.debit,
  amount: amount ?? php(15000),
);

Transfer transfer({required String from, required String to, String? categoryId}) => Transfer(
  id: '01936f4e-0000-7000-8000-0000000000d1',
  sourceTransactionId: txId,
  destinationTransactionId: txId2,
  sourceAccountId: from,
  destinationAccountId: to,
  amount: php(100000),
  occurredAt: DateTime(2026, 12, 9),
  description: 'Transfer',
  categoryId: categoryId,
);

void main() {
  late FakeAccountRepository accounts;
  late FakeCategoryRepository categories;
  late TransactionValidator validator;

  setUp(() {
    accounts = FakeAccountRepository()
      ..accounts[walletId] = wallet()
      ..accounts[bankId] = bank()
      ..accounts[cardId] = card()
      ..accounts[savingsAssetId] = savingsAsset();
    categories = FakeCategoryRepository()
      ..categories[foodId] = food()
      ..categories[salaryId] = salary();
    validator = TransactionValidator(accounts, categories);
  });

  group('transactions', () {
    test('accepts a categorized expense', () async {
      await validator.validateTransaction(expense());
    });

    test('requires a category for standard and none for opening balance', () async {
      await expectLater(validator.validateTransaction(expense(categoryId: null)), throwsArgumentError);
      await expectLater(
        validator.validateTransaction(expense(kind: TransactionKind.openingBalance)),
        throwsArgumentError,
      );
      await validator.validateTransaction(expense(kind: TransactionKind.openingBalance, categoryId: null));
    });

    test('rejects transfer legs, zero amounts and closed accounts', () async {
      await expectLater(validator.validateTransaction(expense(kind: TransactionKind.transfer)), throwsArgumentError);
      await expectLater(validator.validateTransaction(expense(amount: php(0))), throwsArgumentError);
      accounts.accounts[walletId] = wallet(isClosed: true);
      await expectLater(validator.validateTransaction(expense()), throwsA(isA<RuleViolationException>()));
    });

    test('signed amount follows the entry side', () {
      expect(expense().signedAmount, php(-15000));
    });
  });

  group('transfers', () {
    test('between two on-budget or two off-budget accounts has no category', () async {
      await validator.validateTransfer(transfer(from: bankId, to: walletId));
      await validator.validateTransfer(transfer(from: savingsAssetId, to: cardId));
      await expectLater(
        validator.validateTransfer(transfer(from: bankId, to: walletId, categoryId: foodId)),
        throwsArgumentError,
      );
    });

    test('leaving the budget needs an expense category', () async {
      await expectLater(validator.validateTransfer(transfer(from: walletId, to: savingsAssetId)), throwsArgumentError);
      await expectLater(
        validator.validateTransfer(transfer(from: walletId, to: savingsAssetId, categoryId: salaryId)),
        throwsA(isA<RuleViolationException>()),
      );
      await validator.validateTransfer(transfer(from: walletId, to: savingsAssetId, categoryId: foodId));
    });

    test('paying a credit card from cash leaves the budget (credit is off-budget)', () async {
      await expectLater(validator.validateTransfer(transfer(from: walletId, to: cardId)), throwsArgumentError);
      await validator.validateTransfer(transfer(from: walletId, to: cardId, categoryId: foodId));
    });

    test('entering the budget needs an income category', () async {
      await expectLater(
        validator.validateTransfer(transfer(from: savingsAssetId, to: walletId, categoryId: foodId)),
        throwsA(isA<RuleViolationException>()),
      );
      await validator.validateTransfer(transfer(from: savingsAssetId, to: walletId, categoryId: salaryId));
    });

    test('rejects the same account on both sides', () async {
      await expectLater(validator.validateTransfer(transfer(from: walletId, to: walletId)), throwsArgumentError);
    });
  });
}
