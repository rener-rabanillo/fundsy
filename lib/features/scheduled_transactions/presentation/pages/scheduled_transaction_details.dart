import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/widgets/amount_text.dart';
import 'package:fundsy/core/widgets/app_card.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/async_entity_scaffold.dart';
import 'package:fundsy/core/widgets/square_action.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/upcoming_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/providers/scheduled_transaction_providers.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/widgets/time_left.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/widgets/upcoming_widgets.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/presentation/pages/transaction_form.dart';
import 'package:fundsy/features/transactions/presentation/widgets/transaction_feedback.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/enum_labels.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// `/scheduled-transactions/:id`, laid out like an invoice: a header with the
/// reference number and status, the parties and dates, a table of line items
/// and the total due. The ID is a schedule's or (for earned interest) an
/// account's.
///
/// A schedule can be edited or deleted; earned interest only edited, on its
/// account (`/accounts/:id/edit`).
class ScheduledTransactionDetails extends ConsumerWidget {
  const ScheduledTransactionDetails({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncEntityScaffold<UpcomingTransaction>(
      value: ref.watch(upcomingTransactionProvider(id)),
      title: context.l10n.scheduledTransaction,
      notFoundMessage: context.l10n.scheduledFinishedOrMissing,
      builder: (item) => _InvoiceView(item: item),
    );
  }
}

class _InvoiceView extends ConsumerStatefulWidget {
  const _InvoiceView({required this.item});

  final UpcomingTransaction item;

  @override
  ConsumerState<_InvoiceView> createState() => _InvoiceViewState();
}

class _InvoiceViewState extends ConsumerState<_InvoiceView> {
  bool _busy = false;

  Future<void> _delete(ScheduledTransaction schedule) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => CategoryDialog(
        title: context.l10n.deleteScheduledTransaction,
        message: context.l10n.deleteScheduledBody,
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
      await (await ref.read(deleteScheduledTransactionProvider.future))(schedule.id);
      requestAutomationRun(ref);
      if (mounted) context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showCategorySnackBar(context, transactionErrorMessage(context, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final accounts = {
      for (final account in ref.watch(accountsProvider).value ?? const <Account>[]) account.id: account,
    };
    final categories = {
      for (final category in ref.watch(categoriesProvider).value ?? const <Category>[]) category.id: category,
    };
    final category = categories[item.categoryId];

    final actions = switch (item) {
      UpcomingInterest(:final account) => [
        SquareActionButton(
          icon: Symbols.edit_rounded,
          label: context.l10n.commonEdit,
          tooltip: context.l10n.editEarnedInterestOn(account.name),
          onPressed: () => context.pushNamed('edit-account', pathParameters: {'id': account.id}),
        ),
      ],
      UpcomingScheduled(:final schedule) => [
        SquareActionButton(
          icon: Symbols.edit_rounded,
          label: context.l10n.commonEdit,
          tooltip: context.l10n.editScheduledTransaction,
          onPressed: _busy
              ? null
              : () => context.pushNamed('edit-scheduled-transaction', pathParameters: {'id': schedule.id}),
        ),
        SquareActionButton(
          icon: Symbols.delete_rounded,
          label: context.l10n.commonDelete,
          tooltip: context.l10n.deleteScheduledTransaction,
          isDestructive: true,
          onPressed: _busy ? null : () => _delete(schedule),
        ),
      ],
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(item is UpcomingInterest ? context.l10n.earnedInterest : context.l10n.scheduledTransaction),
      ),
      body: ResponsiveCenter(
        child: ListView(
          padding: AppSpacing.pagePadding,
          children: [
            _Invoice(item: item, category: category, accounts: accounts),
            const SizedBox(height: AppSpacing.section),
            SquareActionBar(actions: actions),
          ],
        ),
      ),
    );
  }
}

/// The invoice card.
class _Invoice extends StatelessWidget {
  const _Invoice({required this.item, required this.category, required this.accounts});

  final UpcomingTransaction item;
  final Category? category;
  final Map<String, Account> accounts;

