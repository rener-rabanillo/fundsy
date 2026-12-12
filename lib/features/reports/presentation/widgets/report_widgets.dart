import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/widgets/app_card.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';
import 'package:fundsy/l10n/enum_labels.dart';

/// Colors the report specs give that the theme doesn't have.
abstract final class ReportColors {
  /// Budgets in Budgets vs Actuals (given by the user, 2026-12-11).
  static const budget = Color(0xFF7567EB);
}

/// A money amount as a chart coordinate, in major units. Charts need
/// doubles; keep the `Money` for anything shown as text.
double chartValue(Money money) => money.minorUnits.toDouble() / math.pow(10, money.decimalDigits);

/// A 0–1 fraction (e.g. a category's share) as a chart or track value.
double fractionValue(Fixed fraction) => fraction.toDecimal().toDouble();

/// `46%`.
String percentLabel(Fixed fraction) => NumberFormat.percentPattern().format(fractionValue(fraction));

/// `₱10K`: a short axis label in the app currency.
String compactAmountLabel(double value, Currency currency) =>
    '${currency.symbol}${NumberFormat.compact().format(value)}';

/// What a report range is called under its chart: `Dec 6 – 12, 2026`,
/// `Dec 2026` or `2026`.
String reportRangeLabel(ReportRange range) {
  final last = DateTime(range.end.year, range.end.month, range.end.day - 1);
  return switch (range.period) {
    ReportPeriod.week when range.start.year != last.year =>
      '${DateFormat.yMMMd().format(range.start)} – ${DateFormat.yMMMd().format(last)}',
    ReportPeriod.week when range.start.month != last.month =>
      '${DateFormat.MMMd().format(range.start)} – ${DateFormat.MMMd().format(last)}, ${last.year}',
    ReportPeriod.week => '${DateFormat.MMMd().format(range.start)} – ${last.day}, ${last.year}',
    ReportPeriod.month => DateFormat.yMMM().format(range.start),
    ReportPeriod.year => DateFormat.y().format(range.start),
  };
}

/// The W / M / Y buttons: 32px circles, the selected one filled with the
/// accent color.
class PeriodSelector extends StatelessWidget {
  const PeriodSelector({super.key, required this.selected, required this.onChanged});

  static const double _size = 32.0;

  final ReportPeriod selected;
  final ValueChanged<ReportPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, period) in ReportPeriod.values.indexed) ...[
          if (index > 0) const SizedBox(width: AppSpacing.listItem),
          _PeriodButton(period: period, selected: period == selected, onTap: () => onChanged(period)),
        ],
      ],
    );
  }
}

class _PeriodButton extends StatelessWidget {
  const _PeriodButton({required this.period, required this.selected, required this.onTap});

  final ReportPeriod period;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = selected ? context.primaryButton : context.theme.scaffoldBackgroundColor;
    final foreground = selected ? context.onPrimaryButton : context.muted;
    return Semantics(
      button: true,
      selected: selected,
      label: period.l10nLabel(context),
      excludeSemantics: true,
      child: Tooltip(
        message: period.l10nLabel(context),
        child: Material(
          color: background,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox.square(
              dimension: PeriodSelector._size,
              child: Center(
                child: Text(period.l10nShortLabel(context), style: context.cardTitleStyle.copyWith(color: foreground)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A report on the Home tab: a card with a 16px bold [title] (ellipsized)
/// and a [trailing] control on the same row, then the [child].
class ReportCard extends StatelessWidget {
  const ReportCard({super.key, required this.title, required this.child, this.trailing});

  final String title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: ReportTitle(title)),
              if (trailing != null) ...[const SizedBox(width: AppSpacing.listItem), trailing!],
            ],
          ),
          const SizedBox(height: AppSpacing.sectionTitleGap),
          child,
        ],
      ),
    );
  }
}

/// A report's 16px bold title, one line with an ellipsis.
class ReportTitle extends StatelessWidget {
  const ReportTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.textStyles.bodyLarge!.copyWith(fontWeight: FontWeight.w700, color: context.colors.onSurface),
    );
  }
}

/// A chart series in a legend: a 10px dot and its name.
typedef LegendEntry = ({Color color, String label});

/// The legend under a chart: the series on the start side and an optional
/// [trailing] caption (e.g. `Dec 2026`) on the end side.
class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key, required this.entries, this.trailing});

  final List<LegendEntry> entries;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    // Space-between: the series on the left, the period flush right.
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              for (final (index, entry) in entries.indexed) ...[
                if (index > 0) const SizedBox(width: AppSpacing.card),
                LegendDot(color: entry.color),
                const SizedBox(width: AppSpacing.listItem),
                Flexible(child: CardLabel(entry.label)),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.card),
          CardLabel(trailing!, textAlign: TextAlign.end),
        ],
      ],
    );
  }
}

class LegendDot extends StatelessWidget {
  const LegendDot({super.key, required this.color, this.size = 10.0});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/// A chart-sized spinner, so the card keeps its height while loading.
class ChartLoading extends StatelessWidget {
  const ChartLoading({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Center(child: CircularProgressIndicator(color: context.accent)),
    );
  }
}
