import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';

/// Width of one action (icon square plus its label). Every action is the
/// same width so rows line up across detail screens.
const double _actionWidth = 72.0;
const double _squareSize = 56.0;

/// The row of square actions on a detail screen. The actions are spread
/// evenly when they fit and scroll horizontally when they don't (small
/// screens), so nothing overflows.
class SquareActionBar extends StatelessWidget {
  const SquareActionBar({super.key, required this.actions});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: actions),
        ),
      ),
    );
  }
}

/// The look of a square action: a 56px rounded square (accent or error tint)
/// over a one-line label that ends with an ellipsis when it's too long. Use
/// it directly as the child of another tappable widget (e.g. a popup menu
/// button); otherwise use [SquareActionButton].
class SquareActionBody extends StatelessWidget {
  const SquareActionBody({
    super.key,
    required this.icon,
    required this.label,
    this.enabled = true,
    this.isDestructive = false,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final bool isDestructive;

  /// Fills the icon (e.g. a goal already marked as achieved).
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final tint = isDestructive ? context.colors.error : context.accent;
    final iconColor = isDestructive ? context.colors.error : context.accentForeground;
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: SizedBox(
        width: _actionWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _squareSize,
              height: _squareSize,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: enabled ? (isDestructive ? 0.1 : 0.15) : 0.04),
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Icon(icon, color: enabled ? iconColor : context.muted, fill: selected ? 1.0 : 0.0),
            ),
            const SizedBox(height: 8.0),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.bodyText,
            ),
          ],
        ),
      ),
    );
  }
}

/// A tappable [SquareActionBody] with a tooltip (which also shows the full
/// label when it's cut off).
class SquareActionButton extends StatelessWidget {
  const SquareActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tooltip,
    this.isDestructive = false,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final String? tooltip;
  final VoidCallback? onPressed;
  final bool isDestructive;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? label,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16.0),
        child: SquareActionBody(
          icon: icon,
          label: label,
          enabled: onPressed != null,
          isDestructive: isDestructive,
          selected: selected,
        ),
      ),
    );
  }
}
