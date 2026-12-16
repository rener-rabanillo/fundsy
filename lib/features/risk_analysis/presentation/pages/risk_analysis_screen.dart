import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/placeholder_view.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/features/auth/presentation/widgets/session_expired.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_analysis.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_assumptions.dart';
import 'package:fundsy/features/risk_analysis/presentation/providers/risk_analysis_providers.dart';
import 'package:fundsy/features/risk_analysis/presentation/widgets/risk_sheets.dart';
import 'package:fundsy/features/risk_analysis/presentation/widgets/risk_widgets.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';
import 'package:fundsy/core/widgets/two_pane_layout.dart';

/// Risk Analysis: the server's Monte Carlo simulation of the user's synced
/// data, explained by Fundsy. Evaluation gauge, net worth outlook (most
/// probable outcomes first), risks (likelihood × impact) and recommendations.
class RiskAnalysisScreen extends ConsumerWidget {
  const RiskAnalysisScreen({super.key});

  static Future<void> _run(BuildContext context, WidgetRef ref, {RiskEstimates? estimates}) async {
    final controller = ref.read(riskAnalysisControllerProvider.notifier);
    await controller.run(languageCode: Localizations.localeOf(context).languageCode, estimates: estimates);
    if (!context.mounted) return;
    final state = ref.read(riskAnalysisControllerProvider);
    if (state.needsEstimates) await _askEstimates(context, ref);
  }

  static Future<void> _askEstimates(BuildContext context, WidgetRef ref) async {
    final estimates = await showRiskEstimatesSheet(context, ref.read(riskAnalysisControllerProvider).estimates);
    if (estimates == null || !context.mounted) return;
    await _run(context, ref, estimates: estimates);
  }

