import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/widgets/amount_text.dart';
import 'package:fundsy/core/widgets/app_card.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/upcoming_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/widgets/time_left.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/enum_labels.dart';

extension UpcomingDisplay on UpcomingTransaction {
  /// `+` for inflows, `-` for outflows, nothing for transfers (money stays
  /// yours).
  String get sign => switch (type) {
    TransactionType.inflow => '+',
    TransactionType.outflow => '-',
    TransactionType.transfer => '',
  };

  /// "Monthly", "One-time" or "Earned interest · Monthly".
  String cycleLabel(BuildContext context) => switch (this) {
    UpcomingScheduled(:final schedule) => schedule.postingCycle?.l10nLabel(context) ?? context.l10n.oneTime,
    UpcomingInterest(:final interest) => interest.payoutCycle.l10nLabel(context),
  };
}

/// Same colors as the transactions list: green in, red out, primary for a
/// transfer.
Color upcomingAmountColor(BuildContext context, UpcomingTransaction item) => switch (item.type) {
  TransactionType.inflow => context.creditColor,
  TransactionType.outflow => context.debitColor,
  TransactionType.transfer => context.transferColor,
};

/// The category's icon; the transfer glyph for an uncategorized transfer.
class UpcomingIcon extends StatelessWidget {
  const UpcomingIcon({super.key, required this.item, required this.category, this.size = AppSpacing.cardIcon});

  final UpcomingTransaction item;
  final Category? category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final category = this.category;
    if (category != null) return CategoryIcon(icon: category.icon, color: category.color, size: size);
    return TintedIcon(
      size: size,
      icon: switch (item) {
        UpcomingInterest() => Symbols.percent_rounded,
        _ when item.type == TransactionType.transfer => Symbols.swap_horiz_rounded,
        _ => Symbols.event_upcoming_rounded,
      },
    );
  }
}

/// A signed amount that ends with an ellipsis when it doesn't fit (the
/// upcoming cards are narrow), with the decimals at 75% like [AmountText].
class EllipsizedAmount extends StatelessWidget {
  const EllipsizedAmount({super.key, required this.amount, required this.prefix, required this.style});

  final Money amount;
  final String prefix;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final text = amount.toString();
    final separator = amount.currency.decimalSeparator;
    final split = amount.currency.decimalDigits > 0 ? text.lastIndexOf(separator) : -1;
    final fontSize = style.fontSize ?? 12.0;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$prefix${split < 0 ? text : text.substring(0, split)}', style: style),
          if (split >= 0)
            TextSpan(
              text: text.substring(split),
              style: style.copyWith(fontSize: fontSize * AmountText.fractionScale),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// One card of Home's horizontally scrolling UPCOMING list: the category icon,
/// then the description, the signed amount and the time left, each on one
/// line with an ellipsis.
class UpcomingCard extends StatelessWidget {
  const UpcomingCard({super.key, required this.item, required this.category, required this.now, this.onTap});

  static const double width = 148.0;

  final UpcomingTransaction item;
  final Category? category;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            UpcomingIcon(item: item, category: category),
            const SizedBox(height: AppSpacing.cardIconGap),
            CardTitle(item.description),
            EllipsizedAmount(
              amount: item.amount,
              prefix: item.sign,
              style: context.cardTitleStyle.copyWith(color: upcomingAmountColor(context, item)),
            ),
            CardLabel(formatTimeLeft(context.l10n, item.dueAt, now: now)),
          ],
        ),
      ),
    );
  }
}

/// A row of the `/scheduled-transactions` list.
class UpcomingTile extends StatelessWidget {
  const UpcomingTile({super.key, required this.item, required this.category, required this.subtitle, this.onTap});

  final UpcomingTransaction item;
  final Category? category;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListItemCard(
      onTap: onTap,
      leading: UpcomingIcon(item: item, category: category),
      title: item.description,
      label: subtitle,
      trailing: ListItemTrailing(
        top: AmountText(
          amount: item.amount,
          prefix: item.sign,
          alignment: AlignmentDirectional.centerEnd,
          style: context.cardTitleStyle.copyWith(color: upcomingAmountColor(context, item)),
        ),
        bottom: Text(formatUpcomingDate(item.dueAt), maxLines: 1, style: context.cardLabelStyle),
      ),
    );
  }
}

/// "Dec 31, 2026 · 9:00 AM".
String formatUpcomingDate(DateTime date) => '${DateFormat.yMMMd().format(date)} · ${DateFormat.jm().format(date)}';
