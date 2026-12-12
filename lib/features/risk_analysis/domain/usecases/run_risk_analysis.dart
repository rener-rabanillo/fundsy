import 'package:fundsy/features/risk_analysis/domain/entities/risk_analysis.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_assumptions.dart';
import 'package:fundsy/features/risk_analysis/domain/repositories/risk_analysis_repository.dart';

/// Simulates the user's finances under [RiskAssumptions] and returns the
/// scored risks with Fundsy's explanation and recommendations.
class RunRiskAnalysis {
  const RunRiskAnalysis(this._repository);

  final RiskAnalysisRepository _repository;

  /// Throws [ArgumentError] for a horizon the server doesn't simulate or
  /// negative amounts.
  Future<RiskAnalysis> call(
    RiskAssumptions assumptions, {
    RiskEstimates? estimates,
    required DateTime now,
    required String languageCode,
  }) {
    if (!RiskAssumptions.horizons.contains(assumptions.horizonMonths)) {
      throw ArgumentError.value(
        assumptions.horizonMonths,
        'horizonMonths',
        'must be one of ${RiskAssumptions.horizons}',
      );
    }
    if (assumptions.extraDebtPayment?.isNegative ?? false) {
      throw ArgumentError.value(assumptions.extraDebtPayment, 'extraDebtPayment', 'must not be negative');
    }
    if (estimates != null && (estimates.monthlyIncome.isNegative || estimates.monthlyExpenses.isNegative)) {
      throw ArgumentError.value(estimates, 'estimates', 'must not be negative');
    }
    return _repository.analyze(assumptions, estimates: estimates, now: now, languageCode: languageCode);
  }
}
