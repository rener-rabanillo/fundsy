import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/transactions/data/models/transaction_model.dart';
import 'package:fundsy/features/transactions/data/models/transfer_model.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  test('a debit fills only the debit column and round-trips', () {
    final transaction = Transaction(
      id: '01936f4e-0000-7000-8000-0000000000c1',
      accountId: walletId,
      categoryId: foodId,
      occurredAt: DateTime(2026, 12, 9, 12, 30),
      description: ' Lunch ',
      side: EntrySide.debit,
      amount: php(15000),
    );
    final row = TransactionModel.fromEntity(transaction).toMap();
    final restored = TransactionModel.fromMap(row).toEntity(currency);

    expect(row['debit'], 15000);
    expect(row['credit'], isNull);
    expect(row['description'], 'Lunch');
    expect(row['occurred_at'], '2026-12-09T12:30:00');
    expect(restored.amount, php(15000));
    expect(restored.signedAmount, php(-15000));
    expect(TransactionModel.fromEntity(restored).toMap(), equals(row));
  });

  test('automation details round-trip', () {
    final transaction = Transaction(
      id: '01936f4e-0000-7000-8000-0000000000c1',
      accountId: bankId,
      categoryId: salaryId,
      occurredAt: DateTime(2026, 12, 31),
      description: 'Interest',
      side: EntrySide.credit,
      amount: php(523),
      automation: const TransactionAutomation(type: AutomationType.earnedInterest, fingerprint: 'abc123'),
    );
    final restored = TransactionModel.fromMap(TransactionModel.fromEntity(transaction).toMap()).toEntity(currency);

    expect(restored.isAutomated, isTrue);
    expect(restored.automation!.type, AutomationType.earnedInterest);
    expect(restored.signedAmount, php(523));
  });

  test('transfer legs put the category only where the datasource asks', () {
    final transfer = Transfer(
      id: '01936f4e-0000-7000-8000-0000000000d1',
      sourceTransactionId: '01936f4e-0000-7000-8000-0000000000c1',
      destinationTransactionId: '01936f4e-0000-7000-8000-0000000000c2',
      sourceAccountId: walletId,
      destinationAccountId: savingsAssetId,
      amount: php(100000),
      occurredAt: DateTime(2026, 12, 9),
      description: 'To savings',
      categoryId: foodId,
    );
    final model = TransferModel.fromEntity(transfer);
    final source = model.sourceLeg(model.categoryId);
    final destination = model.destinationLeg(null);

    expect(source['debit'], 100000);
    expect(source['credit'], isNull);
    expect(source['category_id'], isNotNull);
    expect(destination['credit'], 100000);
    expect(destination['category_id'], isNull);
    expect(source['kind'], 'transfer');
  });
}
