import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/core/network/api_error_mapper.dart';
import 'package:fundsy/core/network/api_exception.dart';

/// The Fundsy server's risk analysis (a Monte Carlo simulation of the user's
/// synced data, explained by the server's AI). Returns the envelope's `data`.
abstract interface class RiskAnalysisRemoteDatasource {
  /// `POST /ai/risk-analysis` with a request built by `RiskAnalysisModel.request`.
  Future<Map<String, Object?>> analyze(Map<String, Object?> request);

  /// `GET /ai/risk-analysis/latest`.
  Future<Map<String, Object?>> latest();
}

/// A run simulates ten thousand futures and then asks the AI to explain them,
/// so it gets a longer receive timeout than other calls. Ten runs an hour per
/// user, then 429. `INSUFFICIENT_DATA` (too little history) becomes
/// [AppErrorCode.riskHistoryTooShort]; the engine being down or busy (503) is
/// [ServiceUnavailableException].
class ApiRiskAnalysisRemoteDatasource implements RiskAnalysisRemoteDatasource {
  const ApiRiskAnalysisRemoteDatasource(this._client);

  final ApiClient _client;

  /// 120 s for the run plus 90 s for a server waking from Render's free-plan sleep.
  static const Duration analysisTimeout = Duration(seconds: 210);

  @override
  Future<Map<String, Object?>> analyze(Map<String, Object?> request) async {
    try {
      return await _client.post('/ai/risk-analysis', body: request, receiveTimeout: analysisTimeout);
    } on ApiException catch (error) {
      throw _map(error);
    }
  }

  @override
  Future<Map<String, Object?>> latest() async {
    try {
      return await _client.get('/ai/risk-analysis/latest');
    } on ApiException catch (error) {
      throw _map(error);
    }
  }

  static AppException _map(ApiException error) => switch (error.code) {
    'INSUFFICIENT_DATA' => RuleViolationException(
      'Not enough history for a risk analysis.',
      code: AppErrorCode.riskHistoryTooShort,
      args: {'months': ?_int(error.details['months_available'])},
    ),
    _ => ApiErrorMapper.toAppException(error),
  };

  static int? _int(Object? value) => value is int ? value : null;
}
