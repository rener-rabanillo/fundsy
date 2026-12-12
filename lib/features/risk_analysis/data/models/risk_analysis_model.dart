import 'package:money2/money2.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_analysis.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_assumptions.dart';

/// The JSON of `POST /ai/risk-analysis` and `GET /ai/risk-analysis/latest`
/// (fundsy-api `riskAnalysis.service.js`, documented in its `api.md`).
/// Amounts are integer minor units; probabilities and shares are 0–1.
abstract final class RiskAnalysisModel {
  static const int _shareDigits = 4;

  /// `{ now, language, horizon_months, assumptions, estimates? }`. Only the
  /// assumptions the app asks about are sent; the server fills in the rest.
  static Map<String, Object?> request(
    RiskAssumptions assumptions, {
    RiskEstimates? estimates,
    required DateTime now,
    required String languageCode,
  }) => {
    'now': DbCodecs.encodeLocalDateTime(now),
    'language': languageCode == 'fil' ? 'fil' : 'en',
    'horizon_months': assumptions.horizonMonths,
    'assumptions': {
      'income_stability': assumptions.incomeStability.name,
      'income_loss_risk': assumptions.incomeLossRisk.name,
      'emergency_frequency': assumptions.emergencyFrequency.name,
      'debt_strategy': assumptions.debtStrategy.name,
      'extra_debt_payment': assumptions.extraDebtPayment == null
          ? 0
          : DbCodecs.encodeMoney(assumptions.extraDebtPayment!),
    },
    if (estimates != null)
      'estimates': {
        'monthly_income': DbCodecs.encodeMoney(estimates.monthlyIncome),
        'monthly_expenses': DbCodecs.encodeMoney(estimates.monthlyExpenses),
      },
  };

  /// Reads `data.analysis`. Returns null when it is null (no analysis yet);
  /// throws [FormatException] when the shape is wrong.
  static RiskAnalysis? fromData(Map<String, Object?> data, Currency currency) {
    final json = data['analysis'];
    if (json == null) return null;
    if (json is! Map<String, Object?>) throw const FormatException('analysis is not an object');
    return _analysis(_Reader(json), currency);
  }

  static RiskAnalysis _analysis(_Reader r, Currency currency) {
    Money money(_Reader reader, String key) => DbCodecs.decodeMoney(reader.integer(key), currency);
    final overall = r.object('overall');
    final indicators = r.object('indicators');
    final netWorth = r.object('net_worth');

    return RiskAnalysis(
      generatedAt: DateTime.parse(r.string('generated_at')).toLocal(),
      simulations: r.integer('simulations'),
      horizonMonths: r.integer('horizon_months'),
      endMonth: _month(r.string('end_month')),
      historyMonths: r.integer('history_months'),
      usedEstimates: r.boolean('used_estimates'),
      narrativeAvailable: r.boolean('narrative_available'),
      evaluation: RiskEvaluation(
        score: overall.integer('score'),
        level: _level(overall.string('level')),
        headline: overall.optionalString('headline'),
        body: overall.optionalString('body'),
      ),
      indicators: RiskIndicators(
        averageMonthlyIncome: money(indicators, 'avg_monthly_income'),
        averageMonthlyExpenses: money(indicators, 'avg_monthly_expenses'),
        liquidCash: money(indicators, 'liquid_cash'),
        totalDebt: money(indicators, 'total_debt'),
        monthlyDebtPayments: money(indicators, 'monthly_debt_payments'),
        emergencyFundMonths: indicators.optionalFixed('emergency_fund_months', 1),
        debtToIncomeRatio: indicators.optionalFixed('debt_to_income_ratio', _shareDigits),
        savingsRate: indicators.optionalFixed('savings_rate', _shareDigits),
      ),
      currentNetWorth: money(netWorth, 'current'),
      medianNetWorth: DbCodecs.decodeMoney(netWorth.object('percentiles').integer('p50'), currency),
      probabilityNetWorthIncrease: netWorth.fixed('probability_increase', _shareDigits),
      distribution: [
        for (final bin in netWorth.objects('distribution'))
          NetWorthBin(
            min: DbCodecs.decodeMoneyOrNull(bin.optionalInteger('min'), currency),
            max: DbCodecs.decodeMoneyOrNull(bin.optionalInteger('max'), currency),
            probability: bin.fixed('probability', _shareDigits),
          ),
      ],
      chartCaption: netWorth.optionalString('caption'),
      risks: [
        for (final risk in r.objects('risks'))
          RiskEvent(
            eventId: risk.string('event_id'),
            kind: _kind(risk.string('kind')),
            subject: _subject(risk.optionalObject('subject')),
            probability: risk.fixed('probability', _shareDigits),
            impactAmount: money(risk, 'impact_amount'),
            likelihood: risk.integer('likelihood'),
            impact: risk.integer('impact'),
            score: risk.integer('score'),
            level: _level(risk.string('level')),
            title: risk.optionalString('title'),
            explanation: risk.optionalString('explanation'),
          ),
      ],
      recommendations: [
        for (final item in r.objects('recommendations'))
          RiskRecommendation(
            id: item.string('id'),
            priority: switch (item.string('priority')) {
              'high' => RecommendationPriority.high,
              'low' => RecommendationPriority.low,
              _ => RecommendationPriority.medium,
            },
            title: item.string('title'),
            body: item.string('body'),
            action: _action(item.object('action').string('type')),
            target: _subject(item.object('action').optionalObject('target')),
            relatedEventIds: [
              for (final id in item.list('related_event_ids'))
                if (id is String) id,
            ],
          ),
      ],
    );
  }

