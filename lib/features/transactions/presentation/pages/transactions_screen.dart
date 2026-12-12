import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/placeholder_view.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:fundsy/features/transactions/presentation/widgets/transaction_filter_sheet.dart';
import 'package:fundsy/features/transactions/presentation/widgets/transaction_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/enum_labels.dart';

/// The Transactions tab body. The app bar and bottom navigation come from
/// `MainAppLayout`. Lists every account's transactions, transfers merged into
/// one row, grouped by period when sorted by date. The FAB adds a transaction.
class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(transactionEntriesProvider)
        .when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => Center(child: CircularProgressIndicator(color: context.accent)),
          error: (error, _) => _Error(onRetry: () => ref.invalidate(transactionEntriesProvider)),
          data: (entries) => RefreshIndicator(
            color: context.accent,
            onRefresh: () {
              ref
                ..invalidate(accountsProvider)
                ..invalidate(categoriesProvider);
              return ref.refresh(transactionEntriesProvider.future);
            },
            child: _EntryList(entries: entries),
          ),
        );
  }
}

class _EntryList extends ConsumerWidget {
  const _EntryList({required this.entries});

  final List<TransactionEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(transactionFilterProvider);
    final sort = ref.watch(transactionSortProvider);
    final accounts = {
      for (final account in ref.watch(accountsProvider).value ?? const <Account>[]) account.id: account,
    };
    final categories = {
      for (final category in ref.watch(categoriesProvider).value ?? const <Category>[]) category.id: category,
    };
    final now = DateTime.now();

    Widget tile(TransactionEntry entry) => TransactionEntryTile(
      entry: entry,
      accounts: accounts,
      categories: categories,
      onTap: () => context.pushNamed('transaction-details', pathParameters: {'id': entry.id}),
    );

    // Group consecutive entries into sections: by period when sorted by date,
    // otherwise one section named after the sort.
    final sections = <(String, List<TransactionEntry>)>[];
    if (sort.isByDate) {
      TransactionPeriod? current;
      for (final entry in entries) {
        final period = TransactionPeriod.of(entry.occurredAt, now: now);
        if (period != current) {
          current = period;
          sections.add((period.l10nLabel(context), []));
        }
        sections.last.$2.add(entry);
      }
    } else if (entries.isNotEmpty) {
      sections.add((sort.l10nLabel(context), entries));
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.tabListPadding,
      children: spaced([
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Toolbar(filter: filter, sort: sort),
            if (!filter.isEmpty) _ActiveFilters(filter: filter, accounts: accounts, categories: categories),
          ],
        ),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 32.0),
            child: filter.isEmpty
                ? PlaceholderView(
                    icon: Symbols.receipt_long_rounded,
                    title: context.l10n.noTransactionsYet,
                    message: context.l10n.noTransactionsYetBody,
                  )
                : Column(
                    children: [
                      PlaceholderView(
                        icon: Symbols.filter_alt_off_rounded,
                        title: context.l10n.noMatchingTransactions,
                        message: context.l10n.noMatchingTransactionsBody,
                      ),
                      TextButton(
                        onPressed: () => ref.read(transactionFilterProvider.notifier).clear(),
                        style: TextButton.styleFrom(
                          foregroundColor: context.accentForeground,
                          textStyle: context.textButtonStyle,
                        ),
                        child: Text(context.l10n.clearFilters),
                      ),
                    ],
                  ),
          ),
        for (final (title, items) in sections)
          AppSection(title: title, children: [for (final entry in items) tile(entry)]),
      ], AppSpacing.section),
    );
  }
}

/// Filter and Sort, right-aligned like the Accounts tab's "Add account".
class _Toolbar extends ConsumerWidget {
  const _Toolbar({required this.filter, required this.sort});

  final TransactionFilter filter;
  final TransactionSort sort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = filter.activeCount;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Tooltip(
          message: context.l10n.filterTransactions,
          child: AppTextButton(
            onPressed: () => showTransactionFilterSheet(context),
            icon: Symbols.filter_list_rounded,
            label: count == 0 ? context.l10n.filter : context.l10n.filterCount('$count'),
            highlighted: count > 0,
          ),
        ),
        const SizedBox(width: 4.0),
        PopupMenuButton<TransactionSort>(
          tooltip: context.l10n.sortTransactions,
          color: context.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
          initialValue: sort,
          onSelected: ref.read(transactionSortProvider.notifier).set,
          itemBuilder: (context) => [
            for (final option in TransactionSort.values)
              CheckedPopupMenuItem(value: option, checked: option == sort, child: Text(option.l10nLabel(context))),
          ],
          child: AppTextButtonLabel(icon: Symbols.sort_rounded, label: context.l10n.sort),
        ),
      ],
    );
  }
}

/// One removable chip per active filter, plus "Clear all".
class _ActiveFilters extends ConsumerWidget {
  const _ActiveFilters({required this.filter, required this.accounts, required this.categories});

  final TransactionFilter filter;
  final Map<String, Account> accounts;
  final Map<String, Category> categories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(transactionFilterProvider.notifier);
    final filter = this.filter;
    TransactionFilter without({bool type = false, bool account = false, bool category = false, bool dates = false}) =>
        TransactionFilter(
          type: type ? null : filter.type,
          accountId: account ? null : filter.accountId,
          categoryId: category ? null : filter.categoryId,
          startDate: dates ? null : filter.startDate,
          endDate: dates ? null : filter.endDate,
        );

    final chips = [
      if (filter.type case final type?) (type.l10nLabel(context), without(type: true)),
      if (filter.accountId case final id?) (accounts[id]?.name ?? context.l10n.accountLabel, without(account: true)),
      if (filter.categoryId case final id?)
        (categories[id]?.name ?? context.l10n.categoryLabel, without(category: true)),
      if (filter.startDate != null || filter.endDate != null)
        (formatDateRange(context, filter.startDate, filter.endDate), without(dates: true)),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.listItem),
      child: Wrap(
        spacing: 8.0,
        runSpacing: 8.0,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final (label, next) in chips)
            InputChip(
              label: Text(label),
              labelStyle: context.textStyles.bodySmall!.copyWith(
                fontWeight: FontWeight.w500,
                color: context.accentForeground,
              ),
              backgroundColor: context.accent.withValues(alpha: 0.1),
              side: BorderSide.none,
              shape: const StadiumBorder(),
              deleteIcon: Icon(Symbols.close_rounded, size: 16.0, color: context.accentForeground),
              deleteButtonTooltipMessage: context.l10n.removeFilter,
              onDeleted: () => controller.set(next),
              onPressed: () => showTransactionFilterSheet(context),
            ),
          TextButton(
            onPressed: controller.clear,
            style: TextButton.styleFrom(foregroundColor: context.accentForeground, textStyle: context.textButtonStyle),
            child: Text(context.l10n.clearAll),
          ),
        ],
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RetryMessage(message: context.l10n.yourTransactionsLoadFailed, onRetry: onRetry),
    );
  }
}
