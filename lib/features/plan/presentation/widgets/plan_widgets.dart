import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/widgets/amount_text.dart';
import 'package:fundsy/core/widgets/app_card.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/month_stepper.dart';
import 'package:fundsy/core/widgets/track_bar.dart';
import 'package:fundsy/features/budgets/domain/entities/budget.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/plan/presentation/providers/plan_providers.dart';
import 'package:fundsy/l10n/l10n.dart';

// ---------------------------------------------------------------------------
// Labels
// ---------------------------------------------------------------------------

/// `₱0.00 funded + ₱100.00 from last month` or `… - ₱10.00 from last month`.
String budgetFundingLabel(BuildContext context, Budget budget) {
  final carry = budget.carryOver;
  final sign = carry.isNegative ? '-' : '+';
  return context.l10n.budgetFundingLine('${budget.amountFunded}', sign, '${carry.isNegative ? -carry : carry}');
}

/// The remaining-budget label and its absolute amount: "Left" or "Overspent".
(String, Money) budgetRemaining(BuildContext context, Budget budget) {
  final remaining = budget.amountRemaining;
  return remaining.isNegative ? (context.l10n.overspent, -remaining) : (context.l10n.left, remaining);
}

/// "Rolled over" or "Overdraft" and the absolute carry-over amount.
(String, Money) budgetCarryOver(BuildContext context, Budget budget) =>
    budget.hasOverdraft ? (context.l10n.overdraft, -budget.carryOver) : (context.l10n.rolledOver, budget.carryOver);

// ---------------------------------------------------------------------------
// Track bar
// ---------------------------------------------------------------------------

/// How full a budget's track bar is, and in which color.
///
/// The bar's maximum is the total budget (funded + rolled over, or funded −
/// overdraft). Green is what's left; the empty part is what's been spent.
/// Once spending passes the total, the bar fills back up in red. When the
/// total is zero or less (an overdraft not covered by this month's funding),
/// the whole bar is red.
({double fraction, Color color}) budgetTrack(Budget budget) {
  final total = budget.totalBudget;
  final remaining = budget.amountRemaining;
  if (!total.isPositive) {
    final empty = total.isZero && !budget.amountSpent.isPositive;
    return (fraction: empty ? 0.0 : 1.0, color: TrackColors.overspent);
  }
  if (remaining.isNegative) {
    return (fraction: (-remaining).dividedBy(total).clamp(0.0, 1.0), color: TrackColors.overspent);
  }
  return (fraction: remaining.dividedBy(total).clamp(0.0, 1.0), color: TrackColors.remaining);
}

/// A goal's track bar: the funded share of the target, in green.
double goalTrackFraction(Goal goal) =>
    goal.targetAmount.isZero ? 0.0 : goal.amountFunded.dividedBy(goal.targetAmount).clamp(0.0, 1.0);

// ---------------------------------------------------------------------------
// Stats
// ---------------------------------------------------------------------------

/// One figure in a [StatRow]: a muted label over a bold amount.
typedef Stat = ({String label, Money amount, Color? color});

/// Figures side by side, separated by vertical lines.
///
/// In cards (the default) the label is a 10px card label and the amount a
/// 12px card title. With [large] (detail screens, the calendar) the label is
/// 12px and the amount 16px, and each figure is centered in its column.
class StatRow extends StatelessWidget {
  const StatRow({super.key, required this.stats, this.large = false});

  final List<Stat> stats;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final labelStyle = large ? context.bodyText.copyWith(color: context.muted) : context.cardLabelStyle;
    final baseAmountStyle = large
        ? context.textStyles.bodyLarge!.copyWith(fontWeight: FontWeight.w700, color: context.colors.onSurface)
        : context.cardTitleStyle;
    final children = <Widget>[];
    for (final (index, stat) in stats.indexed) {
      if (index > 0) {
        children.add(
          Container(
            width: 1.0,
            height: large ? 40.0 : 28.0,
            margin: const EdgeInsets.symmetric(horizontal: 12.0),
            color: context.outline,
          ),
        );
      }
      children.add(
        Expanded(
          child: Column(
            crossAxisAlignment: large ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              Text(stat.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: labelStyle),
              AmountText(
                amount: stat.amount,
                style: baseAmountStyle.copyWith(color: stat.color),
                alignment: large ? Alignment.center : AlignmentDirectional.centerStart,
              ),
            ],
          ),
        ),
      );
    }
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: children),
    );
  }
}

// ---------------------------------------------------------------------------
// Cards
// ---------------------------------------------------------------------------

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.stats,
    required this.trackFraction,
    required this.trackColor,
    required this.onTap,
    this.dimmed = false,
  });

  final String icon;
  final Color color;
  final String title;
  final String subtitle;
  final List<Stat> stats;
  final double trackFraction;
  final Color trackColor;
  final VoidCallback onTap;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return ListItemCard(
      onTap: onTap,
      dimmed: dimmed,
      leading: CategoryIcon(icon: icon, color: color),
      title: title,
      label: subtitle,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StatRow(stats: stats),
          const SizedBox(height: AppSpacing.listItem),
          TrackBar(fraction: trackFraction, color: trackColor),
        ],
      ),
    );
  }
}

