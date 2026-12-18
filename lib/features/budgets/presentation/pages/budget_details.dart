import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/widgets/amount_text.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/month_stepper.dart';
import 'package:fundsy/core/widgets/square_action.dart';
import 'package:fundsy/core/widgets/async_entity_scaffold.dart';
import 'package:fundsy/core/widgets/placeholder_view.dart';
import 'package:fundsy/core/widgets/track_bar.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/budgets/domain/entities/budget.dart';
import 'package:fundsy/features/budgets/presentation/providers/budget_providers.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_delete_flow.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/plan/presentation/providers/plan_providers.dart';
import 'package:fundsy/features/plan/presentation/widgets/fund_sheet.dart';
import 'package:fundsy/features/plan/presentation/widgets/plan_widgets.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/presentation/widgets/transaction_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/two_pane_layout.dart';

/// One expense category's budget for a month (`/plan/budgets/:id?month=`):
/// funding, carry-over, what's left and spent, actions, and that month's
/// transactions in the category.
class BudgetDetails extends ConsumerWidget {
  const BudgetDetails({super.key, required this.categoryId, this.month});

  final String categoryId;

  /// Defaults to the month shown on the Plan tab.
  final YearMonth? month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final BudgetKey key = (categoryId: categoryId, month: month ?? ref.watch(planMonthProvider));
    return AsyncEntityScaffold<Budget>(
      value: ref.watch(budgetProvider(key)),
      title: context.l10n.budget,
      notFoundMessage: context.l10n.budgetCategoryMissing,
      builder: (budget) => _BudgetDetailsView(budget: budget),
    );
  }
}

class _BudgetDetailsView extends ConsumerStatefulWidget {
  const _BudgetDetailsView({required this.budget});

  final Budget budget;

  @override
  ConsumerState<_BudgetDetailsView> createState() => _BudgetDetailsViewState();
}

class _BudgetDetailsViewState extends ConsumerState<_BudgetDetailsView> {
  bool _busy = false;

  Budget get _budget => widget.budget;
  BudgetKey get _key => (categoryId: _budget.categoryId, month: _budget.month);

  Future<Category?> _category() async {
    final categories = await ref.read(categoriesProvider.future);
    return categories.where((category) => category.id == _budget.categoryId).firstOrNull;
  }

  Future<void> _moveFunds() async {
    if (!_budget.amountFunded.isPositive) {
      showCategorySnackBar(context, context.l10n.budgetNoFundsToMove);
      return;
    }
    final moved = await showFundSheet(
      context,
      source: BudgetLocation(categoryId: _budget.categoryId, month: _budget.month),
      available: _budget.amountFunded,
      month: _budget.month,
    );
    if (moved && mounted) showCategorySnackBar(context, context.l10n.fundsMoved);
  }

