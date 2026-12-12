import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/reports/presentation/widgets/report_widgets.dart';

/// One column of a [GroupedBarChart]: a bar per series, side by side.
final class BarGroupSpec {
  const BarGroupSpec({required this.label, required this.tooltipTitle, required this.values});

  /// Under the column, one line with an ellipsis.
  final String label;

  /// The first line of the column's tooltip (the full name or date).
  final String tooltipTitle;

  /// One amount per series, in the order of [GroupedBarChart.series].
  final List<Money> values;
}

/// A bar chart of columns with one rounded bar per series (Incomes vs
/// Expenses, Budgets vs Actuals).
///
/// - The amount axis stays put on the start side; the columns scroll
///   horizontally when they don't fit (each column is at least
///   [minColumnWidth] wide), and labels end with an ellipsis.
/// - Tapping a column (or dragging across them) selects it: the others fade
///   and a tooltip lists every series' amount. Tapping it again clears it.
/// - Negative amounts (more refunds than spending) are drawn as empty bars;
///   the tooltip still shows them.
class GroupedBarChart extends StatefulWidget {
  const GroupedBarChart({
    super.key,
    required this.groups,
    required this.series,
    required this.currency,
    this.focusIndex,
    this.emptyMessage,
  });

  static const double height = 200.0;
  static const double minColumnWidth = 52.0;

  final List<BarGroupSpec> groups;

  /// The series' colors and names, in the order of [BarGroupSpec.values].
  final List<LegendEntry> series;
  final Currency currency;

  /// A column scrolled into view at first (e.g. today's).
  final int? focusIndex;

  /// Shown over the chart when every amount is zero.
  final String? emptyMessage;

  @override
  State<GroupedBarChart> createState() => _GroupedBarChartState();
}

class _GroupedBarChartState extends State<GroupedBarChart> {
  static const double _axisWidth = 44.0;
  static const double _labelHeight = 28.0;
  static const double _barWidth = 10.0;
  static const double _barGap = 4.0;

  final _scroll = ScrollController();
  int? _selected;
  Object? _scrolledFor;

  @override
  void didUpdateWidget(GroupedBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selected != null && _selected! >= widget.groups.length) _selected = null;
    if (oldWidget.groups.length != widget.groups.length) _selected = null;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// A rounded axis top and step: 2–4 steps of 1, 2, 2.5 or 5 × 10ⁿ.
  static ({double max, double interval}) _scale(double highest) {
    if (highest <= 0) return (max: 1000.0, interval: 500.0);
    final raw = highest / 2;
    final magnitude = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final step = [1.0, 2.0, 2.5, 5.0, 10.0].firstWhere((nice) => nice * magnitude >= raw) * magnitude;
    return (max: step * (highest / step).ceil(), interval: step);
  }

