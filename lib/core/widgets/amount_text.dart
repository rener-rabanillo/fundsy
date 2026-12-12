import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';

/// A money amount whose decimal part is 75% of [style]'s font size (the
/// app-wide rule for amounts). The amount never ends with an ellipsis: it
/// scales down to fit instead.
class AmountText extends StatelessWidget {
  const AmountText({
    super.key,
    required this.amount,
    required this.style,
    this.fractionStyle,
    this.alignment,
    this.prefix = '',
  });

  /// The decimal part's size relative to the whole part.
  static const double fractionScale = 0.75;

  final Money amount;

  /// Shown before the amount in [style], e.g. `+` or `-` for signed figures.
  final String prefix;
  final TextStyle style;

  /// Defaults to [style] at [fractionScale] of its size.
  final TextStyle? fractionStyle;
  final AlignmentGeometry? alignment;

  @override
  Widget build(BuildContext context) {
    final text = amount.toString();
    final separator = amount.currency.decimalSeparator;
    final split = amount.currency.decimalDigits > 0 ? text.lastIndexOf(separator) : -1;
    final whole = split < 0 ? text : text.substring(0, split);
    final fraction = split < 0 ? '' : text.substring(split);
    final fontSize = style.fontSize ?? DefaultTextStyle.of(context).style.fontSize ?? 14.0;

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment ?? AlignmentDirectional.centerStart,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$prefix$whole', style: style),
            TextSpan(
              text: fraction,
              style: fractionStyle ?? style.copyWith(fontSize: fontSize * fractionScale),
            ),
          ],
        ),
        maxLines: 1,
      ),
    );
  }
}
