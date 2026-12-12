import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/features/risk_analysis/data/models/risk_analysis_model.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_analysis.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_assumptions.dart';
import 'package:fundsy/features/risk_analysis/domain/repositories/risk_analysis_repository.dart';
import 'package:fundsy/features/risk_analysis/domain/usecases/run_risk_analysis.dart';

import '../../../../helpers/fixtures.dart';
import '../../data/models/risk_analysis_model_test.dart' show analysisData;

class _FakeRepository implements RiskAnalysisRepository {
  RiskAssumptions? assumptions;
  RiskEstimates? estimates;
  String? languageCode;

  @override
  Future<RiskAnalysis> analyze(
    RiskAssumptions assumptions, {
    RiskEstimates? estimates,
    required DateTime now,
    required String languageCode,
  }) async {
    this.assumptions = assumptions;
    this.estimates = estimates;
    this.languageCode = languageCode;
    return RiskAnalysisModel.fromData(analysisData(), currency)!;
  }

  @override
  Future<RiskAnalysis?> latest() async => null;
}

void main() {
  final now = DateTime(2026, 12, 12);

  test('passes valid input to the repository', () async {
    final repository = _FakeRepository();
    final estimates = RiskEstimates(monthlyIncome: php(4000000), monthlyExpenses: php(0));
    final assumptions = const RiskAssumptions(horizonMonths: 60).copyWith(extraDebtPayment: () => php(100));
    final analysis = await RunRiskAnalysis(repository)(assumptions, estimates: estimates, now: now, languageCode: 'en');
    expect(analysis.simulations, 10000);
    expect(repository.assumptions, same(assumptions));
    expect(repository.estimates, same(estimates));
    expect(repository.languageCode, 'en');
  });

  test('accepts every horizon the server simulates', () async {
    for (final months in RiskAssumptions.horizons) {
      final repository = _FakeRepository();
      await RunRiskAnalysis(repository)(
        RiskAssumptions(horizonMonths: months),
        now: now,
        languageCode: 'en',
      );
      expect(repository.assumptions!.horizonMonths, months);
    }
  });

  test('rejects an unsupported horizon', () {
    final repository = _FakeRepository();
    expect(
      () => RunRiskAnalysis(repository)(const RiskAssumptions(horizonMonths: 7), now: now, languageCode: 'en'),
      throwsArgumentError,
    );
    expect(repository.assumptions, isNull);
  });

  test('rejects a negative extra debt payment', () {
    expect(
      () => RunRiskAnalysis(_FakeRepository())(
        const RiskAssumptions().copyWith(extraDebtPayment: () => php(-1)),
        now: now,
        languageCode: 'en',
      ),
      throwsArgumentError,
    );
  });

  test('rejects negative estimates', () {
    expect(
      () => RunRiskAnalysis(_FakeRepository())(
        const RiskAssumptions(),
        estimates: RiskEstimates(monthlyIncome: php(100), monthlyExpenses: php(-100)),
        now: now,
        languageCode: 'en',
      ),
      throwsArgumentError,
    );
  });
}
