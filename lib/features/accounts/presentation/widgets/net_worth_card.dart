import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/app/themes/app_colors.dart';
import 'package:fundsy/core/widgets/amount_text.dart';
import 'package:fundsy/core/widgets/app_card.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/accounts/domain/entities/net_worth.dart';
import 'package:fundsy/l10n/l10n.dart';

/// The gradient card at the top of the Accounts tab: net worth, then assets
/// and liabilities in two pills. Its colors follow the user's card design
/// (purple-to-navy radial gradient, white amounts, light gray labels,
/// translucent white pills), independent of the brand blue.
class NetWorthCard extends StatelessWidget {
  const NetWorthCard({super.key, required this.netWorth, required this.onRetry});

  final AsyncValue<NetWorth> netWorth;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(24.0, 32.0, 24.0, 24.0),
      gradient: RadialGradient(
        center: const Alignment(-0.45, -0.3),
        radius: 1.4,
        colors: const [AppColors.netWorthGradientCenter, AppColors.netWorthGradientEdge],
      ),
      child: switch (netWorth) {
        AsyncData(:final value) => _Content(netWorth: value),
        AsyncError() => _Error(onRetry: onRetry),
        _ => const _Loading(),
      },
    );
  }
}

/// Colors on the gradient, the same in light and dark themes because the card
/// itself doesn't change: white amounts, light gray labels.
extension on BuildContext {
  Color get onCard => AppColors.surface;
  Color get onCardMuted => AppColors.onDarkSurface;

  /// The Assets and Liabilities pills: white at 24%, with a soft shadow.
  Color get pillFill => AppColors.surface.withValues(alpha: 0.24);
  List<BoxShadow> get pillShadow => [BoxShadow(color: AppColors.onSurface.withValues(alpha: 0.1), blurRadius: 25.0)];
}

class _Content extends StatelessWidget {
  const _Content({required this.netWorth});

  final NetWorth netWorth;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.netWorth,
          style: context.textStyles.bodyLarge!.copyWith(fontWeight: FontWeight.w300, color: context.onCardMuted),
        ),
        const SizedBox(height: 4.0),
        Builder(
          builder: (context) {
            final style = context.textStyles.headlineLarge!.copyWith(
              fontWeight: FontWeight.w700,
              color: context.onCard,
            );
            // As in the design: the decimals (still 75% of the size) are light
            // gray.
            return AmountText(
              amount: netWorth.netWorth,
              style: style,
              fractionStyle: style.copyWith(
                fontSize: style.fontSize! * AmountText.fractionScale,
                color: context.onCardMuted,
              ),
            );
          },
        ),
        const SizedBox(height: 32.0),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Figure(label: context.l10n.assets, amount: netWorth.assets),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: _Figure(label: context.l10n.liabilities, amount: netWorth.liabilities),
            ),
          ],
        ),
      ],
    );
  }
}

/// A pill with the amount (16px bold), and its label (12px light) 4px under
/// it.
class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.amount});

  final String label;
  final Money amount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
          decoration: BoxDecoration(
            color: context.pillFill,
            borderRadius: BorderRadius.circular(14.0),
            boxShadow: context.pillShadow,
          ),
          child: AmountText(
            amount: amount,
            alignment: Alignment.center,
            style: context.textStyles.bodyLarge!.copyWith(fontWeight: FontWeight.w700, color: context.onCard),
          ),
        ),
        const SizedBox(height: 4.0),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textStyles.labelLarge!.copyWith(fontWeight: FontWeight.w300, color: context.onCardMuted),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120.0,
      child: Center(child: CircularProgressIndicator(color: context.onCard)),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120.0,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Symbols.error_rounded, color: context.onCard),
          const SizedBox(height: 8.0),
          Text(
            context.l10n.netWorthLoadFailed,
            textAlign: TextAlign.center,
            style: context.bodyText.copyWith(color: context.onCard),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: context.onCard, textStyle: context.textButtonStyle),
            child: Text(context.l10n.commonTryAgain),
          ),
        ],
      ),
    );
  }
}
