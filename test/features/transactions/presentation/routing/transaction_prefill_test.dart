import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/presentation/routing/transaction_prefill.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  test('reads the query parameters of the new transaction route', () {
    final uri = Uri.parse(
      '/transactions/new?datetime=2026-12-11T12%3A48%3A00&account=$walletId&category=$foodId'
      '&description=this+is+a+text&amount=1500',
    );
    final prefill = TransactionPrefill.fromQuery(uri.queryParameters);
    expect(prefill.occurredAt, DateTime(2026, 12, 11, 12, 48));
    expect(prefill.accountId, walletId);
    expect(prefill.categoryId, foodId);
    expect(prefill.description, 'this is a text');
    expect(prefill.amount, '1500');
    expect(prefill.type, isNull);
  });

  test('round-trips through the query', () {
    final prefill = TransactionPrefill(
      type: TransactionType.inflow,
      occurredAt: DateTime(2026, 12, 11, 12, 48),
      accountId: walletId,
      categoryId: salaryId,
      description: 'Refund & more',
      amount: '15.50',
    );
    final uri = Uri(path: '/transactions/new', queryParameters: prefill.toQuery());
    final back = TransactionPrefill.fromQuery(Uri.parse(uri.toString()).queryParameters);
    expect(back.type, TransactionType.inflow);
    expect(back.occurredAt, prefill.occurredAt);
    expect(back.accountId, walletId);
    expect(back.categoryId, salaryId);
    expect(back.description, 'Refund & more');
    expect(back.amount, '15.50');
  });

  test('the old accountId parameter still works and bad values are ignored', () {
    final prefill = TransactionPrefill.fromQuery({
      'accountId': walletId,
      'category': 'nope',
      'amount': '-5',
      'datetime': 'soon',
      'type': 'transfer',
      'description': '  ',
    });
    expect(prefill.accountId, walletId);
    expect(prefill.categoryId, isNull);
    expect(prefill.amount, isNull);
    expect(prefill.occurredAt, isNull);
    expect(prefill.type, isNull);
    expect(prefill.description, isNull);
  });

  test('amounts become plain decimals and grouping commas are dropped', () {
    expect(TransactionPrefill.amountText(php(150000)), '1500.00');
    expect(TransactionPrefill.fromQuery({'amount': '1,500.25'}).amount, '1500.25');
    expect(TransactionPrefill.fromQuery(const {}).isEmpty, isTrue);
  });
}