class BudgetCard extends StatelessWidget {
  const BudgetCard({super.key, required this.budget, required this.onTap});

  final Budget budget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final track = budgetTrack(budget);
    final (remainingLabel, remaining) = budgetRemaining(context, budget);
    return _PlanCard(
      icon: budget.categoryIcon,
      color: budget.categoryColor,
      dimmed: budget.categoryIsHidden,
      title: budget.categoryIsHidden ? context.l10n.hiddenSuffix(budget.categoryName) : budget.categoryName,
      subtitle: budgetFundingLabel(context, budget),
      stats: [
        (label: remainingLabel, amount: remaining, color: budget.isOverspent ? TrackColors.overspent : null),
        (label: context.l10n.spent, amount: budget.amountSpent, color: null),
      ],
      trackFraction: track.fraction,
      trackColor: track.color,
      onTap: onTap,
    );
  }
}

class GoalCard extends StatelessWidget {
  const GoalCard({super.key, required this.goal, required this.onTap});

  final Goal goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final target = context.l10n.targetAmountLine('${goal.targetAmount}');
    return _PlanCard(
      icon: goal.icon,
      color: goal.color,
      title: goal.name,
      subtitle: goal.isAchieved ? context.l10n.achievedSuffix(target) : target,
      stats: [
        (label: context.l10n.fundedLabel, amount: goal.amountFunded, color: null),
        (label: context.l10n.leftToReachGoal, amount: goal.amountRemaining, color: null),
      ],
      trackFraction: goalTrackFraction(goal),
      trackColor: TrackColors.remaining,
      onTap: onTap,
      dimmed: goal.isAchieved,
    );
  }
}

// ---------------------------------------------------------------------------
// Buttons and header pieces
// ---------------------------------------------------------------------------

/// The right-aligned "Add …" text button used above lists (as on Accounts).
class AddItemButton extends StatelessWidget {
  const AddItemButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: AppTextButton(icon: Symbols.add_circle_rounded, label: label, onPressed: onPressed),
    );
  }
}

/// The Plan tab's app bar action: a [MonthStepper] bound to
/// [planMonthProvider].
class PlanMonthStepper extends ConsumerWidget {
  const PlanMonthStepper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(planMonthProvider.notifier);
    return MonthStepper(month: ref.watch(planMonthProvider), onPrevious: controller.previous, onNext: controller.next);
  }
}

/// The money bag: one compact card with the money bag icon, the amount still
/// to assign (label above it) and a Fund button that opens the fund sheet.
/// Kept to a single row so the Budgets and Goals lists get most of the
/// screen.
class MoneyBag extends StatelessWidget {
  const MoneyBag({super.key, required this.amount, required this.onFund, required this.onRetry});

  final AsyncValue<Money> amount;
  final VoidCallback onFund;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final amountStyle = context.textStyles.bodyLarge!.copyWith(
      fontWeight: FontWeight.w700,
      color: context.colors.onSurface,
    );

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.card),
      child: Row(
        children: [
          const TintedIcon(icon: Symbols.money_bag_rounded),
          const SizedBox(width: AppSpacing.cardIconGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                CardLabel(context.l10n.moneyBagTitle),
                switch (amount) {
                  AsyncData(:final value) => AmountText(
                    amount: value,
                    style: amountStyle.copyWith(color: value.isNegative ? TrackColors.overspent : null),
                  ),
                  AsyncError() => InkWell(
                    onTap: onRetry,
                    child: Text(
                      context.l10n.loadFailedTryAgain,
                      style: context.cardTitleStyle.copyWith(color: context.accentForeground),
                    ),
                  ),
                  _ => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: SizedBox.square(
                      dimension: 18.0,
                      child: CircularProgressIndicator(strokeWidth: 2.0, color: context.accent),
                    ),
                  ),
                },
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.cardIconGap),
          FilledButton(
            onPressed: amount.hasValue ? onFund : null,
            style: FilledButton.styleFrom(
              backgroundColor: context.primaryButton,
              foregroundColor: context.onPrimaryButton,
              disabledBackgroundColor: context.disabledButton,
              disabledForegroundColor: context.onDisabledButton,
              minimumSize: const Size(0.0, 40.0),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
              padding: const EdgeInsetsDirectional.fromSTEB(16.0, 0.0, 8.0, 0.0),
              textStyle: context.textButtonStyle,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.l10n.fund),
                const SizedBox(width: 4.0),
                const Icon(Symbols.keyboard_arrow_down_rounded, size: 20.0),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
