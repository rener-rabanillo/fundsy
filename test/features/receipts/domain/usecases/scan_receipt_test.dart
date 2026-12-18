import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/receipts/domain/entities/receipt_interpretation.dart';
import 'package:fundsy/features/receipts/domain/repositories/receipt_repository.dart';
import 'package:fundsy/features/receipts/domain/services/receipt_text_reader.dart';
import 'package:fundsy/features/receipts/domain/usecases/scan_receipt.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';

class _FakeReceiptRepository implements ReceiptRepository {
  _FakeReceiptRepository({this.text = 'STORE\nTOTAL 15.00', this.answer = const ReceiptInterpretation(), this.error});

  final String text;
  final ReceiptInterpretation answer;
  final AppException? error;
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
    if (error case final error?) throw error;
    return answer;
  }
}

void main() {
  final now = DateTime(2026, 12, 11, 13, 0);
  final groceries = DefaultCategory.groceries.toCategory('Groceries');
  final hiddenFood = Category(
    id: foodId,
    type: CategoryType.expense,
    name: 'Food',
    icon: 'ic_food',
    color: color,
    isHidden: true,
  );
  const offline = ServiceUnavailableException('You’re offline.', offline: true);
  const fullReceipt = 'SAVEMORE GROCERY\n2026-12-10 14:32\nRice  320.00\nTOTAL  660.80';

  late FakeTransactionRepository transactions;
  setUp(() => transactions = FakeTransactionRepository());

  ScanReceipt scanReceipt(ReceiptRepository repository) =>
      ScanReceipt(repository, transactions, ReceiptTextReader(currency));

  Future<ReceiptInterpretation> scan(
    _FakeReceiptRepository repository, {
    List<Account>? accounts,
    List<Category>? categories,
  }) => scanReceipt(repository)(
    'receipt.jpg',
    accounts: accounts ?? [wallet(), bank()],
    categories: categories ?? [food(), groceries, salary()],
    languageCode: 'en',
    now: now,
  );

  test('a receipt read completely on the device never reaches the server', () async {
    final repository = _FakeReceiptRepository(text: fullReceipt, error: offline);
    final result = await scan(repository);
    expect(repository.interpreted, isFalse);
    expect(result.type, TransactionType.outflow);
    expect(result.description, 'Savemore Grocery');
    expect(result.occurredAt, DateTime(2026, 12, 10, 14, 32));
    expect(result.amount, php(66080));
    expect(result.categoryId, groceries.id);
  });

  test('earlier purchases from the store are looked up for the category', () async {
    transactions.transactions.add(
      Transaction(
        id: 'earlier',
        accountId: walletId,
        categoryId: foodId,
        occurredAt: DateTime(2026, 11, 2),
        description: 'Food',
        side: EntrySide.debit,
        amount: php(5000),
        note: 'Savemore Grocery',
      ),
    );
    final result = await scan(_FakeReceiptRepository(text: fullReceipt));
    expect(result.categoryId, foodId);
  });

  test('the server is asked when the total or category is missing; its details come first', () async {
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
    final result = await scan(repository);
    expect(repository.interpreted, isTrue);
    expect(result.occurredAt, DateTime(2026, 12, 11, 12, 48));
    expect(result.amount, php(150000));
    expect(result.description, 'Grocery store');
    expect(result.accountId, walletId);
    expect(result.categoryId, foodId);
    expect(repository.sentAccounts!.map((account) => account.id), [walletId, bankId]);
  });

  test('what the server leaves out is filled from the device', () async {
    final repository = _FakeReceiptRepository(answer: const ReceiptInterpretation(categoryId: foodId));
    final result = await scan(repository);
    expect(result.amount, php(1500));
    expect(result.description, 'Store');
    expect(result.categoryId, foodId);
  });

  test('offline or failing, the server is skipped and the device’s reading is kept', () async {
    for (final error in [
      offline,
      const ServiceUnavailableException('The Fundsy server isn’t available.'),
      const RuleViolationException('Unreadable.', code: AppErrorCode.receiptUnreadable),
    ]) {
      final result = await scan(_FakeReceiptRepository(error: error));
      expect(result.amount, php(1500));
      expect(result.categoryId, isNull);
    }
  });

  test('with nothing read on the device, the server’s error is shown', () async {
    await expectLater(
      scan(_FakeReceiptRepository(text: '0000 1111', error: offline)),
      throwsA(isA<ServiceUnavailableException>().having((error) => error.offline, 'offline', isTrue)),
    );
  });

  test('closed accounts and hidden categories are neither sent nor kept', () async {
    final repository = _FakeReceiptRepository(
      answer: ReceiptInterpretation(amount: php(100), accountId: walletId, categoryId: foodId),
    );
    final result = await scan(repository, accounts: [wallet(isClosed: true)], categories: [hiddenFood]);
    expect(repository.sentAccounts, isEmpty);
    expect(repository.sentCategories, isEmpty);
    expect(result.accountId, isNull);
    expect(result.categoryId, isNull);
    expect(result.amount, php(100));
  });

  test('a category that doesn’t fit the merged type is dropped', () async {
    final repository = _FakeReceiptRepository(
      text: fullReceipt.replaceFirst('TOTAL  660.80', 'nothing'),
      answer: const ReceiptInterpretation(type: TransactionType.inflow),
    );
    final result = await scan(repository);
    expect(result.type, TransactionType.inflow);
    expect(result.categoryId, isNull, reason: 'Groceries, read on the device, is an expense category');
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

  test('a photo without text fails before reading or contacting the server', () async {
    final repository = _FakeReceiptRepository(text: '  \n ');
    await expectLater(
      scan(repository),
      throwsA(isA<RuleViolationException>().having((error) => error.code, 'code', AppErrorCode.receiptNoText)),
    );
    expect(repository.interpreted, isFalse);
  });

  test('the two steps on their own: the text as read, then its details', () async {
    final repository = _FakeReceiptRepository(text: '  $fullReceipt\n ', error: offline);
    final text = await scanReceipt(repository).readText('receipt.jpg');
    expect(text, fullReceipt);
    final result = await scanReceipt(repository)
        .interpret(text, accounts: [wallet()], categories: [groceries], languageCode: 'en', now: now);
    expect(result.amount, php(66080));
    expect(result.categoryId, groceries.id);
  });

  test('reading a photo without text fails at the first step', () async {
    await expectLater(
      scanReceipt(_FakeReceiptRepository(text: ' ')).readText('receipt.jpg'),
      throwsA(isA<RuleViolationException>().having((error) => error.code, 'code', AppErrorCode.receiptNoText)),
    );
  });

  test('nothing usable from the device or the server fails as unreadable', () async {
    final repository = _FakeReceiptRepository(
      text: '0000 1111',
      answer: ReceiptInterpretation(amount: php(-5)),
    );
    await expectLater(
      scan(repository),
      throwsA(isA<RuleViolationException>().having((error) => error.code, 'code', AppErrorCode.receiptUnreadable)),
    );
  });
}
