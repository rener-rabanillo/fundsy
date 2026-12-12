import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/month_stepper.dart';
import 'package:fundsy/features/budgets/domain/entities/budget.dart';
import 'package:fundsy/features/budgets/presentation/providers/budget_providers.dart';
import 'package:fundsy/features/reports/domain/entities/category_spending.dart';
import 'package:fundsy/features/reports/domain/entities/income_expense_report.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';
import 'package:fundsy/features/reports/presentation/providers/report_providers.dart';
import 'package:fundsy/features/reports/presentation/widgets/grouped_bar_chart.dart';
import 'package:fundsy/features/reports/presentation/widgets/report_widgets.dart';
import 'package:fundsy/features/reports/presentation/widgets/spending_donut.dart';
import 'package:fundsy/l10n/l10n.dart';

/// The legend line plus its gap under a chart.
const double _legendHeight = 16.0 + 16.0;

/// Incomes vs Expenses: received (green) and spent (red) per day of this
/// week, per calendar week of this month, or per month of this year.
class IncomeExpenseCard extends ConsumerStatefulWidget {
  const IncomeExpenseCard({super.key});

  @override
  ConsumerState<IncomeExpenseCard> createState() => _IncomeExpenseCardState();
}

class _IncomeExpenseCardState extends ConsumerState<IncomeExpenseCard> {
  ReportPeriod _period = ReportPeriod.month;

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(incomeExpenseReportProvider(_period));
    final currency = ref.watch(currencyProvider).value;
    final series = <LegendEntry>[
      (color: context.creditColor, label: context.l10n.income),
      (color: context.debitColor, label: context.l10n.expense),
    ];

    final Widget body = switch ((report, currency)) {
      (AsyncData(value: final data), final currency?) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GroupedBarChart(
            key: ValueKey(_period),
            series: series,
            currency: currency,
            focusIndex: _todayIndex(data),
            emptyMessage: context.l10n.noIncomeOrExpenses,
            groups: [
              for (final bucket in data.buckets)
                BarGroupSpec(
                  label: _bucketLabel(_period, bucket.bucket),
                  tooltipTitle: _bucketTitle(_period, bucket.bucket),
                  values: [bucket.received, bucket.spent],
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.card),
          ChartLegend(entries: series, trailing: reportRangeLabel(data.range)),
        ],
      ),
      (AsyncError(), _) => RetryMessage(
        message: context.l10n.incomeExpenseLoadFailed,
        onRetry: () => ref.invalidate(incomeExpenseReportProvider(_period)),
      ),
      _ => const ChartLoading(height: GroupedBarChart.height + _legendHeight),
    };

    return ReportCard(
      title: context.l10n.incomesVsExpenses,
      trailing: PeriodSelector(selected: _period, onChanged: (period) => setState(() => _period = period)),
      child: body,
    );
  }

  static int? _todayIndex(IncomeExpenseReport report) {
    final index = report.buckets.indexWhere((bucket) => bucket.bucket.contains(DateTime.now()));
    return index < 0 ? null : index;
  }
}

/// `Sun`, `6–12` or `Jan`: a column label.
String _bucketLabel(ReportPeriod period, ReportBucket bucket) => switch (period) {
  ReportPeriod.week => DateFormat.E().format(bucket.start),
  ReportPeriod.month when bucket.start.day == bucket.lastDay.day => '${bucket.start.day}',
  ReportPeriod.month => '${bucket.start.day}–${bucket.lastDay.day}',
  ReportPeriod.year => DateFormat.MMM().format(bucket.start),
};

/// `Sun, Dec 6`, `Dec 6 – 12` or `December 2026`: a column's tooltip title.
String _bucketTitle(ReportPeriod period, ReportBucket bucket) => switch (period) {
  ReportPeriod.week => DateFormat.MMMEd().format(bucket.start),
  ReportPeriod.month when bucket.start.day == bucket.lastDay.day => DateFormat.MMMd().format(bucket.start),
  ReportPeriod.month => '${DateFormat.MMMd().format(bucket.start)} – ${bucket.lastDay.day}',
  ReportPeriod.year => DateFormat.yMMMM().format(bucket.start),
};

/// Most Spent Categories: a donut of this week's, month's or year's
/// spending with the top five categories beside it, and "See more" for the
/// full ranking (`/home/most-spent-categories`).
class MostSpentCategoriesCard extends ConsumerStatefulWidget {
  const MostSpentCategoriesCard({super.key});

  /// Categories listed beside the donut.
  static const int legendCount = 5;

  @override
  ConsumerState<MostSpentCategoriesCard> createState() => _MostSpentCategoriesCardState();
}

class _MostSpentCategoriesCardState extends ConsumerState<MostSpentCategoriesCard> {
  static const double _donutSize = 150.0;

  ReportPeriod _period = ReportPeriod.month;
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final ranking = ref.watch(mostSpentCategoriesProvider(_period));

