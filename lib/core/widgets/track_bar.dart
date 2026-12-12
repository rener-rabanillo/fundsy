import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/themes/app_colors.dart';
import 'package:fundsy/core/widgets/app_style.dart';

/// Track bar colors given by the user (Plan spec, 2026-12-10). They are the
/// amount colors too (`AppColors.debit` / `AppColors.credit`).
abstract final class TrackColors {
  /// Overdraft, overspent, over the limit.
  static const overspent = AppColors.debit;

  /// What's left (budget, credit) or what's done (goal funded, loan paid).
  static const remaining = AppColors.credit;
}

/// The app's one track bar: a rounded 10px track in the outline color,
/// filled from the start up to [fraction] (0–1) in [color]. Every progress
/// or usage bar uses it.
class TrackBar extends StatelessWidget {
  const TrackBar({super.key, required this.fraction, this.color = TrackColors.remaining});

  static const double height = 10.0;

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    final value = fraction.isNaN ? 0.0 : fraction.clamp(0.0, 1.0);
    return Semantics(
      value: '${(value * 100).round()}%',
      child: Container(
        height: height,
        decoration: BoxDecoration(borderRadius: radius, color: context.outline),
        child: ClipRRect(
          borderRadius: radius,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: value,
              heightFactor: 1.0,
              child: ColoredBox(color: color),
            ),
          ),
        ),
      ),
    );
  }
}
