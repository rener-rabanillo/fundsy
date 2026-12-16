import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/widgets/app_card.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/month_stepper.dart';
import 'package:fundsy/app/themes/app_colors.dart';
import 'package:fundsy/features/calendar/domain/entities/month_activity.dart';
import 'package:fundsy/features/calendar/presentation/providers/calendar_providers.dart';
import 'package:fundsy/features/plan/presentation/widgets/plan_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// Colors of the calendar's figures: the same green and red as the track
/// bars.
const _inflowColor = AppColors.credit;
const _outflowColor = AppColors.debit;

/// A month calendar of activity (`/calendar`): each day shows how much came
/// in and went out, and days without activity show only their number. The
/// month changes with the app bar stepper or by swiping the calendar.
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(calendarMonthProvider);
    final controller = ref.read(calendarMonthProvider.notifier);
    final activity = ref.watch(monthActivityProvider(month));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.calendar),
        actions: [MonthStepper(month: month, onPrevious: controller.previous, onNext: controller.next)],
      ),
      body: ResponsiveCenter(
        child: RefreshIndicator(
          color: context.accent,
          onRefresh: () => ref.refresh(monthActivityProvider(month).future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.pagePadding,
            children: [
              _Totals(activity: activity),
              const SizedBox(height: AppSpacing.section),
              GestureDetector(
                onHorizontalDragEnd: (details) {
                  final velocity = details.primaryVelocity ?? 0.0;
                  if (velocity > 200.0) controller.previous();
                  if (velocity < -200.0) controller.next();
                },
                child: AppCard(
                  padding: const EdgeInsets.all(AppSpacing.card),
                  child: switch (activity) {
                    AsyncError() => _Error(onRetry: () => ref.invalidate(monthActivityProvider(month))),
                    _ => _MonthGrid(month: month, activity: activity.value, loading: activity.isLoading),
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.sectionTitleGap),
              const _Legend(),
            ],
          ),
        ),
      ),
    );
  }
}

/// The month's total inflow and outflow.
class _Totals extends StatelessWidget {
  const _Totals({required this.activity});

  final AsyncValue<MonthActivity> activity;

  @override
  Widget build(BuildContext context) {
    final value = activity.value;
    if (value == null) return const SizedBox(height: 44.0);
    return StatRow(
      large: true,
      stats: [
        (label: context.l10n.inflowThisMonth, amount: value.totalInflow, color: _inflowColor),
        (label: context.l10n.outflowThisMonth, amount: value.totalOutflow, color: _outflowColor),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.month, required this.activity, required this.loading});

  final YearMonth month;

  /// Null while the first load is running.
  final MonthActivity? activity;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final firstWeekday = localizations.firstDayOfWeekIndex; // 0 = Sunday
    final weekdays = [for (var i = 0; i < 7; i++) localizations.narrowWeekdays[(firstWeekday + i) % 7]];

    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    // DateTime.weekday is 1 (Monday)–7 (Sunday); % 7 makes Sunday 0.
    final leadingBlanks = (DateTime(month.year, month.month).weekday % 7 - firstWeekday + 7) % 7;
    final cellCount = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;
    final now = DateTime.now();
    final today = now.year == month.year && now.month == month.month ? now.day : null;

    final rows = <Widget>[
      Row(
        children: [
          for (final weekday in weekdays)
            Expanded(
              child: Text(
                weekday,
                textAlign: TextAlign.center,
                style: context.textStyles.bodySmall!.copyWith(fontWeight: FontWeight.w500, color: context.muted),
              ),
            ),
        ],
      ),
      const SizedBox(height: 8.0),
    ];
    for (var start = 0; start < cellCount; start += 7) {
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var cell = start; cell < start + 7; cell++)
              Expanded(
                child: switch (cell - leadingBlanks + 1) {
                  final day when day >= 1 && day <= daysInMonth => _DayCell(
                    day: day,
                    isToday: day == today,
                    activity: activity?.days[day],
                  ),
                  _ => const SizedBox(height: _DayCell.height),
                },
              ),
          ],
        ),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        Column(children: rows),
        if (loading && activity == null) CircularProgressIndicator(color: context.accent),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.isToday, required this.activity});

  static const double height = 64.0;

  final int day;
  final bool isToday;

  /// Null when nothing happened that day.
  final DayActivity? activity;

  @override
  Widget build(BuildContext context) {
    final activity = this.activity;
    final numberStyle = context.textStyles.bodySmall!.copyWith(
      fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
      color: isToday ? context.onAccent : context.colors.onSurface,
    );

    final cell = SizedBox(
      height: height,
      child: Column(
        children: [
          Container(
            width: 24.0,
            height: 24.0,
            alignment: Alignment.center,
            decoration: isToday ? BoxDecoration(color: context.accent, shape: BoxShape.circle) : null,
            child: Text('$day', style: numberStyle),
          ),
          const SizedBox(height: 2.0),
          if (activity != null && activity.hasInflow)
            _Figure(prefix: '+', amount: activity.inflow, color: _inflowColor),
          if (activity != null && activity.hasOutflow)
            _Figure(prefix: '-', amount: activity.outflow, color: _outflowColor),
        ],
      ),
    );

    if (activity == null) return cell;
    // The cells show rounded figures; the tooltip has the exact amounts.
    return Tooltip(
      triggerMode: TooltipTriggerMode.tap,
      message: [
        if (activity.hasInflow) context.l10n.inAmount('${activity.inflow}'),
        if (activity.hasOutflow) context.l10n.outAmount('${activity.outflow}'),
      ].join('\n'),
      child: cell,
    );
  }
}

/// A compact signed figure (e.g. `+1.2K`) that shrinks to fit its cell.
class _Figure extends StatelessWidget {
  const _Figure({required this.prefix, required this.amount, required this.color});

  final String prefix;
  final Money amount;
  final Color color;

  /// Display only: rounding to a compact figure is the one place a money
  /// value goes through a double, and nothing is computed from the result.
  static String _compact(Money amount) => NumberFormat.compact().format(amount.toDouble());

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$prefix${_compact(amount)}',
          maxLines: 1,
          style: context.textStyles.labelSmall!.copyWith(fontWeight: FontWeight.w700, color: color),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    Widget item(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10.0,
          height: 10.0,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6.0),
        Text(label, style: context.bodyText.copyWith(color: context.muted)),
      ],
    );

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            item(_inflowColor, context.l10n.transactionTypeInflow),
            const SizedBox(width: 24.0),
            item(_outflowColor, context.l10n.transactionTypeOutflow),
          ],
        ),
        const SizedBox(height: 8.0),
        Text(
          context.l10n.tapDayForAmounts,
          textAlign: TextAlign.center,
          style: context.bodyText.copyWith(color: context.muted),
        ),
      ],
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => RetryMessage(message: context.l10n.monthLoadFailed, onRetry: onRetry);
}
