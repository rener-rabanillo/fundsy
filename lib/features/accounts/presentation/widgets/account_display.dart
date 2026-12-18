import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/domain/app_icons.dart';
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
  /// The subheading under the account name. A cash or asset account (the
  /// "Cash or Bank Account" card) reads as what its icon shows: a bank
  /// account, an e-wallet or cash on hand. Other icons fall back on the
  /// details: earning interest means a bank account.
  String kindLabel(BuildContext context) => switch (this) {
    CashAccount(:final icon, :final type, :final isDemandDeposit) => switch (_CashKind.of(icon)) {
      _CashKind.bank => context.l10n.kindBankAccount,
      _CashKind.eWallet => context.l10n.kindEWallet,
      _CashKind.cash => context.l10n.kindCashOnHand,
      null when isDemandDeposit => context.l10n.kindBankAccount,
      null => type == AccountType.asset ? context.l10n.kindAsset : context.l10n.kindCashOnHand,
    },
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

/// What a cash or asset account's icon says it is.
enum _CashKind {
  bank,
  eWallet,
  cash;

  static const _eWallets = {'acc_ewallet', 'brand_gcash', 'brand_maya'};
  static const _banks = {'acc_bank', 'acc_debit_card', 'acc_payroll', 'acc_time_deposit'};
  static const _cash = {'acc_wallet', 'acc_cash', 'acc_coins', 'acc_piggy_bank', 'acc_jar', 'acc_safe'};

  /// Null when the icon doesn't say (investments, gold, legacy icons…).
  static _CashKind? of(String icon) {
    if (_eWallets.contains(icon)) return eWallet;
    if (_banks.contains(icon) || icon.startsWith(AppIcons.brandPrefix)) return bank;
    if (_cash.contains(icon)) return cash;
    return null;
  }
}
