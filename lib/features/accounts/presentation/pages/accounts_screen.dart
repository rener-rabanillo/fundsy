import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/placeholder_view.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';
import 'package:fundsy/core/widgets/two_pane_layout.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_list_card.dart';
import 'package:fundsy/features/accounts/presentation/widgets/net_worth_card.dart';
import 'package:fundsy/l10n/l10n.dart';

/// The Accounts tab body. The app bar and bottom navigation come from
/// `MainAppLayout`. The Net Worth card comes first, then "Add account", then
/// the accounts grouped into on-budget, excluded-from-budget and closed. On
/// wide screens the card stays in the left column and the rest scrolls in the
/// right one. The shell's FAB adds a transaction.
class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider);
    final netWorth = NetWorthCard(
      netWorth: ref.watch(netWorthProvider),
      onRetry: () => ref.invalidate(netWorthProvider),
    );
    final addAccount = Align(
      alignment: AlignmentDirectional.centerEnd,
      child: AppTextButton(
        icon: Symbols.add_circle_rounded,
        label: context.l10n.addAccount,
        onPressed: () => context.pushNamed('new-account'),
      ),
    );
    final List<Widget> list = accounts.when(
      loading: () => [
        Padding(
          padding: const EdgeInsets.only(top: 32.0),
          child: Center(child: CircularProgressIndicator(color: context.accent)),
        ),
      ],
      error: (error, _) => [
        RetryMessage(message: context.l10n.accountsLoadFailed, onRetry: () => ref.invalidate(accountsProvider)),
      ],
      data: (accounts) => _sections(context, accounts),
    );

    Widget scroll(EdgeInsets padding, List<Widget> children) => RefreshIndicator(
      color: context.accent,
      onRefresh: () {
        ref.invalidate(netWorthProvider);
        return ref.refresh(accountsProvider.future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding,
        children: spaced(children, AppSpacing.section),
      ),
    );

    // Wide: the Net Worth card stays on the left while "Add account" and the
    // accounts scroll on the right.
    return TwoPaneLayout(
      singleMaxWidth: ContentWidth.tab,
      single: (context) => scroll(AppSpacing.tabListPadding, [netWorth, addAccount, ...list]),
      start: (context) => scroll(AppSpacing.pagePadding, [netWorth]),
      end: (context) => scroll(AppSpacing.pagePadding, [addAccount, ...list]),
    );
  }

  List<Widget> _sections(BuildContext context, List<Account> accounts) {
    if (accounts.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.only(top: 32.0),
          child: PlaceholderView(
            icon: Symbols.wallet_rounded,
            title: context.l10n.noAccountsYet,
            message: context.l10n.noAccountsMessage,
          ),
        ),
      ];
    }
    final open = accounts.where((account) => !account.isClosed);
    final sections = [
      (context.l10n.onBudget, open.where((account) => account.isOnBudget).toList()),
      (context.l10n.excludedOnBudget, open.where((account) => !account.isOnBudget).toList()),
      (context.l10n.closedSection, accounts.where((account) => account.isClosed).toList()),
    ];
    return [
      for (final (title, items) in sections)
        if (items.isNotEmpty)
          Builder(
            builder: (context) => AppSection(
              title: title,
              children: [
                for (final account in items)
                  AccountListCard(
                    account: account,
                    onTap: () => context.pushNamed('account-details', pathParameters: {'id': account.id}),
                  ),
              ],
            ),
          ),
    ];
  }
}
