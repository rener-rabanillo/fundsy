import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';

/// How serious a risk (or the whole picture) is. A risk's level comes from its
/// score (likelihood level × impact level, 1–25); the overall level from the
/// 0–100 gauge score. Both are computed by the server's simulation.
enum RiskLevel {
  low('Low'),
  moderate('Moderate'),
  high('High'),
  critical('Critical');

  const RiskLevel(this.label);

  final String label;
}

/// What a risk event is about. [unknown] keeps the app working if the server
/// adds a kind this version doesn't know.
enum RiskKind {
  cashShortfall('Cash shortfall'),
  unpaidObligations('Unpaid bills'),
  netWorthDecline('Net worth decline'),
  lowEmergencyFund('Low emergency fund'),
  incomeLoss('Income loss'),
  debtOverdue('Overdue debt'),
  debtOffTrack('Debt off track'),
  goalMissed('Missed goal'),
  goalOffTrack('Goal off track'),
  budgetOverrun('Budget overrun'),
  unknown('Risk');

  const RiskKind(this.label);

  final String label;
}

enum RecommendationPriority {
  high('High'),
  medium('Medium'),
  low('Low');

  const RecommendationPriority(this.label);

  final String label;
}

/// The screen a recommendation's button opens. The app only opens it: the user
/// makes (and confirms) any change there.
enum RecommendationAction {
  adjustBudget('Adjust budget'),
  reduceSpending('Reduce spending'),
  fundGoal('Fund goal'),
  payDebt('Pay debt'),
  buildEmergencyFund('Build emergency fund'),
  reviewSchedules('Review scheduled transactions'),
  none('None');

  const RecommendationAction(this.label);

  final String label;
}

enum RiskSubjectKind {
  account('Account'),
  goal('Goal'),
  category('Category');

  const RiskSubjectKind(this.label);

  final String label;
}

/// The record a risk or a recommendation is about.
final class RiskSubject {
  const RiskSubject({required this.kind, required this.id, required this.label});

  final RiskSubjectKind kind;
  final String id;

  /// The record's name when the analysis ran.
  final String label;
}

/// The gauge card: the overall score (0–100, low on the left) with Fundsy's
/// headline and explanation. The texts are null when the AI couldn't answer.
final class RiskEvaluation {
  const RiskEvaluation({required this.score, required this.level, this.headline, this.body});

  final int score;
  final RiskLevel level;
  final String? headline;
  final String? body;
}

/// One bar of the net worth chart: the share of simulated futures whose net
/// worth ended in [min, max). A null bound is open-ended (the tails).
final class NetWorthBin {
  const NetWorthBin({required this.min, required this.max, required this.probability});

  final Money? min;
  final Money? max;

  /// 0–1.
  final Fixed probability;
}

/// The figures the simulation started from.
final class RiskIndicators {
  const RiskIndicators({
    required this.averageMonthlyIncome,
    required this.averageMonthlyExpenses,
    required this.liquidCash,
    required this.totalDebt,
    required this.monthlyDebtPayments,
    this.emergencyFundMonths,
    this.debtToIncomeRatio,
    this.savingsRate,
  });

  final Money averageMonthlyIncome;
  final Money averageMonthlyExpenses;
  final Money liquidCash;
  final Money totalDebt;
  final Money monthlyDebtPayments;

  /// Months of spending the cash covers (null without spending).
  final Fixed? emergencyFundMonths;

  /// 0–1 shares (null without income).
  final Fixed? debtToIncomeRatio;
  final Fixed? savingsRate;
}

/// A risk event and its score: [score] = [likelihood] × [impact], each level
/// 1–5. [probability] is the share of simulated futures where it happened,
/// [impactAmount] the average loss when it did.
final class RiskEvent {
  const RiskEvent({
    required this.eventId,
    required this.kind,
    required this.subject,
    required this.probability,
    required this.impactAmount,
    required this.likelihood,
    required this.impact,
    required this.score,
    required this.level,
    this.title,
    this.explanation,
  });

  final String eventId;
  final RiskKind kind;
  final RiskSubject? subject;

  /// 0–1.
  final Fixed probability;
  final Money impactAmount;
  final int likelihood;
  final int impact;
  final int score;
  final RiskLevel level;

  /// Fundsy's wording (null when the AI couldn't answer).
  final String? title;
  final String? explanation;
}

final class RiskRecommendation {
  const RiskRecommendation({
    required this.id,
    required this.priority,
    required this.title,
    required this.body,
    required this.action,
    this.target,
    this.relatedEventIds = const [],
  });

  final String id;
  final RecommendationPriority priority;
  final String title;
  final String body;
  final RecommendationAction action;

  /// The budget category, goal or account [action] opens, when it needs one.
  final RiskSubject? target;
  final List<String> relatedEventIds;
}

/// The result of a risk analysis: thousands of simulated futures of the
/// user's finances over [horizonMonths], scored and explained.
final class RiskAnalysis {
  const RiskAnalysis({
    required this.generatedAt,
    required this.simulations,
    required this.horizonMonths,
    required this.endMonth,
    required this.historyMonths,
    required this.usedEstimates,
    required this.narrativeAvailable,
    required this.evaluation,
    required this.indicators,
    required this.currentNetWorth,
    required this.medianNetWorth,
    required this.probabilityNetWorthIncrease,
    required this.distribution,
    required this.risks,
    required this.recommendations,
    this.chartCaption,
  });

  final DateTime generatedAt;
  final int simulations;
  final int horizonMonths;

  /// The last simulated month.
  final YearMonth endMonth;

  /// Complete months of history the simulation learned from (0 with estimates).
  final int historyMonths;

  /// True when the user's estimates stood in for a short history.
  final bool usedEstimates;

  /// False when Fundsy's explanation and recommendations are missing (the AI
  /// was unavailable); the numbers are still valid.
  final bool narrativeAvailable;

  final RiskEvaluation evaluation;
  final RiskIndicators indicators;
  final Money currentNetWorth;

  /// The middle outcome at [endMonth]: half the futures end above it.
  final Money medianNetWorth;
  final Fixed probabilityNetWorthIncrease;

  /// Net worth at [endMonth], most probable range first.
  final List<NetWorthBin> distribution;
  final String? chartCaption;

  /// Most serious first.
  final List<RiskEvent> risks;

  /// Most important first.
  final List<RiskRecommendation> recommendations;
}
