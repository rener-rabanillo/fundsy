import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/placeholder_view.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/upcoming_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/providers/scheduled_transaction_providers.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/widgets/upcoming_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// `/scheduled-transactions`: everything that will post by itself, soonest
/// first (scheduled and repeating transactions, and earned interest).
class ScheduledTransactionsScreen extends ConsumerWidget {
  const ScheduledTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingTransactionsProvider);
    final accounts = {
      for (final account in ref.watch(accountsProvider).value ?? const <Account>[]) account.id: account,
    };
    final categories = {
      for (final category in ref.watch(categoriesProvider).value ?? const <Category>[]) category.id: category,
    };

    String subtitle(UpcomingTransaction item) => switch (item) {
      UpcomingScheduled(:final schedule) => [
        item.cycleLabel(context),
        accounts[schedule.primaryAccountId]?.name ?? context.l10n.unknownAccount,
      ].join(' · '),
      UpcomingInterest() => context.l10n.estimatedCycle(item.cycleLabel(context)),
    };

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.scheduledTransactions)),
      body: ResponsiveCenter(
        child: RefreshIndicator(
          color: context.accent,
          onRefresh: () => ref.read(automationControllerProvider.notifier).runNow(),
          child: switch (upcoming) {
            AsyncData(value: final items) when items.isEmpty => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: AppSpacing.pagePadding,
              children: const [UpcomingEmptyView()],
            ),
            AsyncData(value: final items) => ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: AppSpacing.pagePadding,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.listItem),
              itemBuilder: (context, index) {
                final item = items[index];
                return UpcomingTile(
                  item: item,
                  category: categories[item.categoryId],
                  subtitle: subtitle(item),
                  onTap: () => context.pushNamed('scheduled-transaction-details', pathParameters: {'id': item.id}),
                );
              },
            ),
            AsyncError() => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: AppSpacing.pagePadding,
              children: [
                RetryMessage(
                  message: context.l10n.scheduledLoadFailed,
                  onRetry: () => ref.invalidate(upcomingTransactionsProvider),
                ),
              ],
            ),
            _ => Center(child: CircularProgressIndicator(color: context.accent)),
          },
        ),
      ),
    );
  }
}

/// Shown when nothing is scheduled: the same empty state as the other lists
/// (icon, title, description).
class UpcomingEmptyView extends StatelessWidget {
  const UpcomingEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderView(
      icon: Symbols.event_upcoming_rounded,
      title: context.l10n.nothingScheduled,
      message: context.l10n.nothingScheduledBody,
    );
  }
}
