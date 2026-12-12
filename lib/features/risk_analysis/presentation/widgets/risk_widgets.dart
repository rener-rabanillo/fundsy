import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/widgets/app_card.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/reports/presentation/widgets/report_widgets.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_analysis.dart';
import 'package:fundsy/l10n/enum_labels.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Green for low risk through red for critical, blended from the app's
/// credit and debit colors (the theme has no amber).
Color riskLevelColor(BuildContext context, RiskLevel level) => switch (level) {
  RiskLevel.low => context.creditColor,
  RiskLevel.moderate => Color.lerp(context.creditColor, context.debitColor, 0.45)!,
  RiskLevel.high => Color.lerp(context.creditColor, context.debitColor, 0.75)!,
  RiskLevel.critical => context.debitColor,
};

/// `-₱10K` / `₱1.2M`: a short signed amount for chart labels.
String _compactSigned(Money money) {
  final value = chartValue(money);
  return '${value < 0 ? '-' : ''}${compactAmountLabel(value.abs(), money.currency)}';
}

/// A small colored pill with the level's name.
class RiskLevelChip extends StatelessWidget {
  const RiskLevelChip({super.key, required this.level});

  final RiskLevel level;

  @override
  Widget build(BuildContext context) {
    final color = riskLevelColor(context, level);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(999.0)),
      child: Text(
        level.l10nLabel(context),
        style: context.bodyText.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

// ------------------------------------------------------------------------------------------------- gauge

/// The "Financial Risk Evaluation" card: a half-circle gauge whose needle
/// points at the overall score (low on the left), Fundsy's headline in bold
/// and its explanation underneath.
class RiskEvaluationCard extends StatelessWidget {
  const RiskEvaluationCard({super.key, required this.evaluation});

  final RiskEvaluation evaluation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final headline =
        evaluation.headline ??
        switch (evaluation.level) {
          RiskLevel.low => l10n.riskEvaluationLow,
          RiskLevel.moderate => l10n.riskEvaluationModerate,
          RiskLevel.high => l10n.riskEvaluationHigh,
          RiskLevel.critical => l10n.riskEvaluationCritical,
        };
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.riskEvaluationTitle, style: context.headingStyle),
          const SizedBox(height: 16.0),
          Semantics(
            label: l10n.riskEvaluationScore('${evaluation.score}'),
            child: Center(
              child: SizedBox(
                width: 200.0,
                height: 112.0,
                child: CustomPaint(
                  painter: _GaugePainter(
                    score: evaluation.score,
                    dial: context.colors.onSurface,
                    needle: context.debitColor,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16.0),
          Text(headline, textAlign: TextAlign.center, style: context.cardTitleStyle),
          if (evaluation.body != null) ...[
            const SizedBox(height: 12.0),
            Text(evaluation.body!, style: context.bodyText),
          ],
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({required this.score, required this.dial, required this.needle});

  final int score;
  final Color dial;
  final Color needle;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final radius = math.min(size.width / 2, size.height) - stroke;
    final center = Offset(size.width / 2, size.height - stroke / 2);
    final arc = Paint()
      ..color = dial
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), math.pi, math.pi, false, arc);

    // Ticks at a quarter, half and three quarters of the dial, inside the arc.
    for (final fraction in const [0.25, 0.5, 0.75]) {
      final angle = math.pi + math.pi * fraction;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * (radius - 20.0),
        center + direction * (radius - 6.0),
        arc..strokeWidth = 6.0,
      );
    }

    final angle = math.pi + math.pi * (score.clamp(0, 100) / 100);
    final tip = center + Offset(math.cos(angle), math.sin(angle)) * (radius * 0.62);
    final needlePaint = Paint()
      ..color = needle
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, tip, needlePaint);
    canvas.drawCircle(center, 8.0, Paint()..color = needle);
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      oldDelegate.score != score || oldDelegate.dial != dial || oldDelegate.needle != needle;
}

// ------------------------------------------------------------------------------------------------- chart

/// The net worth outlook: one bar per range of outcomes at the end of the
/// period, **most probable first** (left to right), each labeled with its
/// range. Tapping a bar shows the full range and its chance.
class NetWorthOutlookCard extends StatefulWidget {
  const NetWorthOutlookCard({super.key, required this.analysis});

