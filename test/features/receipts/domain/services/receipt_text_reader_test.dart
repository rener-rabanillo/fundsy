import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/receipts/domain/services/receipt_text_reader.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  final reader = ReceiptTextReader(currency);
  final now = DateTime(2026, 12, 16, 20, 0);
  final groceries = DefaultCategory.groceries.toCategory('Groceries');
  final transportation = DefaultCategory.transportation.toCategory('Transportation');
  final fuelCategory = DefaultCategory.fuel.toCategory('Fuel');
  const refunds = Category(
    id: '01936f4e-0000-7000-8000-0000000000a3',
    type: CategoryType.income,
    name: 'Refunds',
    icon: 'ic_income',
    color: color,
    isHidden: false,
  );
  final categories = [food(), groceries, transportation, fuelCategory, salary(), refunds];

  test('reads a typical receipt: store, date and time, total, category', () {
    const text = '''
SAVEMORE GROCERY
Quezon City
12/15/2026 14:32
Rice 5kg  320.00
Eggs 1 dozen  110.00
Milk 1L  95.00
Bread  65.00
SUBTOTAL  590.00
VAT 12%  70.80
TOTAL  660.80
CASH  1,000.00
CHANGE  339.20
THANK YOU!''';
    final result = reader.read(text, accounts: [wallet()], categories: categories, now: now);
    expect(result.type, TransactionType.outflow);
    expect(result.description, 'Savemore Grocery');
    expect(result.occurredAt, DateTime(2026, 12, 15, 14, 32));
    expect(result.amount, php(66080));
    expect(result.categoryId, groceries.id);
    expect(result.accountId, isNull);
  });

  test('a total label alone on its line takes the amount under it', () {
    const text = 'CORNER STORE\nItems 3\nAMOUNT DUE\n₱ 1,234.50\nCASH\n1,500.00';
    final result = reader.read(text, accounts: const [], categories: const [], now: now);
    expect(result.amount, php(123450));
  });

  test('the strongest total label wins, and later lines with the same label replace earlier ones', () {
    const text = 'SHOP\nTOTAL 100.00\nGRAND TOTAL 112.00\nTOTAL 50.00';
    expect(reader.read(text, accounts: const [], categories: const [], now: now).amount, php(11200));
    const repeated = 'SHOP\nTOTAL 100.00\nTOTAL 120.00';
    expect(reader.read(repeated, accounts: const [], categories: const [], now: now).amount, php(12000));
  });

  test('amounts in several spellings', () {
    Object? amountOf(String line) =>
        reader.read('SHOP\n$line', accounts: const [], categories: const [], now: now).amount;
    expect(amountOf('TOTAL P1,500.00'), php(150000));
    expect(amountOf('Total: 1500.00'), php(150000));
    expect(amountOf('TOTAL 1.500,00'), php(150000));
    expect(amountOf('TOTAL 660,80'), php(66080));
    expect(amountOf('TOTAL 1500'), php(150000));
    expect(amountOf('TOTAL PHP 99.5'), isNull, reason: 'one decimal digit is too unsure to read');
    expect(amountOf('SUBTOTAL 15.00'), isNull);
    expect(amountOf('TOTAL QTY 3'), isNull);
    expect(amountOf('nothing here'), isNull);
  });

  test('dates: ISO, month names, day/month order and future dates', () {
    Object? dateOf(String line) =>
        reader.read('SHOP\n$line', accounts: const [], categories: const [], now: now).occurredAt;
    expect(dateOf('2026-12-11 08:05'), DateTime(2026, 12, 11, 8, 5));
    expect(dateOf('Dec 11, 2026 12:48 PM'), DateTime(2026, 12, 11, 12, 48));
    expect(dateOf('11 DEC 2026  9:15am'), DateTime(2026, 12, 11, 9, 15));
    expect(dateOf('December 1st, 2026'), DateTime(2026, 12, 1));
    expect(dateOf('25/11/2026'), DateTime(2026, 11, 25), reason: 'only day/month fits');
    expect(dateOf('11/25/26'), DateTime(2026, 11, 25), reason: 'only month/day fits');
    expect(dateOf('03/04/2026'), isNull, reason: 'both orders fit');
    expect(dateOf('12/20/2026'), isNull, reason: 'in the future');
    expect(dateOf('02/30/2026'), isNull, reason: 'no such day');
    expect(dateOf('12/16/2026 23:30'), DateTime(2026, 12, 16), reason: 'a later time today keeps the date');
  });

  test('a card ending or an account name printed on the receipt picks that account', () {
    final bpi = CashAccount(id: bankId, name: 'BPI 1234', icon: 'ic_bank', color: color, balance: php(0));
    final gcash = CashAccount(id: walletId, name: 'GCash', icon: 'ic_wallet', color: color, balance: php(0));
    expect(
      reader.read('SHOP\nVISA ****1234', accounts: [bpi, gcash], categories: const [], now: now).accountId,
      bankId,
    );
    expect(
      reader.read('SHOP\nPAID VIA GCASH', accounts: [bpi, gcash], categories: const [], now: now).accountId,
      walletId,
    );
    expect(
      reader.read('SHOP\nGCASH  VISA ****1234', accounts: [bpi, gcash], categories: const [], now: now).accountId,
      isNull,
      reason: 'two accounts fit',
    );
  });

  test('earlier purchases from the same store decide the category', () {
    Transaction earlier(String note, String categoryId, int day) => Transaction(
      id: 'tx-$day',
      accountId: walletId,
      categoryId: categoryId,
      occurredAt: DateTime(2026, 12, day),
      description: 'Food',
      side: EntrySide.debit,
      amount: php(1000),
      note: note,
    );
    final result = reader.read(
      'SAVEMORE GROCERY\nRice  320.00\nTOTAL  320.00',
      accounts: const [],
      categories: categories,
      now: now,
      history: [earlier('Savemore Grocery', foodId, 2), earlier('Other shop', transportation.id, 3)],
    );
    expect(result.categoryId, foodId);
  });

  test('category keywords: the store name counts more, and a tie picks nothing', () {
    final fuel = reader.read(
      'PETRON\nUnleaded 20 liters  1,200.00\nTOTAL 1,200.00',
      accounts: const [],
      categories: categories,
      now: now,
    );
    expect(fuel.categoryId, fuelCategory.id);
    final tie = reader.read('SHOP\nRice  50.00\nTaxi  20.00', accounts: const [], categories: categories, now: now);
    expect(tie.categoryId, isNull);
  });

  test('a refund is money in, with an income category', () {
    final result = reader.read(
      'SAVEMORE GROCERY\nREFUND SLIP\nAMOUNT REFUNDED 95.00\nRefunds',
      accounts: const [],
      categories: categories,
      now: now,
    );
    expect(result.type, TransactionType.inflow);
    expect(result.categoryId, refunds.id);
    expect(
      reader
          .read('SHOP\nTOTAL 10.00\nNO REFUND NO EXCHANGE', accounts: const [], categories: categories, now: now)
          .type,
      TransactionType.outflow,
    );
  });

  test('the store name skips headings, numbers and contact lines', () {
    const text = 'OFFICIAL RECEIPT\nTIN 123-456-789-000\n#1234\nJollibee Foods Corp.\nTOTAL 199.00';
    final result = reader.read(text, accounts: const [], categories: categories, now: now);
    expect(result.description, 'Jollibee Foods Corp.');
    expect(result.categoryId, foodId);
  });
}
