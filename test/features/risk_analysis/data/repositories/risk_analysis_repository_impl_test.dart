import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/risk_analysis/data/datasources/risk_analysis_remote_datasource.dart';
import 'package:fundsy/features/risk_analysis/data/repositories/risk_analysis_repository_impl.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_assumptions.dart';

import '../../../../helpers/fixtures.dart';
import '../models/risk_analysis_model_test.dart' show analysisData;

class _FakeRemote implements RiskAnalysisRemoteDatasource {
  _FakeRemote(this.answer);

  final Map<String, Object?> answer;
  Map<String, Object?>? request;
  int calls = 0;

  @override
  Future<Map<String, Object?>> analyze(Map<String, Object?> request) async {
    calls++;
    this.request = request;
    return answer;
  }

  @override
  Future<Map<String, Object?>> latest() async {
    calls++;
    return answer;
  }
}

void main() {
  final now = DateTime(2026, 12, 12, 8);

  test('sends the request and returns the analysis', () async {
    final remote = _FakeRemote(analysisData());
    final repository = RiskAnalysisRepositoryImpl(remote, () async => true, currency);
    final analysis = await repository.analyze(const RiskAssumptions(), now: now, languageCode: 'fil');
    expect(analysis.currentNetWorth, php(19000000));
    expect(remote.request!['language'], 'fil');
    expect(remote.request!['horizon_months'], 12);
  });

  test('latest returns null when the server kept none', () async {
    final repository = RiskAnalysisRepositoryImpl(_FakeRemote({'analysis': null}), () async => true, currency);
    expect(await repository.latest(), isNull);
  });

  test('fails at once when offline, without calling the server', () async {
    final remote = _FakeRemote(analysisData());
    final repository = RiskAnalysisRepositoryImpl(remote, () async => false, currency);
    await expectLater(
      repository.analyze(const RiskAssumptions(), now: now, languageCode: 'en'),
      throwsA(isA<ServiceUnavailableException>().having((e) => e.offline, 'offline', isTrue)),
    );
    expect(remote.calls, 0);
  });

  test('a malformed or missing analysis is a service failure', () async {
    final malformed = RiskAnalysisRepositoryImpl(
      _FakeRemote(analysisData(overrides: {'risks': 'none'})),
      () async => true,
      currency,
    );
    await expectLater(
      malformed.analyze(const RiskAssumptions(), now: now, languageCode: 'en'),
      throwsA(isA<ServiceUnavailableException>()),
    );
    final missing = RiskAnalysisRepositoryImpl(_FakeRemote({'analysis': null}), () async => true, currency);
    await expectLater(
      missing.analyze(const RiskAssumptions(), now: now, languageCode: 'en'),
      throwsA(isA<ServiceUnavailableException>()),
    );
  });
}
