import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/l10n/l10n.dart';

/// The app logo with the FUNDSY wordmark (Fascinate, accent) on its right.
/// Read by screen readers as the app name.
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      label: l10n.appName,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // TODO(logo): replace with the app logo once it's ready.
          const TintedIcon(icon: Symbols.image_rounded),
          const SizedBox(width: AppSpacing.cardIconGap),
          Text(
            l10n.appName.toUpperCase(),
            style: context.textStyles.titleLarge!.copyWith(fontFamily: 'Fascinate', color: context.accent),
          ),
        ],
      ),
    );
  }
}
