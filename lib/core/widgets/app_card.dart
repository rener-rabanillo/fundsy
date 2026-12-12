import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_style.dart';

/// Rounded surface (24px radius, 16px padding by default) with a soft shadow, used for the content cards on the
/// scaffold background. With [onTap] it shows an ink ripple.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16.0),
    this.color,
    this.gradient,
  });

  static const double radius = 24.0;

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  /// Defaults to [AppStyle.card].
  final Color? color;

  /// Painted instead of [color] when given.
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        color: gradient == null ? (color ?? context.card) : null,
        gradient: gradient,
        boxShadow: [BoxShadow(color: context.colors.shadow.withValues(alpha: 0.1), blurRadius: 20.0)],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
