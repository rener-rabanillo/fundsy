import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_analysis.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_assumptions.dart';
import 'package:fundsy/features/search/domain/entities/search_result.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

import 'l10n.dart';

// Domain enums in the user's language. The domain's own `label`s are English
// and not shown in the UI.

extension AccountTypeL10n on AccountType {
  String l10nLabel(BuildContext context) => switch (this) {
    AccountType.cash => context.l10n.accountTypeCash,
    AccountType.credit => context.l10n.accountTypeCredit,
    AccountType.asset => context.l10n.accountTypeAsset,
    AccountType.liability => context.l10n.accountTypeLiability,
    AccountType.loan => context.l10n.accountTypeLoan,
  };
}

extension CategoryTypeL10n on CategoryType {
  String l10nLabel(BuildContext context) => switch (this) {
    CategoryType.income => context.l10n.categoryTypeIncome,
    CategoryType.expense => context.l10n.categoryTypeExpense,
  };
}

extension GoalTypeL10n on GoalType {
  String l10nLabel(BuildContext context) => switch (this) {
    GoalType.variable => context.l10n.goalTypeVariable,
    GoalType.fixed => context.l10n.goalTypeFixed,
  };
}

extension FrequencyL10n on Frequency {
  String l10nLabel(BuildContext context) => switch (this) {
    Frequency.daily => context.l10n.frequencyDaily,
    Frequency.weekly => context.l10n.frequencyWeekly,
    Frequency.biWeekly => context.l10n.frequencyBiWeekly,
    Frequency.semiMonthly => context.l10n.frequencySemiMonthly,
    Frequency.monthly => context.l10n.frequencyMonthly,
    Frequency.quarterly => context.l10n.frequencyQuarterly,
    Frequency.semiAnnually => context.l10n.frequencySemiAnnually,
    Frequency.annually => context.l10n.frequencyAnnually,
  };
}

extension DayCountConventionL10n on DayCountConvention {
  /// Technical names, the same in every language.
  String l10nLabel(BuildContext context) => label;
}

extension ReportPeriodL10n on ReportPeriod {
  String l10nShortLabel(BuildContext context) => switch (this) {
    ReportPeriod.week => context.l10n.reportPeriodWeekShort,
    ReportPeriod.month => context.l10n.reportPeriodMonthShort,
    ReportPeriod.year => context.l10n.reportPeriodYearShort,
  };

  String l10nLabel(BuildContext context) => switch (this) {
    ReportPeriod.week => context.l10n.reportPeriodWeek,
    ReportPeriod.month => context.l10n.reportPeriodMonth,
    ReportPeriod.year => context.l10n.reportPeriodYear,
  };
}

extension SearchKindL10n on SearchKind {
  String l10nLabel(BuildContext context) => switch (this) {
    SearchKind.accounts => context.l10n.searchKindAccounts,
    SearchKind.categories => context.l10n.searchKindCategories,
    SearchKind.goals => context.l10n.searchKindGoals,
    SearchKind.transactions => context.l10n.searchKindTransactions,
  };
}

extension TransactionTypeL10n on TransactionType {
  String l10nLabel(BuildContext context) => switch (this) {
    TransactionType.inflow => context.l10n.transactionTypeIncome,
    TransactionType.outflow => context.l10n.transactionTypeExpense,
    TransactionType.transfer => context.l10n.transactionTypeTransfer,
  };
}

extension TransactionSortL10n on TransactionSort {
  String l10nLabel(BuildContext context) => switch (this) {
    TransactionSort.newestFirst => context.l10n.transactionSortNewestFirst,
    TransactionSort.oldestFirst => context.l10n.transactionSortOldestFirst,
    TransactionSort.highestAmount => context.l10n.transactionSortHighestAmount,
    TransactionSort.lowestAmount => context.l10n.transactionSortLowestAmount,
  };
}