  void _scrollToFocus(double columnWidth, double viewport) {
    final focus = widget.focusIndex;
    final key = (focus, widget.groups.length, columnWidth);
    if (focus == null || _scrolledFor == key) return;
    _scrolledFor = key;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final target = (focus + 0.5) * columnWidth - viewport / 2;
      _scroll.jumpTo(target.clamp(0.0, _scroll.position.maxScrollExtent));
    });
  }

  void _onTouch(FlTouchEvent event, BarTouchResponse? response) {
    final index = response?.spot?.touchedBarGroupIndex;
    if (event is FlTapUpEvent) {
      setState(() => _selected = index == null || index == _selected ? null : index);
    } else if ((event is FlPanUpdateEvent || event is FlLongPressMoveUpdate) && index != null && index != _selected) {
      setState(() => _selected = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final values = [
      for (final group in widget.groups)
        for (final value in group.values) chartValue(value),
    ];
    final scale = _scale(values.fold(0.0, math.max));
    final isEmpty = values.every((value) => value == 0);

    return SizedBox(
      height: GroupedBarChart.height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: _axisWidth,
            child: _AmountAxis(scale: scale, currency: widget.currency, bottom: _labelHeight),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final count = math.max(widget.groups.length, 1);
                final columnWidth = math.max(GroupedBarChart.minColumnWidth, constraints.maxWidth / count);
                _scrollToFocus(columnWidth, constraints.maxWidth);
                return Stack(
                  children: [
                    SingleChildScrollView(
                      controller: _scroll,
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: columnWidth * count,
                        height: GroupedBarChart.height,
                        child: BarChart(_data(context, scale, columnWidth)),
                      ),
                    ),
                    if (isEmpty && widget.emptyMessage != null)
                      Positioned.fill(
                        bottom: _labelHeight,
                        child: IgnorePointer(
                          child: Center(child: CardLabel(widget.emptyMessage!, textAlign: TextAlign.center)),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  BarChartData _data(BuildContext context, ({double max, double interval}) scale, double columnWidth) {
    final grid = context.outline;
    final hasSelection = _selected != null;
    final tooltipText = context.colors.surface;

    return BarChartData(
      minY: 0,
      maxY: scale.max,
      alignment: BarChartAlignment.spaceAround,
      borderData: FlBorderData(show: false),
      gridData: FlGridData(
        drawVerticalLine: false,
        horizontalInterval: scale.interval,
        getDrawingHorizontalLine: (_) => FlLine(color: grid, strokeWidth: 1.0),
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
              if (index < 0 || index >= widget.groups.length) return const SizedBox.shrink();
              final selected = index == _selected;
              return SideTitleWidget(
                meta: meta,
                child: SizedBox(
                  width: columnWidth - 4.0,
                  child: Text(
                    widget.groups[index].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: selected
                        ? context.cardLabelStyle.copyWith(fontWeight: FontWeight.w700, color: context.colors.onSurface)
                        : context.cardLabelStyle,
                  ),
                ),
              );
            },
          ),
        ),
      ),
      barTouchData: BarTouchData(
        handleBuiltInTouches: false,
        touchCallback: _onTouch,
        touchTooltipData: BarTouchTooltipData(
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          tooltipBorderRadius: BorderRadius.circular(AppSpacing.cardIconRadius),
          tooltipPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          getTooltipColor: (_) => context.colors.onSurface,
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            if (rodIndex != 0) return null;
            final spec = widget.groups[groupIndex];
            return BarTooltipItem(
              spec.tooltipTitle,
              context.cardTitleStyle.copyWith(color: tooltipText),
              textAlign: TextAlign.start,
              children: [
                for (final (index, entry) in widget.series.indexed) ...[
                  TextSpan(
                    text: '\n● ',
                    style: context.bodyText.copyWith(color: entry.color),
                  ),
                  TextSpan(
                    text: '${entry.label}  ${spec.values[index]}',
                    style: context.bodyText.copyWith(color: tooltipText),
                  ),
                ],
              ],
            );
          },
        ),
      ),
      barGroups: [
        for (final (index, group) in widget.groups.indexed)
          BarChartGroupData(
            x: index,
            barsSpace: _barGap,
            showingTooltipIndicators: index == _selected ? const [0] : const [],
            barRods: [
              for (final (series, value) in group.values.indexed)
                BarChartRodData(
                  toY: math.max(0.0, chartValue(value)),
                  width: _barWidth,
                  color: hasSelection && index != _selected
                      ? widget.series[series].color.withValues(alpha: 0.3)
                      : widget.series[series].color,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(_barWidth / 2)),
                ),
            ],
          ),
      ],
    );
  }
}

/// The fixed amount labels beside the scrolling columns, lined up with the
/// chart's grid lines.
class _AmountAxis extends StatelessWidget {
  const _AmountAxis({required this.scale, required this.currency, required this.bottom});

  final ({double max, double interval}) scale;
  final Currency currency;

  /// The height of the column labels under the plot.
  final double bottom;

  @override
  Widget build(BuildContext context) {
    const labelHeight = 14.0;
    final steps = (scale.max / scale.interval).round();
    return LayoutBuilder(
      builder: (context, constraints) {
        final plot = constraints.maxHeight - bottom;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (var step = 0; step <= steps; step++)
              Positioned(
                left: 0,
                right: 4.0,
                top: plot * (1 - step / steps) - labelHeight / 2,
                height: labelHeight,
                child: Text(
                  compactAmountLabel(step * scale.interval, currency),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.cardLabelStyle,
                ),
              ),
          ],
        );
      },
    );
  }
}
