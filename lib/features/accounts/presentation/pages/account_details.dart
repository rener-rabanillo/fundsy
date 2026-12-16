import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/widgets/amount_text.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/async_entity_scaffold.dart';
import 'package:fundsy/core/widgets/placeholder_view.dart';
import 'package:fundsy/core/widgets/square_action.dart';
import 'package:fundsy/core/widgets/track_bar.dart';
import 'package:fundsy/features/accounts/domain/entities/amortization.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_display.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_feedback.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/features/statement_import/presentation/widgets/statement_upload_sheet.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:fundsy/features/transactions/presentation/widgets/transaction_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/two_pane_layout.dart';

/// One account: its balance, actions and transactions. Loans add an
/// amortization tab.
class AccountDetails extends ConsumerWidget {
  const AccountDetails({super.key, required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncEntityScaffold(
      value: ref.watch(accountProvider(accountId)),
      title: context.l10n.accountLabel,
      notFoundMessage: context.l10n.errorAccountNotFound,
      builder: (account) => _AccountDetailsView(account: account),
    );
  }
}

class _AccountDetailsView extends ConsumerStatefulWidget {
  const _AccountDetailsView({required this.account});

  final Account account;

  @override
  ConsumerState<_AccountDetailsView> createState() => _AccountDetailsViewState();
}

class _AccountDetailsViewState extends ConsumerState<_AccountDetailsView> {
  bool _newestFirst = true;
  bool _busy = false;

  Account get _account => widget.account;

  Future<void> _toggleClosed() async {
    final closing = !_account.isClosed;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => CategoryDialog(
        title: closing ? context.l10n.closeAccount : context.l10n.reopenAccount,
        message: closing ? context.l10n.closeAccountBody : context.l10n.reopenAccountBody,
        actions: [
          CategoryDialogAction(label: context.l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
          CategoryDialogAction(
            label: closing ? context.l10n.close : context.l10n.reopen,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await (await ref.read(closeAccountProvider.future))(_account.id, closing);
      requestAutomationRun(ref);
      if (mounted) showCategorySnackBar(context, closing ? context.l10n.accountClosed : context.l10n.accountReopened);
    } catch (error) {
      if (mounted) showCategorySnackBar(context, accountErrorMessage(context, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => CategoryDialog(
        title: context.l10n.deleteAccountRecordTitle,
        message: context.l10n.deleteAccountRecordBody,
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
      await (await ref.read(deleteAccountProvider.future))(_account.id);
      requestAutomationRun(ref);
      if (!mounted) return;
      context.goNamed('accounts');
      showCategorySnackBar(context, context.l10n.accountDeleted);
    } on DependencyException catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      await showDialog<void>(
        context: context,
        builder: (context) => CategoryDialog(
          title: context.l10n.cantDeleteAccount,
          message: context.l10n.cantDeleteAccountBody(accountErrorMessage(context, error)),
          actions: [CategoryDialogAction(label: context.l10n.commonOk, onPressed: () => Navigator.of(context).pop())],
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showCategorySnackBar(context, accountErrorMessage(context, error));
    }
  }

  /// Uploads a statement, then opens the review screen for it.
  Future<void> _import() async {
    final uploaded = await showStatementUploadSheet(context, accountId: _account.id);
    if (uploaded && mounted) context.pushNamed('import-statement', pathParameters: {'id': _account.id});
  }

  @override
  Widget build(BuildContext context) {
    final account = _account;
    final header = _AccountHeader(
      account: account,
      busy: _busy,
      onAddTransaction: () => context.pushNamed('new-transaction', queryParameters: {'accountId': account.id}),
      onImport: _import,
      onEdit: () => context.pushNamed('edit-account', pathParameters: {'id': account.id}),
      onToggleClosed: _toggleClosed,
      onDelete: _delete,
    );
    final transactions = _TransactionList(
      accountId: account.id,
      newestFirst: _newestFirst,
      onSortChanged: (newestFirst) => setState(() => _newestFirst = newestFirst),
    );

    final appBar = AppBar(
      titleSpacing: 0.0,
      title: DetailAppBarTitle(
        icon: CategoryIcon(icon: account.icon, color: account.color),
        title: account.name,
        subtitle: account.isClosed ? context.l10n.closedSuffix(account.kindLabel(context)) : account.kindLabel(context),
      ),
    );

    Future<void> refresh() async {
      ref
        ..invalidate(accountProvider(account.id))
        ..invalidate(accountTransactionsProvider(account.id));
    }

    if (account is! LoanAccount) {
      // Wide: the balance and actions on the left, the transactions on the right.
      return Scaffold(
        appBar: appBar,
        body: TwoPaneScrollView(
          onRefresh: refresh,
          start: [SliverToBoxAdapter(child: header)],
          end: [transactions],
        ),
      );
    }

    final tabBar = TabBar(
      labelColor: context.accentForeground,
      unselectedLabelColor: context.muted,
      indicatorColor: context.accent,
      dividerColor: context.outline,
      labelStyle: context.textButtonStyle,
      unselectedLabelStyle: context.textStyles.bodyLarge,
      tabs: [
        Tab(text: context.l10n.tabTransactions),
        Tab(text: context.l10n.tabAmortization),
      ],
    );
    Widget tabViews() => TabBarView(
      children: [
        CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.section)),
            transactions,
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.page)),
          ],
        ),
        _AmortizationList(accountId: account.id),
      ],
    );

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: appBar,
        // Wide: the balance and actions on the left, the Transactions /
        // Amortization tabs on the right.
        body: TwoPaneLayout(
          single: (context) => NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverToBoxAdapter(child: header),
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabBarDelegate(tabBar, Theme.of(context).scaffoldBackgroundColor),
              ),
            ],
            body: tabViews(),
          ),
          start: (context) => CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: header),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.page)),
            ],
          ),
          end: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.page, AppSpacing.page, 0.0),
                child: tabBar,
              ),
              Expanded(child: tabViews()),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  const _TabBarDelegate(this.tabBar, this.background);

  final TabBar tabBar;
  final Color background;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return ColoredBox(color: background, child: tabBar);
  }

  @override
  bool shouldRebuild(_TabBarDelegate oldDelegate) =>
      tabBar != oldDelegate.tabBar || background != oldDelegate.background;
}

