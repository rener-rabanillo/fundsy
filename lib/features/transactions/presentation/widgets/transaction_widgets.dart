import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/amount_text.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_form_fields.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/l10n/enum_labels.dart';
import 'package:fundsy/l10n/l10n.dart';

/// How entries are labelled, shared by the list tile and the receipt.
extension TransactionEntryDisplay on TransactionEntry {
  bool get isOpeningBalance => switch (this) {
    SingleEntry(transaction: Transaction(kind: TransactionKind.openingBalance)) => true,
    _ => false,
  };

  /// e.g. "Outflow", "Transfer", "Starting balance".
  String typeLabel(BuildContext context) => isOpeningBalance ? context.l10n.startingBalance : type.l10nLabel(context);

  /// `+` for inflows, `-` for outflows, nothing for transfers (which move
  /// money between the user's own accounts).
  String get sign => switch (type) {
    TransactionType.inflow => '+',
    TransactionType.outflow => '-',
    TransactionType.transfer => '',
  };

  /// The list title: the description, or a fallback when it's blank.
  String titleWith(BuildContext context, Category? category) {
    if (this is TransferEntry) return context.l10n.transactionTypeTransfer;
    if (description.trim().isNotEmpty) return description;
    return category?.name ?? typeLabel(context);
  }
}

/// Credited amounts (inflows) are green, debited ones (outflows) red, and a
/// transfer, shown as one amount, the primary color.
Color amountColor(BuildContext context, TransactionEntry entry) => switch (entry.type) {
  TransactionType.inflow => context.creditColor,
  TransactionType.outflow => context.debitColor,
  TransactionType.transfer => context.transferColor,
};

/// e.g. "Dec 9 · 3:45 PM", with the year when it isn't this year.
String formatEntryDate(DateTime date, {DateTime? now}) {
  final sameYear = date.year == (now ?? DateTime.now()).year;
  return '${(sameYear ? DateFormat.MMMd() : DateFormat.yMMMd()).format(date)} · ${DateFormat.jm().format(date)}';
}

/// e.g. "Dec 1 – Dec 9, 2026", "From Dec 1, 2026", "Until Dec 9, 2026".
String formatDateRange(BuildContext context, DateTime? start, DateTime? end) {
  final format = DateFormat.yMMMd();
  if (start != null && end != null) {
    if (start.year == end.year) return '${DateFormat.MMMd().format(start)} – ${format.format(end)}';
    return '${format.format(start)} – ${format.format(end)}';
  }
  if (start != null) return context.l10n.dateRangeFrom(format.format(start));
  if (end != null) return context.l10n.dateRangeUntil(format.format(end));
  return '';
}

/// The category's icon, or a type icon on an accent tint when there's no
/// category (transfers, starting balances).
class EntryIcon extends StatelessWidget {
  const EntryIcon({super.key, required this.entry, required this.category, this.size = 40.0});

  final TransactionEntry entry;
  final Category? category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final category = this.category;
    if (category != null && entry is! TransferEntry) {
      return CategoryIcon(icon: category.icon, color: category.color, size: size);
    }
    return TintedIcon(
      size: size,
      icon: entry is TransferEntry
          ? Symbols.swap_horiz_rounded
          : entry.isOpeningBalance
          ? Symbols.flag_rounded
          : Symbols.receipt_rounded,
    );
  }
}

/// One row of the Transactions tab: icon | title + category/account(s) |
/// signed amount + date.
class TransactionEntryTile extends StatelessWidget {
  const TransactionEntryTile({
    super.key,
    required this.entry,
    required this.accounts,
    required this.categories,
    this.onTap,
  });

  final TransactionEntry entry;
  final Map<String, Account> accounts;
  final Map<String, Category> categories;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final entry = this.entry;
    final category = categories[entry.categoryId];
    String accountName(String id) => accounts[id]?.name ?? context.l10n.unknownAccount;
    final subtitle = switch (entry) {
      TransferEntry(:final transfer) => [
        '${accountName(transfer.sourceAccountId)} → ${accountName(transfer.destinationAccountId)}',
        ?category?.name,
      ].join(' · '),
      SingleEntry(:final transaction) => [?category?.name, accountName(transaction.accountId)].join(' · '),
    };
    // The amount and date stay whole and right-aligned; the title and label
    // take the rest of the row and end with an ellipsis.
    return ListItemCard(
      onTap: onTap,
      leading: EntryIcon(entry: entry, category: category),
      title: entry.titleWith(context, category),
      label: subtitle,
      trailing: ListItemTrailing(
        top: AmountText(
          amount: entry.amount,
          prefix: entry.sign,
          alignment: AlignmentDirectional.centerEnd,
          style: context.cardTitleStyle.copyWith(color: amountColor(context, entry)),
        ),
        bottom: Text(formatEntryDate(entry.occurredAt), maxLines: 1, style: context.cardLabelStyle),
      ),
    );
  }
}

/// A labelled, field-styled box that runs [onTap] (e.g. opens a picker) and
/// shows [text]. With [onCleared] a clear button appears while [text] is set.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.icon,
    required this.text,
    required this.onTap,
    this.hint,
    this.onCleared,
    this.clearTooltip,
  });

  final String label;
  final IconData icon;
  final String? text;
  final String? hint;
  final VoidCallback? onTap;
  final VoidCallback? onCleared;
  final String? clearTooltip;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        LeadingIconField(
          icon: icon,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(kFieldRadius),
            child: InputDecorator(
              isEmpty: text == null,
              decoration: fieldDecoration(
                context,
                icon: icon,
                hint: hint,
                suffix: text != null && onCleared != null
                    ? IconButton(
                        tooltip: clearTooltip ?? context.l10n.commonClear,
                        onPressed: onCleared,
                        icon: Icon(Symbols.close_rounded, color: context.muted),
                      )
                    : null,
              ),
              child: Text(
                text ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.bodyLarge!.copyWith(color: context.colors.onSurface),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