extension TransactionPeriodL10n on TransactionPeriod {
  String l10nLabel(BuildContext context) => switch (this) {
    TransactionPeriod.upcoming => context.l10n.transactionPeriodUpcoming,
    TransactionPeriod.today => context.l10n.transactionPeriodToday,
    TransactionPeriod.yesterday => context.l10n.transactionPeriodYesterday,
    TransactionPeriod.thisWeek => context.l10n.transactionPeriodThisWeek,
    TransactionPeriod.lastWeek => context.l10n.transactionPeriodLastWeek,
    TransactionPeriod.thisMonth => context.l10n.transactionPeriodThisMonth,
    TransactionPeriod.lastMonth => context.l10n.transactionPeriodLastMonth,
    TransactionPeriod.longAgo => context.l10n.transactionPeriodLongAgo,
  };
}

extension DefaultCategoryL10n on DefaultCategory {
  /// The name a default category is created with. Takes [AppLocalizations]
  /// because seeding runs outside the widget tree.
  String l10nName(AppLocalizations l10n) => switch (this) {
    DefaultCategory.salary => l10n.defaultCategorySalary,
    DefaultCategory.bonus => l10n.defaultCategoryBonus,
    DefaultCategory.commission => l10n.defaultCategoryCommission,
    DefaultCategory.freelanceWork => l10n.defaultCategoryFreelanceWork,
    DefaultCategory.businessIncome => l10n.defaultCategoryBusinessIncome,
    DefaultCategory.earnedInterest => l10n.defaultCategoryEarnedInterest,
    DefaultCategory.investmentReturns => l10n.defaultCategoryInvestmentReturns,
    DefaultCategory.rentalIncome => l10n.defaultCategoryRentalIncome,
    DefaultCategory.allowance => l10n.defaultCategoryAllowance,
    DefaultCategory.remittancesReceived => l10n.defaultCategoryRemittancesReceived,
    DefaultCategory.pension => l10n.defaultCategoryPension,
    DefaultCategory.giftsReceived => l10n.defaultCategoryGiftsReceived,
    DefaultCategory.refunds => l10n.defaultCategoryRefunds,
    DefaultCategory.otherIncome => l10n.defaultCategoryOtherIncome,
    DefaultCategory.food => l10n.defaultCategoryFood,
    DefaultCategory.groceries => l10n.defaultCategoryGroceries,
    DefaultCategory.transportation => l10n.defaultCategoryTransportation,
    DefaultCategory.fuel => l10n.defaultCategoryFuel,
    DefaultCategory.rentHousing => l10n.defaultCategoryRentHousing,
    DefaultCategory.bills => l10n.defaultCategoryBills,
    DefaultCategory.electricity => l10n.defaultCategoryElectricity,
    DefaultCategory.water => l10n.defaultCategoryWater,
    DefaultCategory.internetPhone => l10n.defaultCategoryInternetPhone,
    DefaultCategory.mobileLoad => l10n.defaultCategoryMobileLoad,
    DefaultCategory.health => l10n.defaultCategoryHealth,
    DefaultCategory.insurance => l10n.defaultCategoryInsurance,
    DefaultCategory.education => l10n.defaultCategoryEducation,
    DefaultCategory.kids => l10n.defaultCategoryKids,
    DefaultCategory.familySupport => l10n.defaultCategoryFamilySupport,
    DefaultCategory.clothing => l10n.defaultCategoryClothing,
    DefaultCategory.personalCare => l10n.defaultCategoryPersonalCare,
    DefaultCategory.entertainment => l10n.defaultCategoryEntertainment,
    DefaultCategory.subscriptions => l10n.defaultCategorySubscriptions,
    DefaultCategory.shopping => l10n.defaultCategoryShopping,
    DefaultCategory.travel => l10n.defaultCategoryTravel,
    DefaultCategory.giftsDonations => l10n.defaultCategoryGiftsDonations,
    DefaultCategory.pets => l10n.defaultCategoryPets,
    DefaultCategory.homeMaintenance => l10n.defaultCategoryHomeMaintenance,
    DefaultCategory.governmentContributions => l10n.defaultCategoryGovernmentContributions,
    DefaultCategory.taxesFees => l10n.defaultCategoryTaxesFees,
    DefaultCategory.creditCardPayments => l10n.defaultCategoryCreditCardPayments,
    DefaultCategory.loanPayments => l10n.defaultCategoryLoanPayments,
    DefaultCategory.savings => l10n.defaultCategorySavings,
    DefaultCategory.miscellaneous => l10n.defaultCategoryMiscellaneous,
  };
}

