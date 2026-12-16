import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';
import 'package:fundsy/core/widgets/two_pane_layout.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/home/presentation/widgets/home_greeting.dart';
import 'package:fundsy/features/home/presentation/widgets/home_shortcut_button.dart';
import 'package:fundsy/features/reports/presentation/widgets/report_cards.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/upcoming_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/pages/scheduled_transactions_screen.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/providers/scheduled_transaction_providers.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/widgets/upcoming_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';

/// The Home tab body: the date and a greeting, a 2×2 grid of shortcuts (one row of 4 from 600 wide), the UPCOMING scheduled
/// transactions in a horizontal list, then the reports (Incomes vs Expenses,
/// Most Spent Categories, Budgets vs Actuals). The app bar and bottom navigation come
/// from `MainAppLayout`. Pulling down refreshes and runs the automations.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static List<({IconData icon, String label, String route})> _shortcuts(AppLocalizations l10n) => [
    (icon: Symbols.category_rounded, label: l10n.categories, route: 'categories'),
    (icon: Symbols.calendar_month_rounded, label: l10n.calendar, route: 'calendar'),
    (icon: Symbols.monitor_heart_rounded, label: l10n.riskAnalysis, route: 'risk-analysis'),
    (icon: Symbols.forum_rounded, label: l10n.chat, route: 'chat'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = [
      const HomeGreeting(),
      // 2×2 when narrow, one row of 4 from 600 wide.
      ResponsiveLayoutBuilder.sized(
        builder: (context, size) => GridView.count(
          crossAxisCount: size.isTablet ? 4 : 2,
          mainAxisSpacing: AppSpacing.listItem,
          crossAxisSpacing: AppSpacing.listItem,
          childAspectRatio: 1.6,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final shortcut in _shortcuts(context.l10n))
              HomeShortcutButton(
                icon: shortcut.icon,
                label: shortcut.label,
                onPressed: () => context.pushNamed(shortcut.route),
              ),
          ],
        ),
      ),
      const _UpcomingSection(),
    ];
    const reports = [IncomeExpenseCard(), MostSpentCategoriesCard(), BudgetsVsActualsCard()];

    Widget scroll(EdgeInsets padding, List<Widget> children) => RefreshIndicator(
      color: context.accent,
      onRefresh: () => ref.read(automationControllerProvider.notifier).runNow(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding,
        children: spaced(children, AppSpacing.section),
      ),
    );

    // Wide: the greeting, shortcuts and upcoming on the left, the reports on
    // the right.
    return TwoPaneLayout(
      singleMaxWidth: ContentWidth.tab,
      single: (context) => scroll(AppSpacing.tabListPadding, [...overview, ...reports]),
      start: (context) => scroll(AppSpacing.pagePadding, overview),
      end: (context) => scroll(AppSpacing.pagePadding, reports),
    );
  }
}

class _UpcomingSection extends ConsumerWidget {
  const _UpcomingSection();

  /// Fits the 40px icon, two 14px lines and a 12px line inside the card's
  /// padding, with a little room to spare.
  static const double _height = 144.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingTransactionsProvider);
    final categories = {
      for (final category in ref.watch(categoriesProvider).value ?? const <Category>[]) category.id: category,
    };
    final now = DateTime.now();

    final Widget content = switch (upcoming) {
      AsyncData(value: final items) when items.isEmpty => const UpcomingEmptyView(),
      AsyncData(value: final List<UpcomingTransaction> items) => SizedBox(
        height: _height,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.listItem),
          itemBuilder: (context, index) {
            final item = items[index];
            return UpcomingCard(
              item: item,
              category: categories[item.categoryId],
              now: now,
              onTap: () => context.pushNamed('scheduled-transaction-details', pathParameters: {'id': item.id}),
            );
          },
        ),
      ),
      AsyncError() => RetryMessage(
        message: context.l10n.upcomingLoadFailed,
        onRetry: () => ref.invalidate(upcomingTransactionsProvider),
      ),
      _ => SizedBox(
        height: _height,
        child: Center(child: CircularProgressIndicator(color: context.accent)),
      ),
    };

    return AppSection(
      title: context.l10n.upcoming,
      trailing: AppTextButton(
        icon: Symbols.chevron_right_rounded,
        label: context.l10n.seeAll,
        onPressed: () => context.pushNamed('scheduled-transactions'),
      ),
      children: [content],
    );
  }
}