    final Widget body = switch (ranking) {
      AsyncData(value: final data) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SpendingDonut(
                ranking: data,
                size: _donutSize,
                selected: _selected,
                onSelected: (index) => setState(() => _selected = index),
              ),
              const SizedBox(width: AppSpacing.card),
              Expanded(
                child: data.isEmpty
                    ? CardLabel(context.l10n.noSpendingPeriod(_periodPhrase(context, _period)), maxLines: 3)
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final (index, category)
                              in data.categories.take(MostSpentCategoriesCard.legendCount).indexed)
                            _LegendRow(
                              category: category,
                              selected: index == _selected,
                              onTap: () => setState(() => _selected = index == _selected ? null : index),
                            ),
                        ],
                      ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.listItem),
          Row(
            children: [
              Expanded(child: CardLabel(reportRangeLabel(data.range))),
              _SeeMoreButton(
                onPressed: () => context.pushNamed('most-spent-categories', queryParameters: {'period': _period.name}),
              ),
            ],
          ),
        ],
      ),
      AsyncError() => RetryMessage(
        message: context.l10n.spendingLoadFailed,
        onRetry: () => ref.invalidate(mostSpentCategoriesProvider(_period)),
      ),
      _ => const ChartLoading(height: _donutSize + 40.0),
    };

    return ReportCard(
      title: context.l10n.mostSpentCategories,
      trailing: PeriodSelector(
        selected: _period,
        onChanged: (period) => setState(() {
          _period = period;
          _selected = null;
        }),
      ),
      child: body,
    );
  }
}

/// `this week`, `this month` or `this year`.
String _periodPhrase(BuildContext context, ReportPeriod period) => switch (period) {
  ReportPeriod.week => context.l10n.periodThisWeek,
  ReportPeriod.month => context.l10n.periodThisMonth,
  ReportPeriod.year => context.l10n.periodThisYear,
};

/// One legend line: dot, category name, share.
class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.category, required this.selected, required this.onTap});

  final CategorySpending category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = selected ? context.cardTitleStyle : context.bodyText.copyWith(color: context.muted);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.cardIconRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            children: [
              LegendDot(color: category.color),
              const SizedBox(width: AppSpacing.listItem),
              Expanded(
                child: Text(category.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
              ),
              const SizedBox(width: AppSpacing.listItem),
              Text(percentLabel(category.share), style: style),
            ],
          ),
        ),
      ),
    );
  }
}

/// The underlined "See more" link at the card's bottom end.
class _SeeMoreButton extends StatelessWidget {
  const _SeeMoreButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = context.accentForeground;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        minimumSize: const Size(48.0, 40.0),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        context.l10n.commonSeeMore,
        style: context.textStyles.bodySmall!.copyWith(
          fontWeight: FontWeight.w300,
          color: color,
          decoration: TextDecoration.underline,
          decorationColor: color,
        ),
      ),
    );
  }
}

/// Budgets vs Actuals: for each visible expense category of the chosen
/// month, what was funded (budget, blue) and what was spent (actual, red).
/// Carry-over isn't part of the budget here: only that month's funding.
class BudgetsVsActualsCard extends ConsumerStatefulWidget {
  const BudgetsVsActualsCard({super.key});

  @override
  ConsumerState<BudgetsVsActualsCard> createState() => _BudgetsVsActualsCardState();
}

class _BudgetsVsActualsCardState extends ConsumerState<BudgetsVsActualsCard> {
  YearMonth _month = YearMonth.fromDateTime(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final budgets = ref.watch(budgetsProvider(_month));
    final currency = ref.watch(currencyProvider).value;
    final series = <LegendEntry>[
      (color: ReportColors.budget, label: context.l10n.budgetSeries),
      (color: context.debitColor, label: context.l10n.actual),
    ];

    final Widget body = switch ((budgets, currency)) {
      (AsyncData(value: final items), _) when items.isEmpty => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.section),
        child: CardLabel(context.l10n.addExpenseCategoryToCompare, maxLines: 3),
      ),
      (AsyncData(value: final List<Budget> items), final currency?) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GroupedBarChart(
            key: ValueKey(_month),
            series: series,
            currency: currency,
            emptyMessage: context.l10n.nothingFundedOrSpent,
            groups: [
              for (final budget in items)
                BarGroupSpec(
                  label: budget.categoryName,
                  tooltipTitle: budget.categoryName,
                  values: [budget.amountFunded, budget.amountSpent],
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.card),
          ChartLegend(entries: series),
        ],
      ),
      (AsyncError(), _) => RetryMessage(
        message: context.l10n.budgetsLoadFailed,
        onRetry: () => ref.invalidate(budgetsProvider(_month)),
      ),
      _ => const ChartLoading(height: GroupedBarChart.height + _legendHeight),
    };

    return ReportCard(
      title: context.l10n.budgetsVsActuals,
      trailing: MonthStepper(
        month: _month,
        onPrevious: () => setState(() => _month = _month.previous),
        onNext: () => setState(() => _month = _month.next),
      ),
      child: body,
    );
  }
}