  final RiskAnalysis analysis;

  @override
  State<NetWorthOutlookCard> createState() => _NetWorthOutlookCardState();
}

class _NetWorthOutlookCardState extends State<NetWorthOutlookCard> {
  static const double _height = 200.0;
  static const double _axisWidth = 36.0;
  static const double _labelHeight = 32.0;
  static const double _columnWidth = 64.0;
  static const double _barWidth = 20.0;

  int? _selected;

  String _rangeLabel(BuildContext context, NetWorthBin bin, {required bool compact}) {
    String amount(Money money) => compact ? _compactSigned(money) : money.toString();
    final l10n = context.l10n;
    return switch ((bin.min, bin.max)) {
      (null, final Money max) => l10n.riskChartBelow(amount(max)),
      (final Money min, null) => l10n.riskChartAbove(amount(min)),
      (final Money min, final Money max) =>
        compact ? '${amount(min)}–${amount(max)}' : l10n.riskChartRange(amount(min), amount(max)),
      (null, null) => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final analysis = widget.analysis;
    final bins = analysis.distribution;
    final l10n = context.l10n;
    final month = DateFormat.yMMMM().format(DateTime(analysis.endMonth.year, analysis.endMonth.month));
    final highest = bins.fold(0.0, (top, bin) => math.max(top, fractionValue(bin.probability)));
    final maxY = highest <= 0 ? 1.0 : math.min(1.0, (highest * 10).ceil() / 10);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(analysis.chartCaption ?? l10n.riskNetWorthCaption(month), style: context.bodyText),
          const SizedBox(height: 16.0),
          Row(
            children: [
              Expanded(
                child: _Figure(label: l10n.riskNetWorthNow, amount: analysis.currentNetWorth),
              ),
              Expanded(
                child: _Figure(label: l10n.riskNetWorthMiddle, amount: analysis.medianNetWorth),
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          SizedBox(
            height: _height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: _axisWidth,
                  child: _PercentAxis(maxY: maxY, bottom: _labelHeight),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = math.max(constraints.maxWidth, _columnWidth * bins.length);
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: width,
                          height: _height,
                          child: BarChart(_data(context, maxY, width / math.max(bins.length, 1))),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BarChartData _data(BuildContext context, double maxY, double columnWidth) {
    final bins = widget.analysis.distribution;
    final bar = context.accent;
    final tooltipText = context.colors.surface;
    return BarChartData(
      minY: 0,
      maxY: maxY,
      alignment: BarChartAlignment.spaceAround,
      borderData: FlBorderData(show: false),
      gridData: FlGridData(
        drawVerticalLine: false,
        horizontalInterval: maxY / 4,
        getDrawingHorizontalLine: (_) => FlLine(color: context.outline, strokeWidth: 1.0),
      ),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        topTitles: const AxisTitles(),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: _labelHeight,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index < 0 || index >= bins.length) return const SizedBox.shrink();
              return SideTitleWidget(
                meta: meta,
                child: SizedBox(
                  width: columnWidth - 4.0,
                  child: Text(
                    _rangeLabel(context, bins[index], compact: true),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: context.cardLabelStyle.copyWith(fontSize: 10.0),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      barTouchData: BarTouchData(
        handleBuiltInTouches: false,
        touchCallback: (event, response) {
          if (event is! FlTapUpEvent) return;
          final index = response?.spot?.touchedBarGroupIndex;
          setState(() => _selected = index == null || index == _selected ? null : index);
        },
        touchTooltipData: BarTouchTooltipData(
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          tooltipBorderRadius: BorderRadius.circular(AppSpacing.cardIconRadius),
          tooltipPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          getTooltipColor: (_) => context.colors.onSurface,
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            final bin = bins[groupIndex];
            return BarTooltipItem(
              _rangeLabel(context, bin, compact: false),
              context.cardTitleStyle.copyWith(color: tooltipText),
              textAlign: TextAlign.start,
              children: [
                TextSpan(
                  text: '\n${context.l10n.riskChartChance(percentLabel(bin.probability))}',
                  style: context.bodyText.copyWith(color: tooltipText),
                ),
              ],
            );
          },
        ),
      ),
      barGroups: [
        for (final (index, bin) in bins.indexed)
          BarChartGroupData(
            x: index,
            showingTooltipIndicators: index == _selected ? const [0] : const [],
            barRods: [
              BarChartRodData(
                toY: fractionValue(bin.probability),
                width: _barWidth,
                color: _selected != null && index != _selected ? bar.withValues(alpha: 0.3) : bar,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(_barWidth / 4)),
              ),
            ],
          ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.amount});

  final String label;
  final Money amount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CardLabel(label),
        Text(
          amount.toString(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.headingStyle.copyWith(color: amount.isNegative ? context.debitColor : null),
        ),
      ],
    );
  }
}

/// Percent labels beside the chart, lined up with its four grid steps.
class _PercentAxis extends StatelessWidget {
  const _PercentAxis({required this.maxY, required this.bottom});

  final double maxY;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    const labelHeight = 14.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final plot = constraints.maxHeight - bottom;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (var step = 0; step <= 4; step++)
              Positioned(
                left: 0,
                right: 4.0,
                top: plot * (1 - step / 4) - labelHeight / 2,
                height: labelHeight,
                child: Text(
                  NumberFormat.percentPattern().format(maxY * step / 4),
                  maxLines: 1,
                  style: context.cardLabelStyle,
                ),
              ),
          ],
        );
      },
    );
  }
}

// ------------------------------------------------------------------------------------------------- cards

/// One risk: its title (Fundsy's, or the kind's name), level, the figures
/// behind the score and Fundsy's explanation.
class RiskEventCard extends StatelessWidget {
  const RiskEventCard({super.key, required this.risk});