  Future<void> _hide() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => CategoryDialog(
        title: context.l10n.hideCategoryTitle,
        message: context.l10n.hideCategoryBody,
        actions: [
          CategoryDialogAction(label: context.l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
          CategoryDialogAction(label: context.l10n.hide, onPressed: () => Navigator.of(context).pop(true)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(hideCategoryProvider)(_budget.categoryId, true);
      requestAutomationRun(ref);
      if (!mounted) return;
      context.pop();
      showCategorySnackBar(context, context.l10n.categoryHiddenSnack);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showCategorySnackBar(context, categoryErrorMessage(context, error));
    }
  }

  /// Returns every month's funding to the money bag; the category stays.
  /// Only possible while the budget has no transactions in this month.
  Future<void> _remove() async {
    final transactions = await ref.read(categoryMonthTransactionsProvider(_key).future);
    if (!mounted) return;
    if (transactions.isNotEmpty) {
      await showDialog<void>(
        context: context,
        builder: (context) => CategoryDialog(
          title: context.l10n.cannotRemoveBudget,
          message: context.l10n.errorBudgetHasTransactions(transactions.length, monthLabel(_budget.month)),
          actions: [CategoryDialogAction(label: context.l10n.commonOk, onPressed: () => Navigator.of(context).pop())],
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => CategoryDialog(
        title: context.l10n.removeBudgetTitle,
        message: context.l10n.removeBudgetBody(_budget.categoryName, monthLabel(_budget.month)),
        actions: [
          CategoryDialogAction(label: context.l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
          CategoryDialogAction(
            label: context.l10n.removeBudgetShort,
            isDestructive: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final removeBudget = await ref.read(removeBudgetProvider.future);
      final returned = await removeBudget(_budget.categoryId, _budget.month);
      requestAutomationRun(ref);
      if (!mounted) return;
      context.pop();
      showCategorySnackBar(
        context,
        returned.isZero ? context.l10n.budgetRemovedPlainSnack : context.l10n.budgetRemovedSnack('$returned'),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showCategorySnackBar(context, categoryErrorMessage(context, error));
    }
  }

  Future<void> _delete() async {
    final category = await _category();
    if (!mounted || category == null) return;
    setState(() => _busy = true);
    final deleted = await deleteCategoryWithPrompt(context, ref, category);
    if (!mounted) return;
    if (deleted) {
      context.pop();
      showCategorySnackBar(context, context.l10n.categoryDeleted);
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final budget = _budget;
    final (carryLabel, carry) = budgetCarryOver(context, budget);
    final (remainingLabel, remaining) = budgetRemaining(context, budget);
    // The page also opens for a category without a budget (e.g. from the
    // spending ranking); only a budget can be removed.
    final isBudget =
        ref.watch(budgetsProvider(budget.month)).value?.any((other) => other.categoryId == budget.categoryId) ?? false;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0.0,
        title: DetailAppBarTitle(
          icon: CategoryIcon(icon: budget.categoryIcon, color: budget.categoryColor),
          title: budget.categoryName,
          subtitle: context.l10n.budgetMonthSubtitle(monthLabel(budget.month)),
        ),
      ),
      // Wide: the figures and actions on the left, the transactions on the right.
      body: TwoPaneScrollView(
        onRefresh: () async => ref
          ..invalidate(budgetProvider(_key))
          ..invalidate(categoryMonthTransactionsProvider(_key)),
        start: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.page, AppSpacing.page, 0.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HeroFigure(
                    label: context.l10n.fundedThisMonth,
                    value: AmountText(
                      amount: budget.amountFunded,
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
                      (label: carryLabel, amount: carry, color: budget.hasOverdraft ? TrackColors.overspent : null),
                      (
                        label: remainingLabel,
                        amount: remaining,
                        color: budget.isOverspent ? TrackColors.overspent : null,
                      ),
                      (label: context.l10n.spent, amount: budget.amountSpent, color: null),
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
                        icon: Symbols.visibility_off_rounded,
                        label: context.l10n.hide,
                        tooltip: context.l10n.hideCategory,
                        onPressed: _busy ? null : _hide,
                      ),
                      SquareActionButton(
                        icon: Symbols.edit_rounded,
                        label: context.l10n.commonEdit,
                        tooltip: context.l10n.editCategory,
                        onPressed: _busy
                            ? null
                            : () => context.pushNamed('edit-category', pathParameters: {'id': budget.categoryId}),
                      ),
                      if (isBudget)
                        SquareActionButton(
                          icon: Symbols.playlist_remove_rounded,
                          label: context.l10n.removeBudgetShort,
                          tooltip: context.l10n.removeBudget,
                          isDestructive: true,
                          onPressed: _busy ? null : _remove,
                        ),
                      SquareActionButton(
                        icon: Symbols.delete_rounded,
                        label: context.l10n.commonDelete,
                        tooltip: context.l10n.deleteCategory,
                        isDestructive: true,
                        onPressed: _busy ? null : _delete,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        end: [_CategoryTransactions(budgetKey: _key)],
      ),
    );
  }
}

/// The category's transactions in the budget's month, as a sliver.
class _CategoryTransactions extends ConsumerWidget {
  const _CategoryTransactions({required this.budgetKey});

  final BudgetKey budgetKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(categoryMonthTransactionsProvider(budgetKey));
    final accounts = {
      for (final account in ref.watch(accountsProvider).value ?? const <Account>[]) account.id: account,
    };
    final categories = {
      for (final category in ref.watch(categoriesProvider).value ?? const <Category>[]) category.id: category,
    };

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.section,
              AppSpacing.page,
              AppSpacing.sectionTitleGap,
            ),
            child: SectionTitle(context.l10n.transactions),
          ),
        ),
        ...transactions.when(
          loading: () => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Center(child: CircularProgressIndicator(color: context.accent)),
              ),
            ),
          ],
          error: (_, _) => [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  Text(context.l10n.transactionsLoadFailed, style: context.bodyText.copyWith(color: context.muted)),
                  TextButton(
                    onPressed: () => ref.invalidate(categoryMonthTransactionsProvider(budgetKey)),
                    style: TextButton.styleFrom(
                      foregroundColor: context.accentForeground,
                      textStyle: context.textButtonStyle,
                    ),
                    child: Text(context.l10n.commonTryAgain),
                  ),
                ],
              ),
            ),
          ],
          data: (items) => items.isEmpty
              ? [
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 200.0,
                      child: PlaceholderView(
                        icon: Symbols.receipt_long_rounded,
                        title: context.l10n.noTransactions,
                        message: context.l10n.nothingSpentIn(monthLabel(budgetKey.month)),
                      ),
                    ),
                  ),
                ]
              : [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                    sliver: SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.listItem),
                      itemBuilder: (context, index) {
                        final transaction = items[index];
                        return TransactionEntryTile(
                          entry: SingleEntry(transaction),
                          accounts: accounts,
                          categories: categories,
                          onTap: () => context.pushNamed('transaction-details', pathParameters: {'id': transaction.id}),
                        );
                      },
                    ),
                  ),
                ],
        ),
      ],
    );
  }
}
