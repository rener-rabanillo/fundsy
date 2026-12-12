import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/risk_analysis/data/models/risk_analysis_model.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_analysis.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_assumptions.dart';

import '../../../../helpers/fixtures.dart';

/// A `data` object shaped like fundsy-api's risk analysis answer.
Map<String, Object?> analysisData({Map<String, Object?> overrides = const {}}) => {
  'analysis': {
    'id': '01936f4e-0000-7000-8000-0000000000f1',
    'generated_at': '2026-12-12T02:00:00.000Z',
    'input_hash': 'a' * 64,
    'engine_version': '1.0.0',
    'simulations': 10000,
    'horizon_months': 12,
    'start_month': '2027-01',
    'end_month': '2027-12',
    'history_months': 12,
    'used_estimates': false,
    'language': 'en',
    'currency_code': 'PHP',
    'narrative_available': true,
    'overall': {
      'score': 18,
      'level': 'low',
      'headline': 'You are less likely to experience financial risk',
      'body': 'Your emergency fund covers over 6 months of living expenses.',
    },
    'indicators': {
      'avg_monthly_income': 5000000,
      'avg_monthly_expenses': 3000000,
      'liquid_cash': 20000000,
      'total_debt': 1000000,
      'monthly_debt_payments': 700000,
      'emergency_fund_months': 6.7,
      'debt_to_income_ratio': 0.14,
      'savings_rate': null,
    },
    'net_worth': {
      'current': 19000000,
      'mean': 21000000,
      'percentiles': {'p5': 15000000, 'p50': 21500000, 'p95': 26000000},
      'probability_increase': 0.83,
      'distribution': [
        {'min': 20000000, 'max': 22500000, 'probability': 0.4},
        {'min': null, 'max': 17500000, 'probability': 0.05},
        {'min': 25000000, 'max': null, 'probability': 0.02},
      ],
      'monthly': <Object?>[],
      'caption': 'Where your net worth may land by December 2027',
    },
    'liquidity': <String, Object?>{},
    'risks': [
      {
        'event_id': 'budget_overrun:c1',
        'kind': 'budget_overrun',
        'subject': {'kind': 'category', 'id': foodId, 'label': 'Food'},
        'probability': 0.45,
        'impact_amount': 250000,
        'likelihood': 3,
        'impact': 1,
        'score': 3,
        'level': 'low',
        'title': 'Food budget may run out',
        'explanation': null,
      },
      {
        'event_id': 'mystery',
        'kind': 'something_new',
        'subject': null,
        'probability': 0.02,
        'impact_amount': 0,
        'likelihood': 1,
        'impact': 1,
        'score': 1,
        'level': 'low',
        'title': null,
        'explanation': null,
      },
    ],
    'recommendations': [
      {
        'id': 'r1',
        'priority': 'high',
        'title': 'Raise your food budget',
        'body': 'Move a little more into food each month.',
        'related_event_ids': ['budget_overrun:c1'],
        'action': {
          'type': 'adjust_budget',
          'target': {'kind': 'category', 'id': foodId, 'label': 'Food'},
        },
      },
    ],
    'debts': <Object?>[],
    'goals': <Object?>[],
    'budgets': <Object?>[],
    ...overrides,
  },
};