  final RiskEvent risk;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subject = risk.subject?.label;
    final title =
        risk.title ?? [risk.kind.l10nLabel(context), if (subject != null && subject.isNotEmpty) subject].join(': ');
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TintedIcon(icon: Symbols.warning_rounded, color: riskLevelColor(context, risk.level)),
              const SizedBox(width: AppSpacing.cardIconGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CardTitle(title),
                    CardLabel(l10n.riskScoreFormula('${risk.likelihood}', '${risk.impact}', '${risk.score}')),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.cardIconGap),
              RiskLevelChip(level: risk.level),
            ],
          ),
          const SizedBox(height: 12.0),
          Text(
            l10n.riskChanceAndImpact(percentLabel(risk.probability), risk.impactAmount.toString()),
            style: context.bodyText.copyWith(fontWeight: FontWeight.w500),
          ),
          if (risk.explanation != null) ...[
            const SizedBox(height: 4.0),
            Text(risk.explanation!, style: context.bodyText),
          ],
        ],
      ),
    );
  }
}

/// One recommendation with a button to the screen where the user can act on
/// it (nothing changes until they do).
class RecommendationCard extends StatelessWidget {
  const RecommendationCard({super.key, required this.recommendation, this.actionLabel, this.onAction});

  final RiskRecommendation recommendation;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final priorityColor = switch (recommendation.priority) {
      RecommendationPriority.high => riskLevelColor(context, RiskLevel.high),
      RecommendationPriority.medium => context.accentForeground,
      RecommendationPriority.low => context.muted,
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TintedIcon(icon: Symbols.lightbulb_rounded, color: priorityColor),
              const SizedBox(width: AppSpacing.cardIconGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CardTitle(recommendation.title),
                    CardLabel(recommendation.priority.l10nLabel(context), color: priorityColor),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          Text(recommendation.body, style: context.bodyText),
          if (actionLabel != null && onAction != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: context.accentForeground,
                  textStyle: context.textButtonStyle,
                ),
                child: Text(actionLabel!),
              ),
            ),
        ],
      ),
    );
  }
}
