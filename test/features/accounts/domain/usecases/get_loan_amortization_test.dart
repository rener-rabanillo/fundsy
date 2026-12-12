import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/domain/usecases/get_loan_amortization.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';

void main() {
  final loan = LoanAccount(
    id: loanId,
    name: 'Loan',
    icon: 'ic_bank',
    color: color,
    balance: php(0),
    principalAmount: php(1200000),
    initialDate: DateTime(2026, 1, 10),
    annualContractualRate: Fixed.parse('0'),
    loanTermInMonths: 12,
    paymentCycle: Frequency.monthly,
  );

  Transaction entry(String id, EntrySide side, int amount, {TransactionKind kind = TransactionKind.standard}) =>
      Transaction(
        id: id,
        accountId: loanId,
        kind: kind,
        occurredAt: DateTime(2026, 2, 1),
        description: id,
        side: side,
        amount: php(amount),
      );

  test('counts only the loan’s credits as payments, not the opening balance', () async {
    final transactions = FakeTransactionRepository()
      ..transactions.addAll([
        entry('opening', EntrySide.debit, 1200000, kind: TransactionKind.openingBalance),
        entry('payment-1', EntrySide.credit, 100000),
        entry('payment-2', EntrySide.credit, 50000),
        entry('fee', EntrySide.debit, 2000),
      ])
      ..transactions.add(
        Transaction(
          id: 'other',
          accountId: walletId,
          occurredAt: DateTime(2026, 2, 1),
          description: 'other account',
          side: EntrySide.credit,
          amount: php(999999),
        ),
      );

    final schedule = await GetLoanAmortization(transactions)(loan);

    expect(schedule.totalPaid, php(150000));
    expect(schedule.payments[0].isPaid, isTrue);
    expect(schedule.payments[1].amountPaid, php(50000));
  });
}
