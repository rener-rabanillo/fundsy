import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/placeholder_view.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';
import 'package:fundsy/core/widgets/two_pane_layout.dart';
import 'package:fundsy/features/budgets/presentation/providers/budget_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/goals/presentation/providers/goal_providers.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/plan/presentation/providers/plan_providers.dart';
import 'package:fundsy/features/plan/presentation/widgets/fund_sheet.dart';
import 'package:fundsy/features/plan/presentation/widgets/plan_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';

/// The Plan tab body: the money bag and the Budgets / Goals tabs (on wide
/// screens the money bag stays in the left column, the tabs on the right). The app
/// bar (with the month stepper, see `PlanMonthStepper`) and bottom
/// navigation come from `MainAppLayout`.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  Future<void> _fund(BuildContext context, WidgetRef ref) async {
    final bag = ref.read(moneyBagProvider).value;
    if (bag == null) return;
    final moved = await showFundSheet(
      context,
      source: const MoneyBagLocation(),
      available: bag,
      month: ref.read(planMonthProvider),
    );
    if (moved && context.mounted) showCategorySnackBar(context, context.l10n.fundsAssigned);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(planMonthProvider);
    final moneyBag = MoneyBag(
      amount: ref.watch(moneyBagProvider),
      onFund: () => _fund(context, ref),
      onRetry: () => ref.invalidate(moneyBagProvider),
    );

    // The Budgets / Goals tabs, with [tabBarPadding] around the tab bar and
    // [listPadding] inside each list.
    Widget tabs({required EdgeInsets tabBarPadding, required EdgeInsets listPadding}) => DefaultTabController(
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: tabBarPadding,
            child: TabBar(
              tabs: [
                Tab(text: context.l10n.budgets),
                Tab(text: context.l10n.goals),
              ],
              indicatorColor: context.accent,
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: context.accentForeground,
              unselectedLabelColor: context.muted,
              labelStyle: context.textButtonStyle,
              unselectedLabelStyle: context.textStyles.bodyLarge,
              dividerColor: context.outline,
              overlayColor: WidgetStatePropertyAll(context.accent.withValues(alpha: 0.08)),
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _BudgetsTab(month: month, padding: listPadding),
                _GoalsTab(padding: listPadding),
              ],
            ),
          ),
        ],
      ),
    );

    // Wide: the money bag stays on the left, the tabs fill the right column.
    return TwoPaneLayout(
      singleMaxWidth: ContentWidth.tab,
      single: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.page, AppSpacing.page, AppSpacing.listItem),
            child: moneyBag,
          ),
          Expanded(
            child: tabs(tabBarPadding: EdgeInsets.zero, listPadding: AppSpacing.tabListPadding),
          ),
        ],
      ),
      start: (context) => ListView(padding: AppSpacing.pagePadding, children: [moneyBag]),
      end: (context) => tabs(
        tabBarPadding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.page, AppSpacing.page, 0.0),
        listPadding: AppSpacing.pagePadding,
      ),
    );
  }
}

class _BudgetsTab extends ConsumerWidget {
  const _BudgetsTab({required this.month, required this.padding});

  final YearMonth month;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addButton = AddItemButton(
      label: context.l10n.addCategory,
      onPressed: () => context.pushNamed('new-category', queryParameters: {'type': 'expense', 'lockType': 'true'}),
    );

    return RefreshIndicator(
      color: context.accent,
      onRefresh: () {
        ref.invalidate(moneyBagProvider);
        return ref.refresh(budgetsProvider(month).future);
      },
      child: ref
          .watch(budgetsProvider(month))
          .when(
            loading: () => Center(child: CircularProgressIndicator(color: context.accent)),
            error: (error, _) => _TabError(
              message: context.l10n.budgetsLoadFailed,
              onRetry: () => ref.invalidate(budgetsProvider(month)),
            ),
            data: (budgets) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: padding,
              children: [
                addButton,
                const SizedBox(height: AppSpacing.section),
                if (budgets.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 32.0),
                    child: PlaceholderView(
                      icon: Symbols.inventory_rounded,
                      title: context.l10n.noBudgetsYet,
                      message: context.l10n.noBudgetsYetBody,
                    ),
                  ),
                for (final budget in budgets) ...[
                  BudgetCard(
                    budget: budget,
                    onTap: () => context.pushNamed(
                      'budget-details',
                      pathParameters: {'id': budget.categoryId},
                      queryParameters: {'month': '${budget.month}'},
                    ),
                  ),
                  const SizedBox(height: AppSpacing.listItem),
                ],
              ],
            ),
          ),
    );
  }
}

class _GoalsTab extends ConsumerWidget {
  const _GoalsTab({required this.padding});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addButton = AddItemButton(label: context.l10n.addGoal, onPressed: () => context.pushNamed('new-goal'));

    return RefreshIndicator(
      color: context.accent,
      onRefresh: () {
        ref.invalidate(moneyBagProvider);
        return ref.refresh(goalsProvider.future);
      },
      child: ref
          .watch(goalsProvider)
          .when(
            loading: () => Center(child: CircularProgressIndicator(color: context.accent)),
            error: (error, _) =>
                _TabError(message: context.l10n.goalsLoadFailed, onRetry: () => ref.invalidate(goalsProvider)),
            data: (goals) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: padding,
              children: [
                addButton,
                const SizedBox(height: AppSpacing.section),
                if (goals.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 32.0),
                    child: PlaceholderView(
                      icon: Symbols.flag_rounded,
                      title: context.l10n.noGoalsYet,
                      message: context.l10n.noGoalsYetBody,
                    ),
                  ),
                for (final goal in goals) ...[
                  GoalCard(
                    goal: goal,
                    onTap: () => context.pushNamed('goal-details', pathParameters: {'id': goal.id}),
                  ),
                  const SizedBox(height: AppSpacing.listItem),
                ],
              ],
            ),
          ),
    );
  }
}

class _TabError extends StatelessWidget {
  const _TabError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [RetryMessage(message: message, onRetry: onRetry)],
    );
  }
}
