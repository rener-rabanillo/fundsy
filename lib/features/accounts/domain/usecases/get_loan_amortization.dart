import 'package:money2/money2.dart';
import 'package:fundsy/features/accounts/domain/entities/amortization.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/repositories/transaction_repository.dart';

/// The amortization schedule of a loan, with the payments made so far.
/// Payments are the loan account's credits; the opening balance is not one.
class GetLoanAmortization {
  const GetLoanAmortization(this._transactions);

  final TransactionRepository _transactions;

  Future<AmortizationSchedule> call(LoanAccount loan) async {
    if (loan.id.trim().isEmpty) throw ArgumentError('Account ID is required.', 'loan');

    final transactions = await _transactions.getAll(accountId: loan.id);
    var paid = Money.fromIntWithCurrency(0, loan.principalAmount.currency);
    for (final transaction in transactions) {
      if (transaction.kind != TransactionKind.openingBalance && transaction.side == EntrySide.credit) {
        paid += transaction.amount;
      }
    }
    return AmortizationSchedule.forLoan(loan, totalPaid: paid);
  }
}