/// The balance, the credit usage bar and the four action buttons.
class _AccountHeader extends StatelessWidget {
  const _AccountHeader({
    required this.account,
    required this.busy,
    required this.onAddTransaction,
    required this.onImport,
    required this.onEdit,
    required this.onToggleClosed,
    required this.onDelete,
  });

  final Account account;
  final bool busy;
  final VoidCallback onAddTransaction;
  final VoidCallback onImport;
  final VoidCallback onEdit;
  final VoidCallback onToggleClosed;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final account = this.account;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.page, AppSpacing.page, 0.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroFigure(
            label: account.balanceLabel(context),
            value: AmountText(
              amount: account.balance,
              style: context.textStyles.headlineLarge!.copyWith(
                fontWeight: FontWeight.w700,
                color: account.balanceColor(context, context.colors.onSurface),
              ),
              alignment: Alignment.center,
            ),
          ),
          if (account case CreditAccount credit) ...[
            const SizedBox(height: AppSpacing.section),
            TrackBar(fraction: credit.creditTrack.fraction, color: credit.creditTrack.color),
            const SizedBox(height: 4.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: CardLabel(credit.usedLabel(context))),
                const SizedBox(width: AppSpacing.cardIconGap),
                Flexible(child: CardLabel(credit.remainingLabel(context), textAlign: TextAlign.end)),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.section),
          SquareActionBar(
            actions: [
              SquareActionButton(
                icon: Symbols.add_rounded,
                label: context.l10n.commonAdd,
                tooltip: context.l10n.addTransaction,
                onPressed: busy || account.isClosed ? null : onAddTransaction,
              ),
              SquareActionButton(
                icon: Symbols.upload_file_rounded,
                label: context.l10n.importLabel,
                tooltip: context.l10n.importTooltip,
                onPressed: busy || account.isClosed ? null : onImport,
              ),
              SquareActionButton(
                icon: Symbols.edit_rounded,
                label: context.l10n.commonEdit,
                tooltip: context.l10n.editAccount,
                onPressed: busy ? null : onEdit,
              ),
              _MoreAction(
                enabled: !busy,
                isClosed: account.isClosed,
                onToggleClosed: onToggleClosed,
                onDelete: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _MoreChoice { toggleClosed, delete }

class _MoreAction extends StatelessWidget {
  const _MoreAction({
    required this.enabled,
    required this.isClosed,
    required this.onToggleClosed,
    required this.onDelete,
  });

  final bool enabled;
  final bool isClosed;
  final VoidCallback onToggleClosed;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_MoreChoice>(
      enabled: enabled,
      tooltip: context.l10n.moreActions,
      color: context.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      onSelected: (choice) => switch (choice) {
        _MoreChoice.toggleClosed => onToggleClosed(),
        _MoreChoice.delete => onDelete(),
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _MoreChoice.toggleClosed,
          child: _MenuRow(
            icon: isClosed ? Symbols.lock_open_rounded : Symbols.lock_rounded,
            label: isClosed ? context.l10n.reopenAccount : context.l10n.closeAccount,
            color: context.colors.onSurface,
          ),
        ),
        PopupMenuItem(
          value: _MoreChoice.delete,
          child: _MenuRow(
            icon: Symbols.delete_rounded,
            label: context.l10n.deleteAccountRecordTitle,
            color: context.colors.error,
          ),
        ),
      ],
      child: SquareActionBody(icon: Symbols.more_horiz_rounded, label: context.l10n.more, enabled: enabled),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 12.0),
        Text(label, style: context.bodyText.copyWith(color: color)),
      ],
    );
  }
}

