import 'package:fundsy/features/risk_analysis/domain/entities/risk_analysis.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_assumptions.dart';

abstract interface class RiskAnalysisRepository {
  /// Runs a risk analysis of the user's synced data on the server (a few
  /// seconds; the same data gives the same answer).
  ///
  /// Throws `RuleViolationException` (`AppErrorCode.riskHistoryTooShort`,
  /// args `months`) when there are fewer than three complete months of
  /// history and [estimates] is null, `ServiceUnavailableException` when offline or
  /// when the server can't answer, and `AuthException` (`tooManyRequests`)
  /// after too many runs in an hour.
  Future<RiskAnalysis> analyze(
    RiskAssumptions assumptions, {
    RiskEstimates? estimates,
    required DateTime now,
    required String languageCode,
  });

  /// The latest analysis the server kept, or null. Throws like [analyze].
  Future<RiskAnalysis?> latest();
}
