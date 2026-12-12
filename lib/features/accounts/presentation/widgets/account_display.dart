import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/track_bar.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/l10n/l10n.dart';

/// How accounts are labelled and how their balances are shown. This is the
/// one place that decides the display of balances: every balance is shown
/// with its sign and turns red when negative. So an asset is positive unless
/// it's overspent, and a credit, liability or loan balance is negative while
/// money is owed and positive once it's overpaid.
extension AccountDisplay on Account {
  /// The subheading under the account name.
  String kindLabel(BuildContext context) => switch (this) {
    CashAccount(type: AccountType.asset) => context.l10n.kindAsset,
    CashAccount(:final isDemandDeposit) => isDemandDeposit ? context.l10n.kindDemandDeposit : context.l10n.kindCash,
    CreditAccount() => context.l10n.kindCreditCard,
    LiabilityAccount() => context.l10n.kindLiability,
    LoanAccount() => context.l10n.kindLoan,
  };

  /// True for accounts whose balance is money owed.
  bool get isOwed => switch (type) {
    AccountType.cash || AccountType.asset => false,
    AccountType.credit || AccountType.liability || AccountType.loan => true,
  };

  String balanceLabel(BuildContext context) => isOwed ? context.l10n.outstandingBalance : context.l10n.currentBalance;

  /// The balance's color: red when negative, else [normal].
  Color balanceColor(BuildContext context, Color normal) => balance.isNegative ? context.debitColor : normal;
}

extension CreditAccountDisplay on CreditAccount {
  /// Share of the credit limit in use, 0–1 (for the usage bar only).
  double get usedFraction => creditLimit.isZero ? 0.0 : (-balance).dividedBy(creditLimit).clamp(0.0, 1.0);

  /// e.g. `20.00% used`.
  String usedLabel(BuildContext context) {
    final percent = creditLimit.isZero ? 0.0 : (-balance).dividedBy(creditLimit) * 100;
    return context.l10n.percentUsed((percent < 0 ? 0.0 : percent).toStringAsFixed(2));
  }

  /// e.g. `₱8,000.00 remaining`.
  String remainingLabel(BuildContext context) => context.l10n.amountRemaining('$availableCredit');

  /// The credit track bar fills up in red like a bottle: each purchase adds
  /// the used share of the limit, each payment drains it, and it's full once
  /// the balance reaches the limit.
  ({double fraction, Color color}) get creditTrack => (fraction: usedFraction, color: TrackColors.overspent);
}
