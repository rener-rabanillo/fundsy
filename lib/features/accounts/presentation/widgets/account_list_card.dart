import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/amount_text.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/track_bar.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_display.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/l10n/l10n.dart';

/// An account in the Accounts tab: icon, name, kind and balance. Credit
/// accounts also show how much of the limit is used.
class AccountListCard extends StatelessWidget {
  const AccountListCard({super.key, required this.account, this.onTap});

  final Account account;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final account = this.account;
    return ListItemCard(
      onTap: onTap,
      dimmed: account.isClosed,
      leading: CategoryIcon(icon: account.icon, color: account.color),
      title: account.name,
      label: account.isClosed ? context.l10n.closedSuffix(account.kindLabel(context)) : account.kindLabel(context),
      trailing: ListItemTrailing(
        top: AmountText(
          amount: account.balance,
          alignment: AlignmentDirectional.centerEnd,
          style: context.cardTitleStyle.copyWith(
            color: account.balanceColor(context, context.cardTitleStyle.color ?? context.colors.onSurface),
          ),
        ),
        bottom: CardLabel(account.balanceLabel(context), textAlign: TextAlign.end),
      ),
      footer: account is CreditAccount ? _CreditUsage(account: account) : null,
    );
  }
}

class _CreditUsage extends StatelessWidget {
  const _CreditUsage({required this.account});

  final CreditAccount account;

  @override
  Widget build(BuildContext context) {
    final track = account.creditTrack;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TrackBar(fraction: track.fraction, color: track.color),
        const SizedBox(height: 4.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: CardLabel(account.usedLabel(context))),
            const SizedBox(width: AppSpacing.cardIconGap),
            Flexible(child: CardLabel(account.remainingLabel(context), textAlign: TextAlign.end)),
          ],
        ),
      ],
    );
  }
}
