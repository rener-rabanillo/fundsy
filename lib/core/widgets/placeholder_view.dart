import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Body for screens whose content isn't built yet.
class PlaceholderView extends StatelessWidget {
  const PlaceholderView({super.key, required this.icon, required this.title, this.message});

  final IconData icon;
  final String title;

  /// Defaults to "coming soon".
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48.0, color: context.muted),
            const SizedBox(height: 16.0),
            Text(title, textAlign: TextAlign.center, style: context.headingStyle),
            const SizedBox(height: 4.0),
            Text(
              message ?? context.l10n.comingSoon,
              textAlign: TextAlign.center,
              style: context.bodyText.copyWith(color: context.muted),
            ),
          ],
        ),
      ),
    );
  }
}
