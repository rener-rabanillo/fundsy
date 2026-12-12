import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/core/network/api_exception.dart';
import 'package:fundsy/features/risk_analysis/data/datasources/risk_analysis_remote_datasource.dart';

class _FakeClient implements ApiClient {
  _FakeClient({this.error});

  final ApiException? error;
  String? path;
  Object? body;
  Duration? receiveTimeout;

  @override
  Future<Map<String, Object?>> post(
    String path, {
    Object? body,
    bool authenticated = true,
    Duration? receiveTimeout,
  }) async {
    this.path = path;
    this.body = body;
    this.receiveTimeout = receiveTimeout;
    if (error != null) throw error!;
    return {'analysis': null};
  }

  @override
  Future<Map<String, Object?>> get(String path, {Map<String, Object?>? query, bool authenticated = true}) async {
    this.path = path;
    if (error != null) throw error!;
    return {'analysis': null};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('posts the request with the long timeout', () async {
    final client = _FakeClient();
    final data = await ApiRiskAnalysisRemoteDatasource(client).analyze({'horizon_months': 12});
    expect(data, {'analysis': null});
    expect(client.path, '/ai/risk-analysis');
    expect(client.body, {'horizon_months': 12});
    expect(client.receiveTimeout, ApiRiskAnalysisRemoteDatasource.analysisTimeout);
  });

  test('reads the latest analysis', () async {
    final client = _FakeClient();
    await ApiRiskAnalysisRemoteDatasource(client).latest();
    expect(client.path, '/ai/risk-analysis/latest');
  });

  test('maps INSUFFICIENT_DATA to riskHistoryTooShort with the months available', () async {
    final client = _FakeClient(
      error: const ApiException(
        code: 'INSUFFICIENT_DATA',
        message: 'Not enough history.',
        statusCode: 422,
        details: {'months_available': 1, 'months_required': 3},
      ),
    );
    await expectLater(
      ApiRiskAnalysisRemoteDatasource(client).analyze({}),
      throwsA(
        isA<RuleViolationException>().having((e) => e.code, 'code', AppErrorCode.riskHistoryTooShort).having(
          (e) => e.args,
          'args',
          {'months': 1},
        ),
      ),
    );
  });

  test('maps other failures through ApiErrorMapper', () async {
    final client = _FakeClient(
      error: const ApiException(code: 'RISK_ENGINE_BUSY', message: 'Busy.', statusCode: 503),
    );
    await expectLater(ApiRiskAnalysisRemoteDatasource(client).analyze({}), throwsA(isA<AppException>()));
  });
}