  static YearMonth _month(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(value);
    if (match == null) throw FormatException('bad month', value);
    return YearMonth(int.parse(match[1]!), int.parse(match[2]!));
  }

  static RiskLevel _level(String value) => switch (value) {
    'moderate' => RiskLevel.moderate,
    'high' => RiskLevel.high,
    'critical' => RiskLevel.critical,
    _ => RiskLevel.low,
  };

  static RiskKind _kind(String value) => switch (value) {
    'cash_shortfall' => RiskKind.cashShortfall,
    'unpaid_obligations' => RiskKind.unpaidObligations,
    'net_worth_decline' => RiskKind.netWorthDecline,
    'low_emergency_fund' => RiskKind.lowEmergencyFund,
    'income_loss' => RiskKind.incomeLoss,
    'debt_overdue' => RiskKind.debtOverdue,
    'debt_off_track' => RiskKind.debtOffTrack,
    'goal_missed' => RiskKind.goalMissed,
    'goal_off_track' => RiskKind.goalOffTrack,
    'budget_overrun' => RiskKind.budgetOverrun,
    _ => RiskKind.unknown,
  };

  static RecommendationAction _action(String value) => switch (value) {
    'adjust_budget' => RecommendationAction.adjustBudget,
    'reduce_spending' => RecommendationAction.reduceSpending,
    'fund_goal' => RecommendationAction.fundGoal,
    'pay_debt' => RecommendationAction.payDebt,
    'build_emergency_fund' => RecommendationAction.buildEmergencyFund,
    'review_schedules' => RecommendationAction.reviewSchedules,
    _ => RecommendationAction.none,
  };

  static RiskSubject? _subject(_Reader? r) {
    if (r == null) return null;
    final kind = switch (r.string('kind')) {
      'account' => RiskSubjectKind.account,
      'goal' => RiskSubjectKind.goal,
      'category' => RiskSubjectKind.category,
      _ => null,
    };
    final id = r.optionalString('id');
    if (kind == null || id == null) return null;
    return RiskSubject(kind: kind, id: id, label: r.optionalString('label') ?? '');
  }
}

/// Typed reads from a JSON object; a missing or mistyped field is a
/// [FormatException] naming the key (never the value: it may be financial).
final class _Reader {
  const _Reader(this._json);

  final Map<String, Object?> _json;

  Never _bad(String key) => throw FormatException('bad field', key);

  String string(String key) => switch (_json[key]) {
    final String value => value,
    _ => _bad(key),
  };

  String? optionalString(String key) => switch (_json[key]) {
    final String value when value.trim().isNotEmpty => value.trim(),
    null || String() => null,
    _ => _bad(key),
  };

  int integer(String key) => switch (_json[key]) {
    final int value => value,
    final double value when value == value.roundToDouble() => value.toInt(),
    _ => _bad(key),
  };

  int? optionalInteger(String key) => _json[key] == null ? null : integer(key);

  bool boolean(String key) => switch (_json[key]) {
    final bool value => value,
    _ => _bad(key),
  };

  Fixed fixed(String key, int digits) => switch (_json[key]) {
    final num value => Fixed.fromNum(value, decimalDigits: digits),
    _ => _bad(key),
  };

  Fixed? optionalFixed(String key, int digits) => _json[key] == null ? null : fixed(key, digits);

  _Reader object(String key) => switch (_json[key]) {
    final Map<String, Object?> value => _Reader(value),
    _ => _bad(key),
  };

  _Reader? optionalObject(String key) => _json[key] == null ? null : object(key);

  List<Object?> list(String key) => switch (_json[key]) {
    final List<Object?> value => value,
    null => const [],
    _ => _bad(key),
  };

  Iterable<_Reader> objects(String key) => list(key).map(
    (item) => switch (item) {
      final Map<String, Object?> value => _Reader(value),
      _ => _bad(key),
    },
  );
}
