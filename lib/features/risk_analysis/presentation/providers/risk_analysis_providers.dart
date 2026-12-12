import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/connection_monitor.dart';
import 'package:fundsy/core/providers/api_providers.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/features/risk_analysis/data/datasources/risk_analysis_remote_datasource.dart';
import 'package:fundsy/features/risk_analysis/data/repositories/risk_analysis_repository_impl.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_analysis.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_assumptions.dart';
import 'package:fundsy/features/risk_analysis/domain/repositories/risk_analysis_repository.dart';
import 'package:fundsy/features/risk_analysis/domain/usecases/get_latest_risk_analysis.dart';
import 'package:fundsy/features/risk_analysis/domain/usecases/run_risk_analysis.dart';

final riskAnalysisRepositoryProvider = FutureProvider<RiskAnalysisRepository>((ref) async {
  final currency = await ref.watch(currencyProvider.future);
  return RiskAnalysisRepositoryImpl(
    ApiRiskAnalysisRemoteDatasource(ref.watch(apiClientProvider)),
    ref.read(connectionMonitorProvider.notifier).isOnline,
    currency,
  );
});

final runRiskAnalysisProvider = FutureProvider<RunRiskAnalysis>(
  (ref) async => RunRiskAnalysis(await ref.watch(riskAnalysisRepositoryProvider.future)),
);

final getLatestRiskAnalysisProvider = FutureProvider<GetLatestRiskAnalysis>(
  (ref) async => GetLatestRiskAnalysis(await ref.watch(riskAnalysisRepositoryProvider.future)),
);

/// The analysis runs on the server, so it is only offered while online.
final riskAnalysisAvailableProvider = Provider<bool>(
  (ref) => ref.watch(connectionMonitorProvider) != ConnectionStatus.offline,
);

/// What the Risk Analysis screen shows.
class RiskAnalysisState {
  const RiskAnalysisState({
    this.analysis,
    this.assumptions = const RiskAssumptions(),
    this.estimates,
    this.loadingLatest = false,
    this.running = false,
    this.error,
  });

  /// The latest result (from this session's run or the server's last one).
  final RiskAnalysis? analysis;
  final RiskAssumptions assumptions;

  /// Given by the user when their history is too short; reused for re-runs.
  final RiskEstimates? estimates;

  /// True while the server's last analysis is being fetched on open.
  final bool loadingLatest;
  final bool running;

  /// Why the last run failed, or null.
  final Object? error;

  /// The last run needs the user's estimates (fewer than three complete
  /// months of history).
  bool get needsEstimates => switch (error) {
    AppException(code: AppErrorCode.riskHistoryTooShort) => true,
    _ => false,
  };

  RiskAnalysisState copyWith({
    RiskAnalysis? analysis,
    RiskAssumptions? assumptions,
    RiskEstimates? estimates,
    bool? loadingLatest,
    bool? running,
    Object? Function()? error,
  }) => RiskAnalysisState(
    analysis: analysis ?? this.analysis,
    assumptions: assumptions ?? this.assumptions,
    estimates: estimates ?? this.estimates,
    loadingLatest: loadingLatest ?? this.loadingLatest,
    running: running ?? this.running,
    error: error != null ? error() : this.error,
  );
}

/// Keeps the analysis and the assumptions while the app runs (nothing is
/// stored on the device; the server keeps recent results). Starts over when
/// the user signs out.
class RiskAnalysisController extends Notifier<RiskAnalysisState> {
  /// Each request gets a number, so an answer that arrives after a newer
  /// request (or a sign-out) is dropped.
  int _turn = 0;

  @override
  RiskAnalysisState build() {
    ref.watch(authControllerProvider);
    _turn++;
    Future.microtask(_loadLatest);
    return const RiskAnalysisState(loadingLatest: true);
  }

  /// Shows the server's last analysis on open. Failing here (offline, no
  /// result yet) is not an error: the user can still run one.
  Future<void> _loadLatest() async {
    final turn = _turn;
    RiskAnalysis? latest;
    try {
      latest = await (await ref.read(getLatestRiskAnalysisProvider.future))();
    } catch (_) {
      latest = null;
    }
    if (turn != _turn || !ref.mounted) return;
    state = state.copyWith(analysis: latest, loadingLatest: false);
  }

  void setAssumptions(RiskAssumptions assumptions) => state = state.copyWith(assumptions: assumptions);

  /// Runs a new analysis with the current assumptions ([estimates] replace
  /// the remembered ones). Ignored while one is running.
  Future<void> run({required String languageCode, RiskEstimates? estimates}) async {
    if (state.running) return;
    final turn = ++_turn;
    final useEstimates = estimates ?? state.estimates;
    state = state.copyWith(running: true, loadingLatest: false, estimates: estimates, error: () => null);
    try {
      final runAnalysis = await ref.read(runRiskAnalysisProvider.future);
      final analysis = await runAnalysis(
        state.assumptions,
        estimates: useEstimates,
        now: DateTime.now(),
        languageCode: languageCode,
      );
      if (turn != _turn || !ref.mounted) return;
      state = state.copyWith(analysis: analysis, running: false);
    } catch (error) {
      if (turn != _turn || !ref.mounted) return;
      state = state.copyWith(running: false, error: () => error);
    }
  }
}

final riskAnalysisControllerProvider = NotifierProvider<RiskAnalysisController, RiskAnalysisState>(
  RiskAnalysisController.new,
);