void main() {
  group('request', () {
    test('sends the assumptions, minor-unit amounts and estimates', () {
      final request = RiskAnalysisModel.request(
        const RiskAssumptions(
          horizonMonths: 24,
          incomeStability: IncomeStability.freelance,
          incomeLossRisk: IncomeLossRisk.high,
          emergencyFrequency: EmergencyFrequency.rare,
          debtStrategy: DebtStrategy.snowball,
        ).copyWith(extraDebtPayment: () => php(150000)),
        estimates: RiskEstimates(monthlyIncome: php(4000000), monthlyExpenses: php(2500000)),
        now: DateTime(2026, 12, 12, 9, 30),
        languageCode: 'fil',
      );
      expect(request, {
        'now': '2026-12-12T09:30:00',
        'language': 'fil',
        'horizon_months': 24,
        'assumptions': {
          'income_stability': 'freelance',
          'income_loss_risk': 'high',
          'emergency_frequency': 'rare',
          'debt_strategy': 'snowball',
          'extra_debt_payment': 150000,
        },
        'estimates': {'monthly_income': 4000000, 'monthly_expenses': 2500000},
      });
    });

    test('falls back to English and leaves estimates out when there are none', () {
      final request = RiskAnalysisModel.request(
        const RiskAssumptions(),
        now: DateTime(2026, 12, 12),
        languageCode: 'ja',
      );
      expect(request['language'], 'en');
      expect(request.containsKey('estimates'), isFalse);
      expect((request['assumptions']! as Map)['extra_debt_payment'], 0);
    });
  });

  group('fromData', () {
    test('reads the whole analysis', () {
      final analysis = RiskAnalysisModel.fromData(analysisData(), currency)!;
      expect(analysis.simulations, 10000);
      expect(analysis.endMonth, YearMonth(2027, 12));
      expect(analysis.generatedAt.toUtc(), DateTime.utc(2026, 12, 12, 2));
      expect(analysis.evaluation.score, 18);
      expect(analysis.evaluation.level, RiskLevel.low);
      expect(analysis.evaluation.headline, 'You are less likely to experience financial risk');
      expect(analysis.indicators.liquidCash, php(20000000));
      expect(analysis.indicators.debtToIncomeRatio!.toDecimal().toDouble(), 0.14);
      expect(analysis.indicators.savingsRate, isNull);
      expect(analysis.currentNetWorth, php(19000000));
      expect(analysis.medianNetWorth, php(21500000));
      expect(analysis.probabilityNetWorthIncrease.toDecimal().toDouble(), 0.83);
      expect(analysis.chartCaption, 'Where your net worth may land by December 2027');
    });

    test('keeps the distribution in the server order with open ends as null', () {
      final bins = RiskAnalysisModel.fromData(analysisData(), currency)!.distribution;
      expect([for (final bin in bins) bin.probability.toDecimal().toDouble()], [0.4, 0.05, 0.02]);
      expect(bins[0].min, php(20000000));
      expect(bins[1].min, isNull);
      expect(bins[1].max, php(17500000));
      expect(bins[2].max, isNull);
    });

    test('reads risks, mapping unknown kinds to unknown', () {
      final risks = RiskAnalysisModel.fromData(analysisData(), currency)!.risks;
      expect(risks, hasLength(2));
      final food = risks.first;
      expect(food.kind, RiskKind.budgetOverrun);
      expect(food.subject!.kind, RiskSubjectKind.category);
      expect(food.subject!.id, foodId);
      expect(food.impactAmount, php(250000));
      expect(food.score, food.likelihood * food.impact);
      expect(food.explanation, isNull);
      expect(risks.last.kind, RiskKind.unknown);
      expect(risks.last.subject, isNull);
    });

    test('reads recommendations with their action and target', () {
      final recommendation = RiskAnalysisModel.fromData(analysisData(), currency)!.recommendations.single;
      expect(recommendation.priority, RecommendationPriority.high);
      expect(recommendation.action, RecommendationAction.adjustBudget);
      expect(recommendation.target!.id, foodId);
      expect(recommendation.relatedEventIds, ['budget_overrun:c1']);
    });

    test('returns null when there is no analysis yet', () {
      expect(RiskAnalysisModel.fromData({'analysis': null}, currency), isNull);
    });

    test('throws FormatException for a malformed answer', () {
      expect(
        () => RiskAnalysisModel.fromData(analysisData(overrides: {'simulations': 'many'}), currency),
        throwsFormatException,
      );
      expect(
        () => RiskAnalysisModel.fromData(analysisData(overrides: {'end_month': '2027-12-01'}), currency),
        throwsFormatException,
      );
      expect(() => RiskAnalysisModel.fromData({'analysis': 'oops'}, currency), throwsFormatException);
    });
  });
}