extension RiskLevelL10n on RiskLevel {
  String l10nLabel(BuildContext context) => switch (this) {
    RiskLevel.low => context.l10n.riskLevelLow,
    RiskLevel.moderate => context.l10n.riskLevelModerate,
    RiskLevel.high => context.l10n.riskLevelHigh,
    RiskLevel.critical => context.l10n.riskLevelCritical,
  };
}

extension RiskKindL10n on RiskKind {
  String l10nLabel(BuildContext context) => switch (this) {
    RiskKind.cashShortfall => context.l10n.riskKindCashShortfall,
    RiskKind.unpaidObligations => context.l10n.riskKindUnpaidObligations,
    RiskKind.netWorthDecline => context.l10n.riskKindNetWorthDecline,
    RiskKind.lowEmergencyFund => context.l10n.riskKindLowEmergencyFund,
    RiskKind.incomeLoss => context.l10n.riskKindIncomeLoss,
    RiskKind.debtOverdue => context.l10n.riskKindDebtOverdue,
    RiskKind.debtOffTrack => context.l10n.riskKindDebtOffTrack,
    RiskKind.goalMissed => context.l10n.riskKindGoalMissed,
    RiskKind.goalOffTrack => context.l10n.riskKindGoalOffTrack,
    RiskKind.budgetOverrun => context.l10n.riskKindBudgetOverrun,
    RiskKind.unknown => context.l10n.riskKindUnknown,
  };
}

extension RecommendationPriorityL10n on RecommendationPriority {
  String l10nLabel(BuildContext context) => switch (this) {
    RecommendationPriority.high => context.l10n.riskPriorityHigh,
    RecommendationPriority.medium => context.l10n.riskPriorityMedium,
    RecommendationPriority.low => context.l10n.riskPriorityLow,
  };
}

extension IncomeStabilityL10n on IncomeStability {
  String l10nLabel(BuildContext context) => switch (this) {
    IncomeStability.stable => context.l10n.incomeStabilityStable,
    IncomeStability.variable => context.l10n.incomeStabilityVariable,
    IncomeStability.freelance => context.l10n.incomeStabilityFreelance,
  };
}

extension IncomeLossRiskL10n on IncomeLossRisk {
  String l10nLabel(BuildContext context) => switch (this) {
    IncomeLossRisk.none => context.l10n.incomeLossRiskNone,
    IncomeLossRisk.low => context.l10n.incomeLossRiskLow,
    IncomeLossRisk.medium => context.l10n.incomeLossRiskMedium,
    IncomeLossRisk.high => context.l10n.incomeLossRiskHigh,
  };
}

extension EmergencyFrequencyL10n on EmergencyFrequency {
  String l10nLabel(BuildContext context) => switch (this) {
    EmergencyFrequency.none => context.l10n.emergencyFrequencyNone,
    EmergencyFrequency.rare => context.l10n.emergencyFrequencyRare,
    EmergencyFrequency.occasional => context.l10n.emergencyFrequencyOccasional,
    EmergencyFrequency.frequent => context.l10n.emergencyFrequencyFrequent,
  };
}

extension DebtStrategyL10n on DebtStrategy {
  String l10nLabel(BuildContext context) => switch (this) {
    DebtStrategy.avalanche => context.l10n.debtStrategyAvalanche,
    DebtStrategy.snowball => context.l10n.debtStrategySnowball,
  };
}