/// The account's transactions as a sliver, with a heading and a sort menu.
class _TransactionList extends ConsumerWidget {
  const _TransactionList({required this.accountId, required this.newestFirst, required this.onSortChanged});

  final String accountId;
  final bool newestFirst;
  final ValueChanged<bool> onSortChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(accountTransactionsProvider(accountId));
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final categoryById = {for (final category in categories) category.id: category};

    final heading = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.section,
        AppSpacing.page,
        AppSpacing.sectionTitleGap,
      ),
      child: SectionTitle(
        context.l10n.tabTransactions,
        trailing: PopupMenuButton<bool>(
          tooltip: context.l10n.sortTransactions,
          color: context.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
          initialValue: newestFirst,
          onSelected: onSortChanged,
          itemBuilder: (context) => [
            CheckedPopupMenuItem(value: false, checked: !newestFirst, child: Text(context.l10n.ascending)),
            CheckedPopupMenuItem(value: true, checked: newestFirst, child: Text(context.l10n.descending)),
          ],
          child: AppTextButtonLabel(icon: Symbols.sort_rounded, label: context.l10n.sort),
        ),
      ),
    );

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: heading),
        ...transactions.when(
          loading: () => [
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
          error: (error, _) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Text(context.l10n.transactionsLoadFailed, style: context.bodyText.copyWith(color: context.muted)),
                    TextButton(
                      onPressed: () => ref.invalidate(accountTransactionsProvider(accountId)),
                      style: TextButton.styleFrom(
                        foregroundColor: context.accentForeground,
                        textStyle: context.textButtonStyle,
                      ),
                      child: Text(context.l10n.commonTryAgain),
                    ),
                  ],
                ),
              ),
            ),
          ],
          data: (items) {
            if (items.isEmpty) {
              return [
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 240.0,
                    child: PlaceholderView(
                      icon: Symbols.receipt_long_rounded,
                      title: context.l10n.noTransactionsYet,
                      message: context.l10n.accountTransactionsEmpty,
                    ),
                  ),
                ),
              ];
            }
            final sorted = [...items]
              ..sort(
                (a, b) => newestFirst ? b.occurredAt.compareTo(a.occurredAt) : a.occurredAt.compareTo(b.occurredAt),
              );
            return [
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                sliver: SliverList.separated(
                  itemCount: sorted.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.listItem),
                  itemBuilder: (context, index) {
                    final transaction = sorted[index];
                    return _TransactionTile(transaction: transaction, category: categoryById[transaction.categoryId]);
                  },
                ),
              ),
            ];
          },
        ),
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.transaction, required this.category});

  final Transaction transaction;
  final Category? category;

  @override
  Widget build(BuildContext context) {
    final category = this.category;
    final signed = transaction.signedAmount;
    final title = transaction.description.trim().isNotEmpty
        ? transaction.description
        : category?.name ??
              switch (transaction.kind) {
                TransactionKind.openingBalance => context.l10n.startingBalance,
                TransactionKind.transfer => context.l10n.transactionTypeTransfer,
                TransactionKind.standard => context.l10n.transactionWord,
              };
    final label =
        category?.name ??
        switch (transaction.kind) {
          TransactionKind.openingBalance => context.l10n.startingBalance,
          TransactionKind.transfer => context.l10n.transactionTypeTransfer,
          TransactionKind.standard => context.l10n.transactionWord,
        };

    return ListItemCard(
      onTap: () => context.pushNamed('transaction-details', pathParameters: {'id': transaction.id}),
      leading: category != null
          ? CategoryIcon(icon: category.icon, color: category.color)
          : TintedIcon(
              icon: switch (transaction.kind) {
                TransactionKind.openingBalance => Symbols.flag_rounded,
                TransactionKind.transfer => Symbols.swap_horiz_rounded,
                TransactionKind.standard => Symbols.receipt_rounded,
              },
            ),
      title: title,
      label: label,
      trailing: ListItemTrailing(
        top: AmountText(
          amount: signed.isNegative ? -signed : signed,
          prefix: signed.isNegative ? '-' : '+',
          alignment: AlignmentDirectional.centerEnd,
          style: context.cardTitleStyle.copyWith(color: context.signedAmountColor(isDebit: signed.isNegative)),
        ),
        bottom: Text(formatEntryDate(transaction.occurredAt), maxLines: 1, style: context.cardLabelStyle),
      ),
    );
  }
}

