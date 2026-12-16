import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/widgets/amount_text.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/track_bar.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/features/reports/domain/entities/category_spending.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';
import 'package:fundsy/features/reports/presentation/providers/report_providers.dart';
import 'package:fundsy/features/reports/presentation/widgets/report_widgets.dart';
import 'package:fundsy/features/reports/presentation/widgets/spending_donut.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/enum_labels.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';
import 'package:fundsy/core/widgets/two_pane_layout.dart';

/// `/home/most-spent-categories?period=`: the period selector, a large
/// donut, then every expense category with spending, from most to least,
/// each with a track bar of its share of the period's total.
///
/// Tapping a donut section selects it; tapping a category opens its budget
/// for the current month.
class MostSpentCategoriesScreen extends ConsumerStatefulWidget {
  const MostSpentCategoriesScreen({super.key, this.initialPeriod = ReportPeriod.month});

  final ReportPeriod initialPeriod;

  @override
  ConsumerState<MostSpentCategoriesScreen> createState() => _MostSpentCategoriesScreenState();
}

class _MostSpentCategoriesScreenState extends ConsumerState<MostSpentCategoriesScreen> {
  static const double _donutSize = 240.0;

  late ReportPeriod _period = widget.initialPeriod;
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final ranking = ref.watch(mostSpentCategoriesProvider(_period));

    final List<Widget> content = switch (ranking) {
      AsyncData(value: final data) => [
        Center(
          child: SpendingDonut(
            ranking: data,
            size: _donutSize,
            selected: _selected,
            onSelected: (index) => setState(() => _selected = index),
          ),
        ),
        if (data.isEmpty)
          Center(child: CardLabel(context.l10n.noSpendingPeriodYet(_periodPhrase(context, _period))))
        else
          AppSection(
            title: context.l10n.categories,
            children: [
              for (final (index, category) in data.categories.indexed)
                _CategoryRow(
                  category: category,
                  dimmed: _selected != null && index != _selected,
                  onTap: () => context.pushNamed(
                    'budget-details',
                    pathParameters: {'id': category.categoryId},
                    queryParameters: {'month': YearMonth.fromDateTime(DateTime.now()).toString()},
                  ),
                ),
            ],
          ),
      ],
      AsyncError() => [
        RetryMessage(
          message: context.l10n.spendingLoadFailed,
          onRetry: () => ref.invalidate(mostSpentCategoriesProvider(_period)),
        ),
      ],
      _ => [const ChartLoading(height: _donutSize)],
    };

    final period = Row(
      children: [
        Expanded(
          child: Text(
            ranking.value == null ? _period.l10nLabel(context) : reportRangeLabel(ranking.value!.range),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textButtonStyle,
          ),
        ),
        const SizedBox(width: AppSpacing.listItem),
        PeriodSelector(
          selected: _period,
          onChanged: (period) => setState(() {
            _period = period;
            _selected = null;
          }),
        ),
      ],
    );
    // The period and the donut (or the loading/error state), then the ranking.
    final summary = [period, ...content.take(1)];
    final ranked = content.skip(1).toList();

    Widget scroll(List<Widget> children) => RefreshIndicator(
      color: context.accent,
      onRefresh: () => ref.refresh(mostSpentCategoriesProvider(_period).future),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.pagePadding,
        children: spaced(children, AppSpacing.section),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.mostSpentCategories)),
      // Wide: the period and donut on the left, the categories on the right.
      body: ranked.isEmpty
          ? ResponsiveCenter(child: scroll(summary))
          : TwoPaneLayout(
              startFlex: 1,
              endFlex: 1,
              single: (context) => scroll([...summary, ...ranked]),
              start: (context) => scroll(summary),
              end: (context) => scroll(ranked),
            ),
    );
  }
}

String _periodPhrase(BuildContext context, ReportPeriod period) => switch (period) {
  ReportPeriod.week => context.l10n.periodThisWeek,
  ReportPeriod.month => context.l10n.periodThisMonth,
  ReportPeriod.year => context.l10n.periodThisYear,
};

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category, required this.dimmed, required this.onTap});

  final CategorySpending category;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListItemCard(
      leading: CategoryIcon(icon: category.icon, color: category.color),
      title: category.name,
      label: context.l10n.shareOfSpending(percentLabel(category.share)),
      dimmed: dimmed,
      onTap: onTap,
      trailing: ListItemTrailing(
        top: AmountText(
          amount: category.spent,
          prefix: '-',
          alignment: AlignmentDirectional.centerEnd,
          style: context.cardTitleStyle.copyWith(color: context.debitColor),
        ),
      ),
      footer: TrackBar(fraction: fractionValue(category.share), color: category.color),
    );
  }
}
