import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/receipts/data/models/receipt_interpretation_model.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  test('reads a complete answer', () {
    final result = ReceiptInterpretationModel.fromJson({
      'type': 'outflow',
      'occurred_at': '2026-12-11T12:48:00',
      'amount': '1,500.00',
      'description': ' Grocery store ',
      'account_id': walletId,
      'category_id': foodId,
    }, currency);
    expect(result.type, TransactionType.outflow);
    expect(result.occurredAt, DateTime(2026, 12, 11, 12, 48));
    expect(result.amount, php(150000));
    expect(result.description, 'Grocery store');
    expect(result.accountId, walletId);
    expect(result.categoryId, foodId);
  });

  test('numbers are accepted as amounts and junk becomes null', () {
    expect(ReceiptInterpretationModel.fromJson({'amount': 12.5}, currency).amount, php(1250));
    final junk = ReceiptInterpretationModel.fromJson({
      'type': 'transfer',
      'occurred_at': 'yesterday',
      'amount': 'abc',
      'description': 42,
      'account_id': '',
    }, currency);
    expect(junk.isEmpty, isTrue);
  });

  test('a UTC time is converted to the device wall clock', () {
    final utc = DateTime.utc(2026, 12, 11, 4, 48);
    final result = ReceiptInterpretationModel.fromJson({'occurred_at': utc.toIso8601String()}, currency);
    expect(result.occurredAt, utc.toLocal());
    expect(result.occurredAt!.isUtc, isFalse);
  });

  test('the request carries the text, the choices and local time', () {
    final request = ReceiptInterpretationModel.request(
      text: 'TOTAL 15.00',
      accounts: [wallet()],
      categories: [food()],
      now: DateTime(2026, 12, 11, 13, 5, 9),
      currencyCode: 'PHP',
      languageCode: 'fil',
    );
    expect(request['text'], 'TOTAL 15.00');
    expect(request['currency'], 'PHP');
    expect(request['language'], 'fil');
    expect(request['now'], '2026-12-11T13:05:09');
    expect(request['accounts'], [
      {'id': walletId, 'name': 'Wallet', 'type': 'cash'},
    ]);
    expect(request['categories'], [
      {'id': foodId, 'name': 'Food', 'type': 'expense'},
    ]);
  });
}
