import 'package:money2/money2.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/risk_analysis/data/datasources/risk_analysis_remote_datasource.dart';
import 'package:fundsy/features/risk_analysis/data/models/risk_analysis_model.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_analysis.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_assumptions.dart';
import 'package:fundsy/features/risk_analysis/domain/repositories/risk_analysis_repository.dart';

/// The analysis runs on the server from the user's synced data: it checks the
/// connection first, so offline fails at once instead of waiting on a request.
class RiskAnalysisRepositoryImpl implements RiskAnalysisRepository {
  const RiskAnalysisRepositoryImpl(this._remote, this._isOnline, this._currency);

  final RiskAnalysisRemoteDatasource _remote;
  final Future<bool> Function() _isOnline;
  final Currency _currency;

  @override
  Future<RiskAnalysis> analyze(
    RiskAssumptions assumptions, {
    RiskEstimates? estimates,
    required DateTime now,
    required String languageCode,
  }) async {
    await _requireOnline();
    final data = await _remote.analyze(
      RiskAnalysisModel.request(assumptions, estimates: estimates, now: now, languageCode: languageCode),
    );
    final analysis = _read(data);
    if (analysis == null) throw const ServiceUnavailableException('The risk analysis is missing.');
    return analysis;
  }

  @override
  Future<RiskAnalysis?> latest() async {
    await _requireOnline();
    return _read(await _remote.latest());
  }

  Future<void> _requireOnline() async {
    if (!await _isOnline()) throw const ServiceUnavailableException('You’re offline.', offline: true);
  }

  /// A malformed answer is the server's fault, worded like an outage.
  RiskAnalysis? _read(Map<String, Object?> data) {
    try {
      return RiskAnalysisModel.fromData(data, _currency);
    } on FormatException {
      throw const ServiceUnavailableException('The risk analysis answer is unreadable.');
    }
  }
}
