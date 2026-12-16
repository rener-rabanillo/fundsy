import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/widgets/amount_text.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/square_action.dart';
import 'package:fundsy/core/widgets/async_entity_scaffold.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:fundsy/features/transactions/presentation/widgets/transaction_feedback.dart';
import 'package:fundsy/features/transactions/presentation/widgets/transaction_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// One transaction as a digital receipt, with Edit and Delete below. Opening
/// either leg of a transfer shows the whole transfer.
class TransactionDetails extends ConsumerWidget {
  const TransactionDetails({super.key, required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncEntityScaffold<TransactionEntry>(
      value: ref.watch(transactionEntryProvider(transactionId)),
      title: context.l10n.transaction,
      notFoundMessage: context.l10n.errorTransactionNotFound,
      builder: (entry) => _DetailsView(transactionId: transactionId, entry: entry),
    );
  }
}

class _DetailsView extends ConsumerStatefulWidget {
  const _DetailsView({required this.transactionId, required this.entry});

  final String transactionId;
  final TransactionEntry entry;

  @override
  ConsumerState<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends ConsumerState<_DetailsView> {
  bool _busy = false;

  Future<void> _delete() async {
    final entry = widget.entry;
    final isTransfer = entry is TransferEntry;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => CategoryDialog(
        title: isTransfer ? context.l10n.deleteTransfer : context.l10n.deleteTransaction,
        message: isTransfer ? context.l10n.deleteTransferBody : context.l10n.deleteTransactionBody,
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
      switch (entry) {
        case SingleEntry(:final transaction):
          await (await ref.read(deleteTransactionProvider.future))(transaction.id);
        case TransferEntry(:final transfer):
          await (await ref.read(deleteTransferProvider.future))(transfer.id);
      }
      requestAutomationRun(ref);
      if (!mounted) return;
      context.pop();
      showCategorySnackBar(context, isTransfer ? context.l10n.transferDeleted : context.l10n.transactionDeleted);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showCategorySnackBar(context, transactionErrorMessage(context, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final accounts = {
      for (final account in ref.watch(accountsProvider).value ?? const <Account>[]) account.id: account,
    };
    final categories = {
      for (final category in ref.watch(categoriesProvider).value ?? const <Category>[]) category.id: category,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(entry is TransferEntry ? context.l10n.transactionTypeTransfer : context.l10n.transaction),
      ),
      body: ResponsiveCenter(
        child: RefreshIndicator(
          color: context.accent,
          onRefresh: () => ref.refresh(transactionEntryProvider(widget.transactionId).future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.pagePadding,
            children: [
              _Receipt(entry: entry, accounts: accounts, categories: categories),
              const SizedBox(height: AppSpacing.section),
              SquareActionBar(
                actions: [
                  SquareActionButton(
                    icon: Symbols.edit_rounded,
                    label: context.l10n.commonEdit,
                    tooltip: entry is TransferEntry ? context.l10n.editTransfer : context.l10n.editTransaction,
                    onPressed: _busy
                        ? null
                        : () => context.pushNamed('edit-transaction', pathParameters: {'id': widget.transactionId}),
                  ),
                  SquareActionButton(
                    icon: Symbols.delete_rounded,
                    label: context.l10n.commonDelete,
                    tooltip: entry is TransferEntry ? context.l10n.deleteTransfer : context.l10n.deleteTransaction,
                    isDestructive: true,
                    onPressed: _busy ? null : _delete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The receipt card: icon, type and signed amount on top, then the details
/// between dashed rules, and a zigzag bottom edge.
class _Receipt extends StatelessWidget {
  const _Receipt({required this.entry, required this.accounts, required this.categories});

  final TransactionEntry entry;
  final Map<String, Account> accounts;
  final Map<String, Category> categories;

  @override
  Widget build(BuildContext context) {
    final entry = this.entry;
    final category = categories[entry.categoryId];
    final amountStyle = context.textStyles.headlineLarge!.copyWith(
      fontWeight: FontWeight.w700,
      color: amountColor(context, entry),
    );
    final automation = switch (entry) {
      SingleEntry(:final transaction) => transaction.automation,
      TransferEntry() => null,
    };

    Widget accountRow(String label, String id) {
      final account = accounts[id];
      return _ReceiptRow(
        label: label,
        value: account?.name ?? context.l10n.unknownAccount,
        leading: account == null ? null : CategoryIcon(icon: account.icon, color: account.color, size: 24.0),
      );
    }

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: context.card,
        shape: const _ReceiptBorder(),
        shadows: [BoxShadow(color: context.colors.shadow.withValues(alpha: 0.1), blurRadius: 20.0)],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.card,
          AppSpacing.card,
          AppSpacing.card,
          AppSpacing.card + _ReceiptBorder.toothHeight,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: EntryIcon(entry: entry, category: category),
            ),
            const SizedBox(height: AppSpacing.cardIconGap),
            HeroFigure(
              label: entry.typeLabel(context),
              value: AmountText(
                amount: entry.amount,
                prefix: entry.sign,
                style: amountStyle,
                alignment: Alignment.center,
              ),
            ),
            const SizedBox(height: AppSpacing.card),
            const _DashedRule(),
            const SizedBox(height: 8.0),
            ...switch (entry) {
              TransferEntry(:final transfer) => [
                accountRow(context.l10n.fromLabel, transfer.sourceAccountId),
                accountRow(context.l10n.toLabel, transfer.destinationAccountId),
              ],
              SingleEntry(:final transaction) => [accountRow(context.l10n.accountLabel, transaction.accountId)],
            },
            _ReceiptRow(label: context.l10n.dateLabel, value: DateFormat.yMMMMd().format(entry.occurredAt)),
            _ReceiptRow(label: context.l10n.timeLabel, value: DateFormat.jm().format(entry.occurredAt)),
            if (entry.description.trim().isNotEmpty)
              _ReceiptRow(label: context.l10n.descriptionLabel, value: entry.description),
            if (category != null)
              _ReceiptRow(
                label: context.l10n.categoryLabel,
                value: category.name,
                leading: CategoryIcon(icon: category.icon, color: category.color, size: 24.0),
              ),
            if (automation != null)
              _ReceiptRow(
                label: context.l10n.recordedBy,
                value: switch (automation.type) {
                  AutomationType.earnedInterest => context.l10n.earnedInterest,
                  AutomationType.scheduledTransaction => context.l10n.scheduledTransaction,
                },
              ),
            if (entry.note case final note? when note.trim().isNotEmpty) ...[
              const SizedBox(height: 8.0),
              const _DashedRule(),
              const SizedBox(height: 16.0),
              Text(context.l10n.note, style: context.cardLabelStyle),
              Text(note, style: context.cardTitleStyle),
              const SizedBox(height: 8.0),
            ],
            const SizedBox(height: 8.0),
            const _DashedRule(),
            const SizedBox(height: 16.0),
            Text(
              context.l10n.reference(_reference(entry.id)),
              textAlign: TextAlign.center,
              style: context.cardLabelStyle.copyWith(letterSpacing: 1.0),
            ),
          ],
        ),
      ),
    );
  }

  /// The random tail of the UUID, so references don't look alike (the head of
  /// a UUID v7 is a timestamp).
  static String _reference(String id) {
    final hex = id.replaceAll('-', '').toUpperCase();
    return hex.substring(hex.length - 10);
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value, this.leading});

  final String label;
  final String value;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104.0,
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.cardLabelStyle),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 8.0)],
                Flexible(
                  child: Text(value, textAlign: TextAlign.end, style: context.cardTitleStyle),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedRule extends StatelessWidget {
  const _DashedRule();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dash = 6.0;
        const space = 4.0;
        final count = (constraints.maxWidth / (dash + space)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < count; i++)
              SizedBox(
                width: dash,
                height: 1.0,
                child: ColoredBox(color: context.outline),
              ),
          ],
        );
      },
    );
  }
}

/// Rounded top corners (the app's 24px card radius) and a zigzag bottom
/// edge, like a torn-off receipt.
class _ReceiptBorder extends ShapeBorder {
  const _ReceiptBorder();

  static const double radius = 24.0;
  static const double toothHeight = 8.0;
  static const double toothWidth = 16.0;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final path = Path()
      ..moveTo(rect.left, rect.top + radius)
      ..arcToPoint(Offset(rect.left + radius, rect.top), radius: const Radius.circular(radius))
      ..lineTo(rect.right - radius, rect.top)
      ..arcToPoint(Offset(rect.right, rect.top + radius), radius: const Radius.circular(radius))
      ..lineTo(rect.right, rect.bottom);

    // Teeth along the bottom, evenly spread over the width.
    final teeth = (rect.width / toothWidth).floor().clamp(1, 1000);
    final width = rect.width / teeth;
    for (var i = teeth; i > 0; i--) {
      final x = rect.left + i * width;
      path
        ..lineTo(x - width / 2, rect.bottom - toothHeight)
        ..lineTo(x - width, rect.bottom);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}
