import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/receipts/domain/entities/receipt_interpretation.dart';
import 'package:fundsy/features/receipts/domain/repositories/receipt_repository.dart';
import 'package:fundsy/features/receipts/domain/usecases/scan_receipt.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

import '../../../../helpers/fixtures.dart';

class _FakeReceiptRepository implements ReceiptRepository {
  _FakeReceiptRepository({this.text = 'STORE\nTOTAL 15.00', this.answer = const ReceiptInterpretation()});

  final String text;
  final ReceiptInterpretation answer;
  List<Account>? sentAccounts;
  List<Category>? sentCategories;
  bool interpreted = false;

  @override
  Future<String> recognizeText(String imagePath) async => text;

  @override
  Future<ReceiptInterpretation> interpret(
    String text, {
    required List<Account> accounts,
    required List<Category> categories,
    required DateTime now,
    required String languageCode,
  }) async {
    interpreted = true;
    sentAccounts = accounts;
    sentCategories = categories;
    return answer;
  }
}

void main() {
  final now = DateTime(2026, 12, 11, 13, 0);
  final hiddenFood = Category(
    id: foodId,
    type: CategoryType.expense,
    name: 'Food',
    icon: 'ic_food',
    color: color,
    isHidden: true,
  );

  test('keeps usable details and sends only open accounts and visible categories', () async {
    final repository = _FakeReceiptRepository(
      answer: ReceiptInterpretation(
        type: TransactionType.outflow,
        occurredAt: DateTime(2026, 12, 11, 12, 48),
        amount: php(150000),
        description: '  Grocery\n  store ',
        accountId: walletId,
        categoryId: foodId,
      ),
    );
    final result = await ScanReceipt(repository)(
      'receipt.jpg',
      accounts: [wallet(), bank()],
      categories: [food(), salary()],
      languageCode: 'en',
      now: now,
    );
    expect(result.type, TransactionType.outflow);
    expect(result.occurredAt, DateTime(2026, 12, 11, 12, 48));
    expect(result.amount, php(150000));
    expect(result.description, 'Grocery store');
    expect(result.accountId, walletId);
    expect(result.categoryId, foodId);
    expect(repository.sentAccounts!.map((account) => account.id), [walletId, bankId]);
  });

  test('closed accounts and hidden categories are neither sent nor kept', () async {
    final repository = _FakeReceiptRepository(
      answer: ReceiptInterpretation(amount: php(100), accountId: walletId, categoryId: foodId),
    );
    final result = await ScanReceipt(repository)(
      'receipt.jpg',
      accounts: [wallet(isClosed: true)],
      categories: [hiddenFood],
      languageCode: 'en',
      now: now,
    );
    expect(repository.sentAccounts, isEmpty);
    expect(repository.sentCategories, isEmpty);
    expect(result.accountId, isNull);
    expect(result.categoryId, isNull);
    expect(result.amount, php(100));
  });

  test('drops transfers, future dates, non-positive amounts, unknown ids and mismatched categories', () {
    final result = ScanReceipt.sanitize(
      ReceiptInterpretation(
        type: TransactionType.transfer,
        occurredAt: DateTime(2026, 12, 12),
        amount: php(0),
        description: '   ',
        accountId: 'not-an-account',
        categoryId: salaryId,
      ),
      accounts: [wallet()],
      categories: [food(), salary()],
      now: now,
    );
    expect(result.isEmpty, isTrue);
  });

  test('an income category is kept for a refund', () {
    final result = ScanReceipt.sanitize(
      const ReceiptInterpretation(type: TransactionType.inflow, categoryId: salaryId),
      accounts: const [],
      categories: [food(), salary()],
      now: now,
    );
    expect(result.categoryId, salaryId);
  });

  test('long descriptions are shortened', () {
    final result = ScanReceipt.sanitize(
      ReceiptInterpretation(description: 'x' * 300),
      accounts: const [],
      categories: const [],
      now: now,
    );
    expect(result.description!.length, ScanReceipt.maxDescriptionLength);
  });

  test('a photo without text fails before contacting the server', () async {
    final repository = _FakeReceiptRepository(text: '  \n ');
    await expectLater(
      ScanReceipt(repository)('receipt.jpg', accounts: const [], categories: const [], languageCode: 'en', now: now),
      throwsA(isA<RuleViolationException>().having((error) => error.code, 'code', AppErrorCode.receiptNoText)),
    );
    expect(repository.interpreted, isFalse);
  });

  test('an answer with nothing usable fails as unreadable', () async {
    final repository = _FakeReceiptRepository(answer: ReceiptInterpretation(amount: php(-5)));
    await expectLater(
      ScanReceipt(repository)('receipt.jpg', accounts: const [], categories: const [], languageCode: 'en', now: now),
      throwsA(isA<RuleViolationException>().having((error) => error.code, 'code', AppErrorCode.receiptUnreadable)),
    );
  });
}