  @override
  Widget build(BuildContext context) {
    final item = this.item;
    final l10n = context.l10n;
    String accountName(String? id) => id == null ? '—' : (accounts[id]?.name ?? l10n.unknownAccount);
    final date = DateFormat.yMMMd();
    final time = DateFormat.jm();
    final reference = '#${item.id.replaceAll('-', '').substring(0, 8).toUpperCase()}';
    final status = switch (item) {
      UpcomingScheduled(:final schedule) =>
        schedule.isRecurring ? l10n.repeatsCycle(item.cycleLabel(context).toLowerCase()) : l10n.oneTime,
      UpcomingInterest() => l10n.paidCycle(item.cycleLabel(context).toLowerCase()),
    };

    // Parties and dates, two per row.
    final List<(String, String)> details = switch (item) {
      UpcomingScheduled(:final schedule) => [
        (
          schedule.type == TransactionType.inflow ? l10n.fromLabel : l10n.paidFrom,
          schedule.type == TransactionType.inflow ? (category?.name ?? '—') : accountName(schedule.sourceAccountId),
        ),
        (
          schedule.type == TransactionType.outflow ? l10n.paidTo : l10n.toLabel,
          schedule.type == TransactionType.outflow
              ? (category?.name ?? '—')
              : accountName(schedule.destinationAccountId),
        ),
        (l10n.dueDate, date.format(item.dueAt)),
        (l10n.postsAt, time.format(item.dueAt)),
        (l10n.firstDate, date.format(schedule.startAt)),
        (
          l10n.ends,
          schedule.isRecurring ? (schedule.endDate == null ? l10n.never : date.format(schedule.endDate!)) : '—',
        ),
      ],
      UpcomingInterest(:final account, :final interest, :final payout) => [
        (l10n.paidBy, category?.name ?? l10n.interest),
        (l10n.paidTo, account.name),
        (
          l10n.period,
          '${date.format(payout.periodStart)} – ${date.format(DateTime(payout.periodEnd.year, payout.periodEnd.month, payout.periodEnd.day - 1))}',
        ),
        (l10n.dueDate, date.format(item.dueAt)),
        (l10n.rate, l10n.ratePerYear(_percent(interest.annualInterestRate))),
        (l10n.dayCount, interest.dayCountConvention.l10nLabel(context)),
      ],
    };

    // Line items.
    final List<(String, String?, Money, String)> lines = switch (item) {
      UpcomingScheduled(:final schedule) => [(schedule.description, schedule.note, schedule.amount, item.sign)],
      UpcomingInterest(:final interest, :final payout) => [
        (l10n.grossInterest, l10n.estimatedFromBalance, payout.gross, ''),
        (l10n.withholdingTax, '${_percent(interest.withholdingTax)}%', payout.withholdingTax, '-'),
      ],
    };

    final divider = Divider(height: 32.0, color: context.outline);

    return AppCard(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: the kind of document and its reference, with the status.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UpcomingIcon(item: item, category: category),
              const SizedBox(width: AppSpacing.cardIconGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item is UpcomingInterest ? context.l10n.interestStatement : context.l10n.scheduledTransactionCaps,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.sectionTitleStyle,
                    ),
                    CardLabel(reference),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.cardIconGap),
              _StatusChip(label: status),
            ],
          ),
          divider,
          for (var index = 0; index < details.length; index += 2) ...[
            if (index > 0) const SizedBox(height: 16.0),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _Field(label: details[index].$1, value: details[index].$2),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: index + 1 < details.length
                      ? _Field(label: details[index + 1].$1, value: details[index + 1].$2, end: true)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ],
          divider,
          // Line items table.
          Row(
            children: [
              Expanded(child: CardLabel(context.l10n.descriptionCaps, color: context.muted)),
              CardLabel(context.l10n.amountCaps, color: context.muted),
            ],
          ),
          const SizedBox(height: 8.0),
          for (final (title, note, amount, sign) in lines) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CardTitle(title),
                      if (note != null && note.trim().isNotEmpty) CardLabel(note, maxLines: 3),
                    ],
                  ),
                ),
                const SizedBox(width: 16.0),
                AmountText(
                  amount: amount,
                  prefix: sign,
                  alignment: AlignmentDirectional.centerEnd,
                  style: context.cardTitleStyle.copyWith(
                    color: switch (sign) {
                      '+' => context.creditColor,
                      '-' => context.debitColor,
                      _ => context.transferColor,
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),
          ],
          Divider(height: 20.0, color: context.outline),
          // Total due.
          Row(
            children: [
              Expanded(
                child: Text(
                  item is UpcomingInterest ? context.l10n.netInterest : context.l10n.total,
                  style: context.textStyles.bodyLarge!.copyWith(
                    fontWeight: FontWeight.w700,
                    color: context.colors.onSurface,
                  ),
                ),
              ),
              AmountText(
                amount: item.amount,
                prefix: item.sign,
                alignment: AlignmentDirectional.centerEnd,
                style: context.textStyles.titleLarge!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: upcomingAmountColor(context, item),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Symbols.schedule_rounded, size: 18.0, color: context.muted),
              const SizedBox(width: 8.0),
              Expanded(child: Text(_footnote(context.l10n, item), style: context.cardLabelStyle)),
            ],
          ),
        ],
      ),
    );
  }

  static String _footnote(AppLocalizations l10n, UpcomingTransaction item) {
    final until = formatTimeUntil(l10n, item.dueAt, now: DateTime.now());
    final when = until == null ? l10n.shortly : l10n.inTime(until);
    return item is UpcomingInterest ? l10n.creditedAutomatically(when) : l10n.recordedAutomatically(when);
  }

  static String _percent(Fixed value) {
    final text = value.toString();
    return text.contains('.') ? text.replaceFirst(RegExp(r'\.?0+$'), '') : text;
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value, this.end = false});

  final String label;
  final String value;
  final bool end;

  @override
  Widget build(BuildContext context) {
    final align = end ? TextAlign.end : TextAlign.start;
    return Column(
      crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        CardLabel(label, textAlign: align),
        CardTitle(value, textAlign: align),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 120.0),
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: context.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.cardLabelStyle.copyWith(color: context.accentForeground, fontWeight: FontWeight.w500),
      ),
    );
  }
}

/// The edit route: loads the schedule, then shows the transaction form in
/// schedule mode.
class EditScheduledTransactionLoader extends ConsumerWidget {
  const EditScheduledTransactionLoader({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncEntityScaffold<ScheduledTransaction>(
      value: ref.watch(scheduledTransactionProvider(id)),
      title: context.l10n.editScheduledTransaction,
      notFoundMessage: context.l10n.scheduledMissing,
      builder: TransactionForm.schedule,
    );
  }
}