  static Future<void> _openSettings(BuildContext context, WidgetRef ref) async {
    final assumptions = await showRiskSettingsSheet(context, ref.read(riskAnalysisControllerProvider).assumptions);
    if (assumptions == null || !context.mounted) return;
    ref.read(riskAnalysisControllerProvider.notifier).setAssumptions(assumptions);
    await _run(context, ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(riskAnalysisControllerProvider);
    final online = ref.watch(riskAnalysisAvailableProvider);
    final busy = state.running || state.loadingLatest;
    // The server refused the session: running needs the user to log in again.
    final sessionExpired = ref.watch(sessionExpiredProvider);
    final canRun = online && !sessionExpired && !busy;
    final analysis = state.analysis;

    final Widget body;
    if (state.loadingLatest && analysis == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (state.running && analysis == null) {
      body = _Running(message: l10n.riskAnalysisRunning);
    } else if (analysis == null) {
      body = ResponsiveCenter(
        child: ListView(
          padding: AppSpacing.pagePadding,
          children: [
            PlaceholderView(
              icon: Symbols.monitor_heart_rounded,
              title: l10n.riskAnalysisIntroTitle,
              message: l10n.riskAnalysisIntroBody,
            ),
            if (state.error != null && !state.needsEstimates) ...[
              const SizedBox(height: AppSpacing.card),
              Text(
                appErrorMessage(context, state.error!),
                textAlign: TextAlign.center,
                style: context.bodyText.copyWith(color: context.colors.error),
              ),
            ],
            const SizedBox(height: AppSpacing.section),
            AppButton(
              label: state.needsEstimates ? l10n.riskEstimatesTitle : l10n.riskAnalysisRun,
              onPressed: !canRun
                  ? null
                  : state.needsEstimates
                  ? () => _askEstimates(context, ref)
                  : () => _run(context, ref),
            ),
          ],
        ),
      );
    } else {
      body = _Results(
        analysis: analysis,
        running: state.running,
        error: state.error,
        onRun: canRun ? () => _run(context, ref) : null,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.riskAnalysis),
        actions: [
          IconButton(
            tooltip: l10n.riskAnalysisSettings,
            onPressed: canRun ? () => _openSettings(context, ref) : null,
            icon: const Icon(Symbols.tune_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!online) const _OfflineBanner(),
          if (sessionExpired) SessionExpiredBanner(message: l10n.riskSessionExpired),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _Running extends StatelessWidget {
  const _Running({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.pagePadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.card),
            Text(message, textAlign: TextAlign.center, style: context.bodyText),
          ],
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.analysis, required this.running, required this.error, required this.onRun});

  final RiskAnalysis analysis;
  final bool running;
  final Object? error;
  final VoidCallback? onRun;

  (String, VoidCallback)? _action(BuildContext context, RiskRecommendation recommendation) {
    final l10n = context.l10n;
    final target = recommendation.target;
    String? idFor(RiskSubjectKind kind) => target != null && target.kind == kind ? target.id : null;
    switch (recommendation.action) {
      case RecommendationAction.adjustBudget || RecommendationAction.reduceSpending:
        final id = idFor(RiskSubjectKind.category);
        if (id == null) return null;
        return (l10n.riskActionOpenBudget, () => context.pushNamed('budget-details', pathParameters: {'id': id}));
      case RecommendationAction.fundGoal:
        final id = idFor(RiskSubjectKind.goal);
        if (id == null) return null;
        return (l10n.riskActionOpenGoal, () => context.pushNamed('goal-details', pathParameters: {'id': id}));
      case RecommendationAction.payDebt:
        final id = idFor(RiskSubjectKind.account);
        if (id == null) return null;
        return (l10n.riskActionOpenAccount, () => context.pushNamed('account-details', pathParameters: {'id': id}));
      case RecommendationAction.buildEmergencyFund:
        return (l10n.riskActionOpenPlan, () => context.goNamed('plan'));
      case RecommendationAction.reviewSchedules:
        return (l10n.riskActionOpenSchedules, () => context.pushNamed('scheduled-transactions'));
      case RecommendationAction.none:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final generated = DateFormat.yMMMd().add_jm().format(analysis.generatedAt.toLocal());
    final details = <Widget>[
      AppSection(
        title: l10n.riskRisksTitle,
        children: analysis.risks.isEmpty
            ? [
                PlaceholderView(
                  icon: Symbols.verified_user_rounded,
                  title: l10n.riskRisksEmpty,
                  message: l10n.riskRisksEmptyBody,
                ),
              ]
            : [for (final risk in analysis.risks) RiskEventCard(risk: risk)],
      ),
      if (analysis.recommendations.isNotEmpty)
        AppSection(
          title: l10n.riskRecommendationsTitle,
          children: [
            for (final recommendation in analysis.recommendations)
              Builder(
                builder: (context) {
                  final action = _action(context, recommendation);
                  return RecommendationCard(
                    recommendation: recommendation,
                    actionLabel: action?.$1,
                    onAction: action?.$2,
                  );
                },
              ),
          ],
        ),
    ];
    final summary = <Widget>[
      if (running) LinearProgressIndicator(color: context.accent),
      if (error != null)
        Text(appErrorMessage(context, error!), style: context.bodyText.copyWith(color: context.colors.error)),
      RiskEvaluationCard(evaluation: analysis.evaluation),
      if (!analysis.narrativeAvailable) Text(l10n.riskNarrativeUnavailable, style: context.cardLabelStyle),
      if (analysis.distribution.isNotEmpty)
        AppSection(
          title: l10n.riskNetWorthTitle,
          children: [NetWorthOutlookCard(analysis: analysis)],
        ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardLabel(
            l10n.riskFooter(
              NumberFormat.decimalPattern().format(analysis.simulations),
              '${analysis.horizonMonths}',
              generated,
            ),
            maxLines: 3,
            textAlign: TextAlign.center,
          ),
          if (analysis.usedEstimates) CardLabel(l10n.riskUsedEstimates, maxLines: 3, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.card),
          AppButton(label: l10n.riskAnalysisRunAgain, onPressed: onRun, isLoading: running),
        ],
      ),
    ];
    Widget scroll(List<Widget> children) =>
        ListView(padding: AppSpacing.pagePadding, children: spaced(children, AppSpacing.section));
    // Wide: the evaluation, outlook and Run again on the left, the risks and
    // recommendations on the right. Narrow: the risks come before the footer.
    return TwoPaneLayout(
      single: (context) => scroll([...summary.take(summary.length - 1), ...details, summary.last]),
      start: (context) => scroll(summary),
      end: (context) => scroll(details),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: context.colors.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Symbols.cloud_off_rounded, size: 20, color: context.colors.onErrorContainer),
          const SizedBox(width: AppSpacing.cardIconGap),
          Expanded(
            child: Text(
              context.l10n.riskAnalysisOffline,
              style: context.bodyText.copyWith(color: context.colors.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}
