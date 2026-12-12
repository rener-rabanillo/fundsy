import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/l10n/l10n.dart';

/// `Dec 2026`: the month abbreviated to three letters.
String monthLabel(YearMonth month) => DateFormat.yMMM().format(DateTime(month.year, month.month));

/// `< Dec 2026 >`, compact enough for an app bar: a 16px month label with
/// the chevrons 8px from it.
class MonthStepper extends StatelessWidget {
  const MonthStepper({super.key, required this.month, required this.onPrevious, required this.onNext});

  final YearMonth month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onSurface;
    // No padding around the glyphs, so the 8px gap is what the user sees;
    // the buttons stay 48px tall for touch.
    final buttonStyle = IconButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: const Size(24.0, 48.0),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: context.l10n.previousMonth,
          style: buttonStyle,
          onPressed: onPrevious,
          icon: Icon(Symbols.chevron_left_rounded, color: color),
        ),
        const SizedBox(width: 8.0),
        Text(
          monthLabel(month),
          textAlign: TextAlign.center,
          style: context.textStyles.bodyLarge!.copyWith(fontWeight: FontWeight.w500, color: color),
        ),
        const SizedBox(width: 8.0),
        IconButton(
          tooltip: context.l10n.nextMonth,
          style: buttonStyle,
          onPressed: onNext,
          icon: Icon(Symbols.chevron_right_rounded, color: color),
        ),
      ],
    );
  }
}
