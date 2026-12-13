import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/widgets/amount_text.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/square_action.dart';
import 'package:fundsy/core/widgets/async_entity_scaffold.dart';
import 'package:fundsy/core/widgets/track_bar.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/goals/domain/entities/goal_contribution_schedule.dart';
import 'package:fundsy/features/goals/presentation/providers/goal_providers.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/plan/presentation/providers/plan_providers.dart';
import 'package:fundsy/features/plan/presentation/widgets/fund_sheet.dart';
import 'package:fundsy/features/plan/presentation/widgets/plan_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/enum_labels.dart';

/// One goal (`/plan/goals/:id`): funded amount, what's left, actions and,
/// for fixed goals, the contribution schedule.
class GoalDetails extends ConsumerWidget {
  const GoalDetails({super.key, required this.goalId});

  final String goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncEntityScaffold<Goal>(
      value: ref.watch(goalProvider(goalId)),
      title: context.l10n.goalLabel,
      notFoundMessage: context.l10n.errorGoalNotFound,
      builder: (goal) => _GoalDetailsView(goal: goal),
    );
  }
}

class _GoalDetailsView extends ConsumerStatefulWidget {
  const _GoalDetailsView({required this.goal});

  final Goal goal;

  @override
  ConsumerState<_GoalDetailsView> createState() => _GoalDetailsViewState();
}

class _GoalDetailsViewState extends ConsumerState<_GoalDetailsView> {
  bool _busy = false;

  Goal get _goal => widget.goal;

  Future<void> _moveFunds() async {
    if (!_goal.amountFunded.isPositive) {
      showCategorySnackBar(context, context.l10n.goalNoFunds);
      return;
    }
    final moved = await showFundSheet(
      context,
      source: GoalLocation(_goal.id),
      available: _goal.amountFunded,
      month: ref.read(planMonthProvider),
    );
    if (moved && mounted) showCategorySnackBar(context, context.l10n.fundsMoved);
  }

  Future<void> _toggleAchieved() async {
    final achieving = !_goal.isAchieved;
    setState(() => _busy = true);
    try {
      await (await ref.read(markGoalAchievedProvider.future))(_goal.id, achieved: achieving);
      requestAutomationRun(ref);
      if (mounted) {
        showCategorySnackBar(context, achieving ? context.l10n.goalMarkedAchieved : context.l10n.goalMarkedNotAchieved);
      }
    } catch (error) {
      if (mounted) showCategorySnackBar(context, planErrorMessage(context, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final funded = _goal.amountFunded;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => CategoryDialog(
        title: context.l10n.deleteGoal,
        message: funded.isPositive
            ? context.l10n.deleteGoalWithFunds(_goal.name, '$funded')
            : context.l10n.deleteGoalBody(_goal.name),
        actions: [
          CategoryDialogAction(label: context.l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
          CategoryDialogAction(
            label: context.l10n.commonDelete,
            isDestructive: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await (await ref.read(deleteGoalProvider.future))(_goal.id);
      requestAutomationRun(ref);
      if (!mounted) return;
      context.pop();
      showCategorySnackBar(context, context.l10n.goalDeleted);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showCategorySnackBar(context, planErrorMessage(context, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final goal = _goal;
    final schedule = GoalContributionSchedule.forGoal(goal);
    final subtitle = [
      context.l10n.goalTypeGoal(goal.type.l10nLabel(context)),
      if (goal.isAchieved) context.l10n.achieved,
    ].join(' · ');

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.page, AppSpacing.page, 0.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroFigure(
            label: context.l10n.totalFunded,
            value: AmountText(
              amount: goal.amountFunded,
              style: context.textStyles.headlineLarge!.copyWith(
                fontWeight: FontWeight.w700,
                color: context.colors.onSurface,
              ),
              alignment: Alignment.center,
            ),
          ),
          const SizedBox(height: AppSpacing.section),
          StatRow(
            large: true,
            stats: [
              (label: context.l10n.leftToReachGoal, amount: goal.amountRemaining, color: null),
              (label: context.l10n.targetAmount, amount: goal.targetAmount, color: null),
            ],
          ),
          const SizedBox(height: AppSpacing.section),
          SquareActionBar(
            actions: [
              SquareActionButton(
                icon: Symbols.swap_horiz_rounded,
                label: context.l10n.moveFunds,
                onPressed: _busy ? null : _moveFunds,
              ),
              SquareActionButton(
                icon: Symbols.verified_rounded,
                label: goal.isAchieved ? context.l10n.achieved : context.l10n.markAchieved,
                tooltip: goal.isAchieved ? context.l10n.markAsNotAchieved : context.l10n.markAsAchieved,
                selected: goal.isAchieved,
                onPressed: _busy ? null : _toggleAchieved,
              ),
              SquareActionButton(
                icon: Symbols.edit_rounded,
                label: context.l10n.commonEdit,
                tooltip: context.l10n.editGoal,
                onPressed: _busy ? null : () => context.pushNamed('edit-goal', pathParameters: {'id': goal.id}),
              ),
              SquareActionButton(
                icon: Symbols.delete_rounded,
                label: context.l10n.commonDelete,
                tooltip: context.l10n.deleteGoal,
                isDestructive: true,
                onPressed: _busy ? null : _delete,
              ),
            ],
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0.0,
        title: DetailAppBarTitle(
          icon: CategoryIcon(icon: goal.icon, color: goal.color),
          title: goal.name,
          subtitle: subtitle,
        ),
      ),
      body: RefreshIndicator(
        color: context.accent,
        onRefresh: () async => ref.invalidate(goalProvider(_goal.id)),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: header),
            if (schedule != null && schedule.contributions.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.section, AppSpacing.page, 0.0),
                sliver: SliverToBoxAdapter(
                  child: AppSection(
                    title: context.l10n.contributionSchedule,
                    children: [
                      Text(
                        context.l10n.contributionProgress(
                          '${schedule.fundedCount}',
                          '${schedule.contributions.length}',
                          '${schedule.contributionPerPeriod}',
                          goal.schedule!.contributionPeriod.l10nLabel(context).toLowerCase(),
                        ),
                        style: context.bodyText.copyWith(color: context.muted),
                      ),
                      for (final contribution in schedule.contributions) _ContributionTile(contribution: contribution),
                    ],
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.page)),
          ],
        ),
      ),
    );
  }
}

class _ContributionTile extends StatelessWidget {
  const _ContributionTile({required this.contribution});

  final GoalContribution contribution;

  @override
  Widget build(BuildContext context) {
    final funded = contribution.isFunded;
    return ListItemCard(
      leading: TintedIcon(
        icon: funded ? Symbols.check_circle_rounded : Symbols.event_rounded,
        fill: funded ? 1.0 : 0.0,
        color: funded ? TrackColors.remaining : null,
      ),
      title: DateFormat.yMMMd().format(contribution.dueDate),
      label: funded
          ? context.l10n.contributionNumberFunded('${contribution.number}')
          : context.l10n.contributionNumber('${contribution.number}'),
      trailing: AmountText(
        amount: contribution.amount,
        alignment: AlignmentDirectional.centerEnd,
        style: context.cardTitleStyle,
      ),
      footer: TrackBar(fraction: contribution.progress),
    );
  }
}
