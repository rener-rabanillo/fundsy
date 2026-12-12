import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/amount_text.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/reports/domain/entities/category_spending.dart';
import 'package:fundsy/features/reports/presentation/widgets/report_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';

/// A donut of the ranked categories' spending, each in its category color.
///
/// Tapping a section selects it (it grows and the center shows its name,
/// amount and share); tapping it again, or the hole, clears it. The parent
/// owns the selection so a legend or list can drive it too.
class SpendingDonut extends StatelessWidget {
  const SpendingDonut({
    super.key,
    required this.ranking,
    required this.size,
    required this.selected,
    required this.onSelected,
  });

  final MostSpentCategories ranking;
  final double size;

  /// The index of the selected category in [MostSpentCategories.categories].
  final int? selected;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    final thickness = size * 0.13;
    const grow = 6.0;
    final hole = size / 2 - thickness - grow;
    final categories = ranking.categories;
    final current = selected != null && selected! < categories.length ? categories[selected!] : null;

    final sections = categories.isEmpty
        ? [PieChartSectionData(value: 1, color: context.outline, radius: thickness, showTitle: false)]
        : [
            for (final (index, category) in categories.indexed)
              PieChartSectionData(
                value: chartValue(category.spent),
                color: current == null || index == selected ? category.color : category.color.withValues(alpha: 0.35),
                radius: index == selected ? thickness + grow : thickness,
                showTitle: false,
              ),
          ];

    return Semantics(
      label: current == null
          ? context.l10n.totalSpentAmount('${ranking.totalSpent}')
          : '${current.name}: ${current.spent}, ${percentLabel(current.share)}',
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            PieChart(
              PieChartData(
                startDegreeOffset: -90,
                sectionsSpace: categories.length > 1 ? 2 : 0,
                centerSpaceRadius: hole,
                sections: sections,
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    if (event is! FlTapUpEvent || categories.isEmpty) return;
                    final index = response?.touchedSection?.touchedSectionIndex ?? -1;
                    onSelected(index < 0 || index == selected ? null : index);
                  },
                ),
              ),
              duration: const Duration(milliseconds: 200),
            ),
            SizedBox(
              width: hole * 1.5,
              child: IgnorePointer(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CardLabel(
                      current?.name ?? (categories.isEmpty ? context.l10n.noSpending : context.l10n.totalSpent),
                      textAlign: TextAlign.center,
                    ),
                    AmountText(
                      amount: current?.spent ?? ranking.totalSpent,
                      alignment: Alignment.center,
                      style: context.textStyles.bodyLarge!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: context.colors.onSurface,
                      ),
                    ),
                    if (current != null) CardLabel(percentLabel(current.share), textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