/// The loan's payment schedule, each period with its paid progress.
class _AmortizationList extends ConsumerWidget {
  const _AmortizationList({required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(loanAmortizationProvider(accountId));
    return schedule.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.scheduleLoadFailed, style: context.bodyText.copyWith(color: context.muted)),
            TextButton(
              onPressed: () => ref.invalidate(loanAmortizationProvider(accountId)),
              style: TextButton.styleFrom(
                foregroundColor: context.accentForeground,
                textStyle: context.textButtonStyle,
              ),
              child: Text(context.l10n.commonTryAgain),
            ),
          ],
        ),
      ),
      data: (schedule) {
        if (schedule == null || schedule.payments.isEmpty) {
          return PlaceholderView(icon: Symbols.event_note_rounded, title: context.l10n.noPaymentSchedule);
        }
        return _AmortizationBody(schedule: schedule);
      },
    );
  }
}

class _AmortizationBody extends StatelessWidget {
  const _AmortizationBody({required this.schedule});

  final AmortizationSchedule schedule;

  @override
  Widget build(BuildContext context) {
    final payments = schedule.payments;
    final paidCount = payments.where((payment) => payment.isPaid).length;

    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        AppSection(
          title: context.l10n.payments,
          children: [
            Text(
              context.l10n.paymentsProgress('$paidCount', '${payments.length}', '${schedule.totalPaid}'),
              style: context.bodyText.copyWith(color: context.muted),
            ),
            for (final payment in payments) _PaymentTile(payment: payment),
          ],
        ),
      ],
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({required this.payment});

  final AmortizationPayment payment;

  @override
  Widget build(BuildContext context) {
    return ListItemCard(
      leading: TintedIcon(
        icon: payment.isPaid ? Symbols.check_circle_rounded : Symbols.event_rounded,
        fill: payment.isPaid ? 1.0 : 0.0,
        color: payment.isPaid ? TrackColors.remaining : null,
      ),
      title: DateFormat.yMMMd().format(payment.dueDate),
      label: payment.isPaid
          ? context.l10n.paymentNumberPaid('${payment.number}')
          : context.l10n.paymentNumber('${payment.number}'),
      trailing: AmountText(
        amount: payment.amount,
        alignment: AlignmentDirectional.centerEnd,
        style: context.cardTitleStyle,
      ),
      footer: TrackBar(fraction: payment.progress),
    );
  }
}
