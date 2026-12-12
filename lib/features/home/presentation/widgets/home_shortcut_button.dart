import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_card.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';

/// One tile of the Home shortcut grid: an icon badge, then the label with a
/// right chevron.
class HomeShortcutButton extends StatelessWidget {
  const HomeShortcutButton({super.key, required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: AppCard(
        onTap: onPressed,
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TintedIcon(icon: icon),
            Row(
              children: [
                Expanded(child: CardTitle(label)),
                Icon(Symbols.chevron_right_rounded, size: 20.0, color: context.muted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
