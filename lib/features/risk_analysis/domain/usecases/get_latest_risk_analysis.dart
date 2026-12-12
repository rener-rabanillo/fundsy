import 'package:fundsy/features/risk_analysis/domain/entities/risk_analysis.dart';
import 'package:fundsy/features/risk_analysis/domain/repositories/risk_analysis_repository.dart';

/// The latest risk analysis the server kept for the user, or null.
class GetLatestRiskAnalysis {
  const GetLatestRiskAnalysis(this._repository);

  final RiskAnalysisRepository _repository;

  Future<RiskAnalysis?> call() => _repository.latest();
}
